/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/native/store_port.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/native/printer/printer_lan.dart';
import 'package:pos/printer/printer_failure_text.dart';
import 'package:pos/printer/printer_pairing_controller.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/screens/menu/printer_pairing_sheet.dart';
import 'package:pos/screens/till/pos_sheet.dart';

/// The address of a network printer: typed in, tried once, then kept. Opened by
/// [showPrinterPairingSheet].
class LanPrinterSheet extends StatefulWidget {
  const LanPrinterSheet({super.key});

  @override
  State<LanPrinterSheet> createState() => _LanPrinterSheetState();
}

class _LanPrinterSheetState extends State<LanPrinterSheet> {
  final _host = TextEditingController();
  final _port = TextEditingController(text: '$defaultLanPort');
  PrinterPairingController? _controller;

  /// Errors show once the cashier has asked to connect, not while the address is half typed.
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller != null) return;
    final services = AppScope.of(context);
    _controller = PrinterPairingController(
      printer: services.printer,
      store: services.store,
      analytics: services.analytics,
      mode: PrinterMode.lan,
    );
    _fillSaved(services.store);
  }

  /// Starts from the saved address: what usually changed is its last number.
  Future<void> _fillSaved(StorePort store) async {
    final PrinterDevice? saved;
    try {
      saved = await readSavedPrinter(store, mode: PrinterMode.lan);
    } on StoreException {
      return;
    }
    final target = saved == null ? null : parseLanAddress(saved.address);
    if (target == null || !mounted || _host.text.isNotEmpty) return;
    _host.text = target.host;
    _port.text = '${target.port}';
  }

  @override
  void dispose() {
    _controller?.dispose();
    _host.dispose();
    _port.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    setState(() => _asked = true);
    final host = _host.text.trim();
    final port = int.tryParse(_port.text);
    if (!isLanHost(host) || !isLanPort(port)) return;
    FocusScope.of(context).unfocus();

    final controller = _controller!;
    final address = lanAddress(host, port!);
    await controller.pair(PrinterDevice(address: address, name: host));
    final state = controller.state;
    if (state is! PairingDone || !mounted) return;
    showTopNotice(
      context,
      message: L10n.of(context).printerPaired(state.device.name),
    );
    Navigator.of(context).pop(true);
  }

  String? _error(L10n l10n, String value, bool valid, String invalid) {
    if (!_asked || valid) return null;
    return value.isEmpty ? l10n.attributeRequired : invalid;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final controller = _controller!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PosSheetHeader(title: l10n.printerLanTitle),
        Expanded(
          child: ListenableBuilder(
            listenable: Listenable.merge([controller, _host, _port]),
            builder: (context, _) {
              final host = _host.text.trim();
              final state = controller.state;
              return ListView(
                // The keyboard covers the bottom of a sheet unless the list makes room for it.
                padding: EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  16 + MediaQuery.viewInsetsOf(context).bottom,
                ),
                children: [
                  Text(l10n.printerLanDesc),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('lan-host'),
                    controller: _host,
                    enabled: !controller.isBusy,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    // Some Indonesian number keyboards only have a comma.
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                      TextInputFormatter.withFunction(
                        (_, next) =>
                            next.copyWith(text: next.text.replaceAll(',', '.')),
                      ),
                    ],
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: l10n.attributeRequiredLabel(
                        l10n.printerLanHost,
                      ),
                      hintText: '192.168.1.50',
                      errorText: _error(
                        l10n,
                        host,
                        isLanHost(host),
                        l10n.printerLanHostInvalid,
                      ),
                      errorMaxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    key: const Key('lan-port'),
                    controller: _port,
                    enabled: !controller.isBusy,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onSubmitted: (_) => _connect(),
                    decoration: InputDecoration(
                      labelText: l10n.attributeRequiredLabel(
                        l10n.printerLanPort,
                      ),
                      errorText: _error(
                        l10n,
                        _port.text,
                        isLanPort(int.tryParse(_port.text)),
                        l10n.printerLanPortInvalid,
                      ),
                      errorMaxLines: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: PnTouch.primary,
                    child: FilledButton(
                      onPressed: controller.isBusy ? null : _connect,
                      child: Text(l10n.printerLanConnect),
                    ),
                  ),
                  const SizedBox(height: 16),
                  switch (state) {
                    PairingConnecting() => PairingWait(l10n.printerPairing),
                    PairingFailed(:final reason) => Text(
                      printerFailureText(
                        l10n,
                        reason,
                        fallback: l10n.printerPairFailed,
                      ),
                    ),
                    PairingSaveFailed() => Text(l10n.printerSaveFailed),
                    _ => const SizedBox.shrink(),
                  },
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
