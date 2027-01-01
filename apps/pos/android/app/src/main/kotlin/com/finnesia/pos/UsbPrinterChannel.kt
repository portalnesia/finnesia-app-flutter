/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

package com.finnesia.pos

import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.hardware.usb.UsbConstants
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbDeviceConnection
import android.hardware.usb.UsbEndpoint
import android.hardware.usb.UsbInterface
import android.hardware.usb.UsbManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * `pos/usb_printer` (`usb_host_channel.dart`): lists, opens and writes to a USB device. Which device
 * and which endpoint is decided in Dart, where it is tested (`printer_usb.dart`).
 *
 * Every transfer runs on one thread of its own: a printer that stops reading holds it for the whole
 * time limit, and the screen must not wait with it.
 */
class UsbPrinterChannel(private val context: Context, messenger: BinaryMessenger) {
    private class Failure(val code: String) : Exception(code)

    private class Opened(
        val connection: UsbDeviceConnection,
        val usbInterface: UsbInterface,
        val endpoint: UsbEndpoint,
    )

    private val channel = MethodChannel(messenger, "pos/usb_printer")
    private val usb = context.getSystemService(Context.USB_SERVICE) as? UsbManager
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    /** Touched on [worker] only. */
    private var opened: Opened? = null

    /** What waits for Android's question to be answered. Touched on the main thread only. */
    private var asking: BroadcastReceiver? = null

    init {
        channel.setMethodCallHandler { call, result ->
            if (call.method == "requestPermission") {
                requestPermission(call.argument<String>("path"), result)
            } else {
                worker.execute { answer(result) { handle(call) } }
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        stopAsking()
        worker.execute { close() }
        worker.shutdown()
    }

    private fun answer(result: MethodChannel.Result, work: () -> Any?) {
        try {
            val value = work()
            main.post { result.success(value) }
        } catch (failure: Failure) {
            main.post { result.error(failure.code, null, null) }
        } catch (failure: Exception) {
            // Vendor USB stacks throw what they like; none of it may take the till down.
            main.post { result.error("failed", failure.javaClass.simpleName, null) }
        }
    }

    private fun handle(call: MethodCall): Any? = when (call.method) {
        "devices" -> usb?.deviceList?.values?.map(::describe) ?: emptyList<Any>()
        "open" -> open(
            call.argument<String>("path"),
            call.argument<Int>("configuration")!!,
            call.argument<Int>("interface")!!,
            call.argument<Int>("endpoint")!!,
        )
        "write" -> write(call.argument<ByteArray>("bytes")!!, call.argument<Int>("timeoutMs")!!)
        "close" -> close()
        else -> throw Failure("failed")
    }

    private fun describe(device: UsbDevice): Map<String, Any?> {
        val permitted = usb!!.hasPermission(device)
        return mapOf(
            "path" to device.deviceName,
            "vendorId" to device.vendorId,
            "productId" to device.productId,
            // Android refuses the serial number until the cashier has allowed the device.
            "serial" to if (permitted) device.serialNumber?.trim() else null,
            "name" to device.productName?.trim(),
            "permitted" to permitted,
            "configurations" to (0 until device.configurationCount).map { c ->
                val configuration = device.getConfiguration(c)
                (0 until configuration.interfaceCount).map { i ->
                    val usbInterface = configuration.getInterface(i)
                    mapOf(
                        "id" to usbInterface.id,
                        "alternate" to usbInterface.alternateSetting,
                        "classCode" to usbInterface.interfaceClass,
                        "endpoints" to (0 until usbInterface.endpointCount).map { e ->
                            val endpoint = usbInterface.getEndpoint(e)
                            mapOf(
                                "isOut" to (endpoint.direction == UsbConstants.USB_DIR_OUT),
                                "isBulk" to (endpoint.type == UsbConstants.USB_ENDPOINT_XFER_BULK),
                            )
                        },
                    )
                }
            },
        )
    }

    private fun requestPermission(path: String?, result: MethodChannel.Result) {
        val device = usb?.deviceList?.get(path)
        if (device == null || usb.hasPermission(device)) {
            result.success(device != null)
            return
        }
        // Dart has given up on an earlier question by the time it asks again.
        stopAsking()
        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                stopAsking()
                // Read from Android and not from the broadcast, which another app could have sent.
                result.success(usb.hasPermission(device))
            }
        }
        asking = receiver
        val filter = IntentFilter(ACTION_PERMISSION)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            context.registerReceiver(receiver, filter)
        }
        usb.requestPermission(
            device,
            PendingIntent.getBroadcast(
                context,
                0,
                Intent(ACTION_PERMISSION).setPackage(context.packageName),
                PendingIntent.FLAG_IMMUTABLE,
            ),
        )
    }

    private fun stopAsking() {
        asking?.let(context::unregisterReceiver)
        asking = null
    }

    private fun open(path: String?, configurationAt: Int, interfaceAt: Int, endpointAt: Int) {
        close()
        val device = usb?.deviceList?.get(path) ?: throw Failure("gone")
        val configuration = device.getConfiguration(configurationAt)
        val usbInterface = configuration.getInterface(interfaceAt)
        val connection = try {
            usb.openDevice(device)
        } catch (_: SecurityException) {
            null
        } ?: throw Failure("busy")
        // Left alone when there is only one: setting it again makes some printers restart.
        val ready = (device.configurationCount == 1 || connection.setConfiguration(configuration)) &&
            // `true` takes the interface from the kernel's own driver, never from another app.
            connection.claimInterface(usbInterface, true) &&
            (usbInterface.alternateSetting == 0 || connection.setInterface(usbInterface))
        if (!ready) {
            connection.close()
            throw Failure("busy")
        }
        opened = Opened(connection, usbInterface, usbInterface.getEndpoint(endpointAt))
    }

    private fun write(bytes: ByteArray, timeoutMs: Int): Int {
        val printer = opened ?: throw Failure("failed")
        val sent = printer.connection.bulkTransfer(printer.endpoint, bytes, bytes.size, timeoutMs)
        if (sent < 0) throw Failure("failed")
        return sent
    }

    private fun close() {
        val printer = opened ?: return
        opened = null
        printer.connection.releaseInterface(printer.usbInterface)
        printer.connection.close()
    }

    private companion object {
        const val ACTION_PERMISSION = "com.finnesia.pos.USB_PERMISSION"
    }
}
