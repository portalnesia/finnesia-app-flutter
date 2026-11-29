#include "windows_wns_push_messaging.h"

#include <appmodel.h>

#include <atomic>
#include <cstdint>
#include <cstdio>
#include <deque>
#include <mutex>
#include <string>
#include <utility>

#if defined(FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE)
#include <winrt/Microsoft.Windows.AppLifecycle.h>
#include <winrt/Microsoft.Windows.ApplicationModel.WindowsAppRuntime.h>
#include <winrt/Microsoft.Windows.PushNotifications.h>
// GetDeferral() returns a Windows.ApplicationModel.Background type; without its namespace
// header the call does not compile (C3779).
#include <winrt/Windows.ApplicationModel.Background.h>
#include <winrt/Windows.Data.Xml.Dom.h>
#include <winrt/Windows.Foundation.h>
#endif

namespace {
std::mutex g_state_mutex;
WindowsWnsPushMessaging* g_instance = nullptr;
HWND g_window_handle = nullptr;
std::atomic_bool g_available = false;
std::string g_initial_activation;
std::deque<std::pair<std::string, std::string>> g_pending_native_events;
constexpr UINT kWnsNativeEventMessage = WM_APP + 0x135;

// Why push is unavailable, for the Dart side to log. Without it every failure below reads the
// same "unavailable", and a packaged build cannot be debugged from a dev machine.
#if defined(FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE)
std::string g_unavailable_reason = "not initialized";
#else
std::string g_unavailable_reason =
    "built without the Windows App SDK or the WNS identifiers";
#endif

#if defined(FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE)
// Inside the guard: an unused function in this namespace is a /W4 warning, and warnings fail
// the build (/WX).
void SetUnavailableReason(std::string reason) {
  std::lock_guard<std::mutex> lock(g_state_mutex);
  g_unavailable_reason = std::move(reason);
}

std::string HresultText(int32_t hresult) {
  char buffer[16];
  snprintf(buffer, sizeof(buffer), "0x%08X", static_cast<uint32_t>(hresult));
  return buffer;
}

using namespace winrt::Microsoft::Windows::ApplicationModel::WindowsAppRuntime;
using namespace winrt::Microsoft::Windows::AppLifecycle;
using namespace winrt::Microsoft::Windows::PushNotifications;
using namespace winrt::Windows::Data::Xml::Dom;
using namespace winrt::Windows::Foundation;

std::string ExtractToastLaunch(const std::string& payload) {
  const auto first = payload.find_first_not_of(" \t\r\n");
  if (first == std::string::npos) return {};
  if (payload[first] == '{') return payload;

  try {
    XmlDocument document;
    document.LoadXml(winrt::to_hstring(payload));
    const auto node = document.SelectSingleNode(L"/toast");
    if (!node) return {};
    const auto toast = node.as<XmlElement>();
    return winrt::to_string(toast.GetAttribute(L"launch"));
  } catch (const winrt::hresult_error&) {
    return {};
  } catch (...) {
    return {};
  }
}

std::string ExtractToastLaunch(const PushNotificationReceivedEventArgs& args) {
  const auto payload = args.Payload();
  return ExtractToastLaunch(
      std::string(payload.begin(), payload.end()));
}

bool HasPackageIdentity() {
  UINT32 package_family_name_length = 0;
  const auto status =
      GetCurrentPackageFamilyName(&package_family_name_length, nullptr);
  return status != APPMODEL_ERROR_NO_PACKAGE && package_family_name_length > 0;
}

bool HasValidWnsIds() {
  try {
    const winrt::guid app_id{FINNESIA_POS_WNS_APP_ID};
    const winrt::guid object_id{FINNESIA_POS_WNS_OBJECT_ID};
    return app_id != winrt::guid{} && object_id != winrt::guid{};
  } catch (const winrt::hresult_error&) {
    return false;
  }
}

void HandleActivation(const AppActivationArguments& arguments) {
  if (arguments.Kind() != ExtendedActivationKind::Push) return;
  const auto push = arguments.Data().try_as<PushNotificationReceivedEventArgs>();
  if (!push) return;

  const auto deferral = push.GetDeferral();
  try {
    const auto launch = ExtractToastLaunch(push);
    if (!launch.empty()) {
      WindowsWnsPushMessaging::RouteNativeEvent("notificationOpened", launch);
    }
  } catch (...) {
    // Activation remains best-effort; complete the OS deferral even on parse failure.
  }
  deferral.Complete();
}
#endif  // FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE
}  // namespace

