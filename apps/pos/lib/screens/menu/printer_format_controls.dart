/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pn_pos/src/pos_escpos_format.dart' show formatTestPageEscPos;
import 'package:pn_types/src/native/print_queue_port.dart';
import 'package:pn_types/src/native/printer_port.dart';
import 'package:pn_types/src/native/store_port.dart';
import 'package:pn_ui/src/widgets/top_notice.dart';
import 'package:pos/app/app_scope.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/printer/printer_failure_text.dart';
import 'package:pos/printer/printer_output.dart';
import 'package:pos/printer/printer_queue_failure_text.dart';
import 'package:pos/printer/printer_service.dart';
import 'package:pos/printer/windows_print_format.dart';
import 'package:pos/printer/windows_print_pdf.dart';

/// ESC/POS formatting options for whatever receives the ESC/POS bytes: the paired Bluetooth
/// printer, or a Windows queue printing RAW. The test page goes to the selected output.
class PrinterFormatControls extends StatefulWidget {
  const PrinterFormatControls({super.key, required this.showTestPrint});

  final bool showTestPrint;

  @override
  State<PrinterFormatControls> createState() => _PrinterFormatControlsState();
}

class _PrinterFormatControlsState extends State<PrinterFormatControls> {
  PrinterFormatSettings? _settings;
  bool _loading = true;
  bool _saving = false;
  bool _printing = false;
  bool _loadFailed = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  Future<void> _load() async {
    try {
      final settings = await readPrinterFormatSettings(
        AppScope.of(context).store,
      );
      if (!mounted) return;
      setState(() {
        _settings = settings;
        _loading = false;
      });
    } on StoreException {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _loadFailed = true;
      });
    }
  }

  Future<void> _save(PrinterFormatSettings next) async {
    final previous = _settings!;
    final services = AppScope.of(context);
    setState(() {
      _settings = next;
      _saving = true;
    });
    try {
      await savePrinterFormatSettings(next, services.store);
      // The kept logo is printer dots for one paper width: a new width, or a logo turned back on,
      // asks for the dots it now needs (`plan/logo-struk-pos/SPEC.md` §7).
      if (next.columns != previous.columns ||
          (next.printLogo && !previous.printLogo)) {
        unawaited(services.receiptLogo.refresh());
      }
    } on StoreException {
      if (mounted) {
        setState(() => _settings = previous);
        showTopNotice(
          context,
          message: L10n.of(context).printerFormatSaveFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _printTestPage() async {
    final settings = _settings!;
    final l10n = L10n.of(context);
    final services = AppScope.of(context);
    setState(() => _printing = true);
    try {
      // The test page carries the kept logo, so the cashier sees whether this printer prints it.
      final logo = await services.receiptLogo.forPrint(settings);
      Uint8List bytes(Uint8List? logoCommand) => formatTestPageEscPos(
        l10n.printerTestPrintTitle,
        l10n.printerLineColumnsOption(settings.columns),
        settings.columns,
        settings.autoCutter,
        settings.tearFeedLines,
        logoCommand,
      );
      await printSelectedDocument(
        bluetoothBytes: bytes(logo?.escpos),
        buildWindowsPdf: (pageSize) => renderWindowsPrintPdf(
          escPosBytes: bytes(null),
          logo: logo,
          columns: settings.columns,
          pageFormat: windowsQueuePageFormat(pageSize),
        ),
        documentName: l10n.printerTestPrintTitle,
        bluetooth: services.printer,
        printQueue: services.printQueue,
        store: services.store,
        platform: defaultTargetPlatform,
      );
      if (mounted) {
        showTopNotice(context, message: l10n.printerTestPrintSent);
      }
    } on PrinterException catch (error) {
      if (mounted) {
        showTopNotice(
          context,
          message: printFailureText(l10n, error.reason),
          duration: printFailureDuration,
        );
      }
    } on PrintQueueException catch (error) {
      if (mounted) {
        showTopNotice(
          context,
          message: printerQueueFailureText(l10n, error.reason),
        );
      }
    } on StoreException {
      if (mounted) {
        showTopNotice(context, message: l10n.printerFormatLoadFailed);
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: LinearProgressIndicator(),
      );
    }
    if (_loadFailed || _settings == null) {
      return Text(l10n.printerFormatLoadFailed);
    }

    final settings = _settings!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.printerLineColumns,
          style: Theme.of(context).textTheme.labelLarge,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.printerLineColumnsHelp,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          isExpanded: true,
          initialValue: settings.columns,
          decoration: InputDecoration(labelText: l10n.printerLineColumns),
          items: [
            for (final columns in printerColumnOptions)
              DropdownMenuItem(
                value: columns,
                child: Text(l10n.printerLineColumnsOption(columns)),
              ),
          ],
          onChanged: _saving
              ? null
              : (columns) {
                  if (columns != null && columns != settings.columns) {
                    _save((
                      columns: columns,
                      autoCutter: settings.autoCutter,
                      tearFeedLines: settings.tearFeedLines,
                      printLogo: settings.printLogo,
                    ));
                  }
                },
        ),
        Material(
          color: Colors.transparent,
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.printerAutoCutter),
            subtitle: Text(l10n.printerAutoCutterHelp),
            value: settings.autoCutter,
            onChanged: _saving
                ? null
                : (autoCutter) => _save((
                    columns: settings.columns,
                    autoCutter: autoCutter,
                    tearFeedLines: settings.tearFeedLines,
                    printLogo: settings.printLogo,
                  )),
          ),
        ),
        Material(
          color: Colors.transparent,
          child: SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.printerPrintLogo),
            subtitle: Text(l10n.printerPrintLogoHelp),
            value: settings.printLogo,
            onChanged: _saving
                ? null
                : (printLogo) => _save((
                    columns: settings.columns,
                    autoCutter: settings.autoCutter,
                    tearFeedLines: settings.tearFeedLines,
                    printLogo: printLogo,
                  )),
          ),
        ),
        // A cutter feeds past its own blade, so the margin only exists for manual tear.
        if (!settings.autoCutter) ..._tearFeedControls(context, settings),
        if (widget.showTestPrint) ...[
          const SizedBox(height: 4),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _saving || _printing ? null : _printTestPage,
              icon: _printing
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.print_outlined),
              label: Text(l10n.printerTestPrint),
            ),
          ),
        ],
      ],
    );
  }

  /// How many blank lines follow a ticket before the cashier tears it off. The test page feeds
  /// the same margin, so the choice can be checked against the tear bar right away.
  List<Widget> _tearFeedControls(
    BuildContext context,
    PrinterFormatSettings settings,
  ) {
    final l10n = L10n.of(context);
    return [
      const SizedBox(height: 4),
      Text(l10n.printerTearFeed, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 4),
      Text(
        l10n.printerTearFeedHelp,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      const SizedBox(height: 8),
      DropdownButtonFormField<int>(
        isExpanded: true,
        initialValue: settings.tearFeedLines,
        decoration: InputDecoration(labelText: l10n.printerTearFeed),
        items: [
          for (final lines in printerTearFeedOptions)
            DropdownMenuItem(
              value: lines,
              child: Text(
                lines == defaultPrinterFormatSettings.tearFeedLines
                    ? l10n.printerTearFeedDefaultOption(lines)
                    : l10n.printerTearFeedOption(lines),
              ),
            ),
        ],
        onChanged: _saving
            ? null
            : (lines) {
                if (lines != null && lines != settings.tearFeedLines) {
                  _save((
                    columns: settings.columns,
                    autoCutter: settings.autoCutter,
                    tearFeedLines: lines,
                    printLogo: settings.printLogo,
                  ));
                }
              },
      ),
    ];
  }
}
