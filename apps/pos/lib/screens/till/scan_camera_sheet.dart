/*
 * Copyright (c) Portalnesia - All Rights Reserved
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * Written by Putu Aditya <aditya@portalnesia.com>
 */

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pn_ui/src/layout/window_class.dart';
import 'package:pn_ui/src/theme/app_theme.dart';
import 'package:pn_ui/src/theme/tokens.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/native/scanner/scanner_port.dart';
import 'package:pos/screens/till/pos_sheet.dart';
import 'package:pos/till/camera_gate.dart';
import 'package:pos/till/scan_queue.dart' show ScanOutcome;

/// Tells the till which route a sheet over it is, so scanning goes on under that sheet.
class ScanThrough extends StatefulWidget {
  const ScanThrough({super.key, required this.onRoute, required this.child});

  /// Called when the sheet opens, and each time it comes to the front or something covers it.
  final ValueChanged<ModalRoute<Object?>> onRoute;
  final Widget child;

  @override
  State<ScanThrough> createState() => _ScanThroughState();
}

class _ScanThroughState extends State<ScanThrough> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) widget.onRoute(route);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Opens the camera on the till. It stays open for one item after another; [onScan] puts a code
/// in the till's line and answers what became of it. The till closes it when an item needs another
/// dialog.
Future<void> showScanCameraSheet(
  BuildContext context, {
  required ScannerPort scanner,
  required Future<ScanOutcome?> Function(String code) onScan,
  required ValueChanged<ModalRoute<Object?>> onRoute,
}) {
  Widget body(BuildContext _) => ScanThrough(
    onRoute: onRoute,
    child: ScanCameraSheet(scanner: scanner, onScan: onScan),
  );
  if (context.windowClass == WindowClass.compact) {
    return showPosSheet<void>(context, heightFactor: 0.9, builder: body);
  }
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: PnDialog.width,
          maxHeight: 640,
        ),
        child: body(context),
      ),
    ),
  );
}

class _Read {
  _Read(this.code);

  final String code;

  /// Null while the code is being looked up.
  ScanOutcome? outcome;
}

/// The camera, the last item it read, how many went into the cart, and the ones that did not.
class ScanCameraSheet extends StatefulWidget {
  const ScanCameraSheet({
    super.key,
    required this.scanner,
    required this.onScan,
  });

  final ScannerPort scanner;
  final Future<ScanOutcome?> Function(String code) onScan;

  @override
  State<ScanCameraSheet> createState() => _ScanCameraSheetState();
}

class _ScanCameraSheetState extends State<ScanCameraSheet> {
  final _gate = CameraGate();
  final _clock = Stopwatch()..start();
  late final _lifecycle = AppLifecycleListener(
    onResume: () => _gate.resumed(_clock.elapsed),
  );

  /// Newest first.
  final _reads = <_Read>[];

  @override
  void initState() {
    super.initState();
    // Created now, not when it is disposed.
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onCodes(List<String> codes) {
    final code = _gate.see(codes, _clock.elapsed)?.trim() ?? '';
    if (code.isNotEmpty) unawaited(_scan(code));
  }

  Future<void> _scan(String code) async {
    final read = _Read(code);
    setState(() => _reads.insert(0, read));
    ScanOutcome? outcome;
    try {
      outcome = await widget.onScan(code);
    } on Object {
      if (mounted) {
        outcome = ScanOutcome.refused(L10n.of(context).scanFailed(code));
      }
      rethrow;
    } finally {
      if (mounted) {
        setState(() {
          if (outcome == null) {
            _reads.remove(read);
          } else {
            read.outcome = outcome;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final accepted = _reads.where((r) => r.outcome?.isRefused == false).length;
    final refused = [
      for (final read in _reads)
        if (read.outcome case ScanOutcome(isRefused: true, :final message))
          message,
    ];
    final theme = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PosSheetHeader(title: l10n.scanTitle),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(PnRadius.surface),
                child: widget.scanner.buildView(
                  formats: ScanFormat.values.toSet(),
                  onCodes: _onCodes,
                  failureBuilder: (context, failure) =>
                      _CameraFailure(failure: failure),
                ),
              ),
            ),
          ),
          // The camera keeps the rest of the height, however long the list gets.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight * 0.4),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Newest(read: _reads.firstOrNull),
                  if (accepted > 0) ...[
                    const SizedBox(height: 8),
                    Text(l10n.scanCount(accepted), style: theme.bodyMedium),
                  ],
                  if (refused.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(l10n.scanRefused, style: theme.titleSmall),
                    for (final message in refused)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          message,
                          style: theme.bodyMedium!.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: PnTouch.primary),
              child: FilledButton(
                key: const Key('scan-done'),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.scanDone),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// What became of the code read last, or that the camera is ready.
class _Newest extends StatelessWidget {
  const _Newest({required this.read});

  final _Read? read;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    final theme = Theme.of(context).textTheme;
    final read = this.read;
    final outcome = read?.outcome;
    final (icon, headline) = switch ((read, outcome)) {
      (null, _) => (Icons.qr_code_scanner, l10n.scanReady),
      (final read?, null) => (
        Icons.qr_code_scanner,
        l10n.scanChecking(read.code),
      ),
      (_, ScanOutcome(isRefused: false, :final message)) => (
        Icons.check,
        message,
      ),
      // Why is in the list below, where it stays.
      (final read?, _) => (Icons.close, read.code),
    };
    return Row(
      key: const Key('scan-newest'),
      children: [
        Icon(
          icon,
          color: outcome?.isRefused ?? false
              ? Theme.of(context).colorScheme.error
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(headline, style: theme.titleMedium),
              if (read == null) Text(l10n.scanCameraHint),
            ],
          ),
        ),
      ],
    );
  }
}

class _CameraFailure extends StatelessWidget {
  const _CameraFailure({required this.failure});

  final ScannerFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context);
    return ColoredBox(
      color: context.pn.surfaceMuted,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Semantics(
            liveRegion: true,
            child: Text(switch (failure) {
              ScannerFailure.permissionDenied => l10n.scanCameraDenied,
              ScannerFailure.unavailable => l10n.scanCameraUnavailable,
            }, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