WindowsWnsPushMessaging::WindowsWnsPushMessaging(
    flutter::BinaryMessenger* messenger) {
  channel_ = std::make_unique<Channel>(
      messenger, "pos/windows_wns",
      &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler(
      [this](const flutter::MethodCall<Value>& call,
             std::unique_ptr<flutter::MethodResult<Value>> result) {
        HandleMethodCall(call, std::move(result));
      });

  std::lock_guard<std::mutex> lock(g_state_mutex);
  g_instance = this;
}

WindowsWnsPushMessaging::~WindowsWnsPushMessaging() {
  std::lock_guard<std::mutex> lock(g_state_mutex);
  if (g_instance == this) g_instance = nullptr;
  if (channel_) channel_->SetMethodCallHandler(nullptr);
}

bool WindowsWnsPushMessaging::InitializeAndRedirectActivation() {
#if defined(FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE)
  if (g_available.load()) return false;
  if (!HasPackageIdentity()) {
    SetUnavailableReason("no package identity (not running from the MSIX)");
    return false;
  }
  if (!HasValidWnsIds()) {
    SetUnavailableReason("the WNS app or object ID is not a GUID");
    return false;
  }

  bool manager_registered = false;
  try {
    // Push needs the runtime's Main and Singleton packages besides the Framework the manifest
    // declares. A package cannot declare those two, so the Deployment API registers whatever is
    // missing. A full-trust app needs no capability for it.
    const auto deployment = DeploymentManager::Initialize();
    if (deployment.Status() != DeploymentStatus::Ok) {
      SetUnavailableReason("Windows App SDK runtime deployment failed (" +
                           HresultText(deployment.ExtendedError()) + ")");
      return false;
    }
    if (!PushNotificationManager::IsSupported()) {
      SetUnavailableReason("push notifications are not supported on this device");
      return false;
    }

    // By value: Default() returns a temporary, and binding it to a non-const reference is a
    // non-standard extension (C4239), which /WX turns into a build failure.
    auto manager = PushNotificationManager::Default();
    manager.PushReceived(
        [](const PushNotificationManager&,
           const PushNotificationReceivedEventArgs& arguments) {
          const auto launch = ExtractToastLaunch(arguments);
          if (!launch.empty()) {
            RouteNativeEvent("pushReceived", launch);
          }
        });

    const auto current = AppInstance::GetCurrent();
    const auto registered = AppInstance::FindOrRegisterForKey(L"finnesia-pos");
    if (!registered.IsCurrent()) {
      // Register before reading activation data, as required by the WNS runtime.
      manager.Register();
      manager_registered = true;
      try {
        const auto activation = current.GetActivatedEventArgs();
        registered.RedirectActivationToAsync(activation).get();
      } catch (...) {
        manager.Unregister();
        manager_registered = false;
        throw;
      }
      manager.Unregister();
      manager_registered = false;
      return true;
    }

    // AppInstance.Activated is an EventHandler<AppActivationArguments>: its sender arrives as an
    // IInspectable, not as the AppInstance.
    registered.Activated(
        [](const winrt::Windows::Foundation::IInspectable&,
           const AppActivationArguments& arguments) {
          HandleActivation(arguments);
        });

    manager.Register();
    manager_registered = true;
    g_available.store(true);
    // Register first: Windows App SDK requires this order before activation is queried.
    HandleActivation(current.GetActivatedEventArgs());
    return false;
  } catch (const winrt::hresult_error& error) {
    // REGDB_E_CLASSNOTREG (0x80040154) here means the Framework package is not in the package
    // graph: the manifest lacks its PackageDependency, or the runtime is not installed.
    SetUnavailableReason("Windows App SDK call failed (" +
                         HresultText(error.code()) + ")");
    if (manager_registered) {
      try {
        PushNotificationManager::Default().Unregister();
      } catch (...) {
      }
    }
    g_available.store(false);
    return false;
  } catch (...) {
    SetUnavailableReason("Windows App SDK call failed (unknown error)");
    if (manager_registered) {
      try {
        PushNotificationManager::Default().Unregister();
      } catch (...) {
      }
    }
    g_available.store(false);
    return false;
  }
#else
  return false;
#endif  // FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE
}

bool WindowsWnsPushMessaging::IsAvailable() {
  return g_available.load();
}

void WindowsWnsPushMessaging::SetWindowHandle(HWND window) {
  bool has_pending_events = false;
  {
    std::lock_guard<std::mutex> lock(g_state_mutex);
    g_window_handle = window;
    if (window == nullptr) {
      g_pending_native_events.clear();
    } else {
      has_pending_events = !g_pending_native_events.empty();
    }
  }
  if (has_pending_events) {
    PostMessage(window, kWnsNativeEventMessage, 0, 0);
  }
}

bool WindowsWnsPushMessaging::HandleWindowMessage(UINT message) {
  if (message != kWnsNativeEventMessage) return false;

  std::deque<std::pair<std::string, std::string>> pending_events;
  WindowsWnsPushMessaging* instance = nullptr;
  {
    std::lock_guard<std::mutex> lock(g_state_mutex);
    pending_events.swap(g_pending_native_events);
    instance = g_instance;
  }
  if (instance != nullptr) {
    for (const auto& event : pending_events) {
      instance->EmitNativeEvent(event.first, event.second);
    }
  }
  return true;
}

void WindowsWnsPushMessaging::Unregister() {
#if defined(FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE)
  if (!g_available.exchange(false)) return;
  try {
    PushNotificationManager::Default().Unregister();
  } catch (...) {
    // Shutdown must not prevent the POS process from exiting.
  }
#endif  // FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE
}

void WindowsWnsPushMessaging::RouteNativeEvent(const std::string& method,
                                               const std::string& payload) {
  HWND window = nullptr;
  {
    std::lock_guard<std::mutex> lock(g_state_mutex);
    if (g_instance == nullptr || !g_instance->channel_ready_) {
      if (method == "notificationOpened") g_initial_activation = payload;
      return;
    }
    g_pending_native_events.emplace_back(method, payload);
    window = g_window_handle;
  }
  if (window != nullptr) PostMessage(window, kWnsNativeEventMessage, 0, 0);
}

void WindowsWnsPushMessaging::EmitNativeEvent(const std::string& method,
                                              const std::string& payload) {
  if (!channel_) return;
  channel_->InvokeMethod(method, std::make_unique<Value>(payload));
}

void WindowsWnsPushMessaging::HandleMethodCall(
    const flutter::MethodCall<Value>& call,
    std::unique_ptr<flutter::MethodResult<Value>> result) {
  if (call.method_name() == "initialize") {
    {
      std::lock_guard<std::mutex> lock(g_state_mutex);
      channel_ready_ = true;
    }
    result->Success(Value(IsAvailable()));
    return;
  }

  if (call.method_name() == "unavailableReason") {
    std::string reason;
    {
      std::lock_guard<std::mutex> lock(g_state_mutex);
      reason = IsAvailable() ? std::string() : g_unavailable_reason;
    }
    result->Success(reason.empty() ? Value() : Value(std::move(reason)));
    return;
  }

  if (call.method_name() == "initialActivation") {
    std::string activation;
    {
      std::lock_guard<std::mutex> lock(g_state_mutex);
      activation = std::move(g_initial_activation);
      g_initial_activation.clear();
    }
    if (activation.empty()) {
      result->Success(Value());
    } else {
      result->Success(Value(std::move(activation)));
    }
    return;
  }

  if (call.method_name() == "createChannel") {
#if defined(FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE)
    if (!IsAvailable()) {
      result->Success(Value());
      return;
    }
    try {
      const winrt::guid object_id{FINNESIA_POS_WNS_OBJECT_ID};
      auto operation =
          PushNotificationManager::Default().CreateChannelAsync(object_id);
      auto shared_result =
          std::shared_ptr<flutter::MethodResult<Value>>(std::move(result));
      operation.Completed(
          [shared_result](const auto& op, AsyncStatus status) {
            try {
              if (status != AsyncStatus::Completed) {
                shared_result->Success(Value());
                return;
              }
              const auto channel_result = op.GetResults();
              if (channel_result.Status() !=
                  PushNotificationChannelStatus::CompletedSuccess) {
                shared_result->Success(Value());
                return;
              }
              const auto channel = channel_result.Channel();
              // Uri is a runtime class, not a string: to_string takes its text.
              shared_result->Success(
                  Value(winrt::to_string(channel.Uri().AbsoluteUri())));
            } catch (const winrt::hresult_error&) {
              shared_result->Success(Value());
            }
          });
    } catch (const winrt::hresult_error&) {
      result->Success(Value());
    }
#else
    result->Success(Value());
#endif  // FINNESIA_POS_WINDOWS_APP_SDK_AVAILABLE
    return;
  }

  result->NotImplemented();
}
