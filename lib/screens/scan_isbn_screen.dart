import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

// SEMENTARA: stub validasi ISBN; diganti core/utils/isbn_utils.dart saat integrasi.
import '../dev/isbn_utils_stub.dart';
import '../widgets/app_dialogs.dart';
import '../widgets/scan_overlay.dart';

/// Layar 11: Pindai ISBN — membaca barcode EAN-13 via kamera atau input ISBN manual.
class ScanIsbnScreen extends StatefulWidget {
  const ScanIsbnScreen({super.key});

  @override
  State<ScanIsbnScreen> createState() => _ScanIsbnScreenState();
}

class _ScanIsbnScreenState extends State<ScanIsbnScreen>
    with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController(
    autoStart: false,
    detectionSpeed: DetectionSpeed.noDuplicates,
    formats: const [BarcodeFormat.ean13],
  );

  StreamSubscription<BarcodeCapture>? _barcodeSub;
  bool _handled = false;
  bool _isManualDialogOpen = false;
  DateTime? _lastInvalidWarningAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _barcodeSub = _controller.barcodes.listen(_handleBarcodeCapture);
    unawaited(_controller.start());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_controller.value.hasCameraPermission || _handled) {
      return;
    }

    switch (state) {
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        return;
      case AppLifecycleState.resumed:
        _barcodeSub ??= _controller.barcodes.listen(_handleBarcodeCapture);
        unawaited(_controller.start());
      case AppLifecycleState.inactive:
        unawaited(_barcodeSub?.cancel());
        _barcodeSub = null;
        unawaited(_controller.stop());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_barcodeSub?.cancel());
    _barcodeSub = null;
    unawaited(_controller.dispose());
    super.dispose();
  }

  void _handleBarcodeCapture(BarcodeCapture capture) {
    if (_handled || _isManualDialogOpen || !mounted) {
      return;
    }

    var hasNonEmptyCode = false;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue?.trim();
      if (raw == null || raw.isEmpty) {
        continue;
      }
      hasNonEmptyCode = true;
      if (barcode.format != BarcodeFormat.ean13) {
        continue;
      }

      final normalized = normalizeIsbn(raw);
      if (isValidIsbn13(normalized)) {
        _handled = true;
        unawaited(_barcodeSub?.cancel());
        _barcodeSub = null;
        unawaited(_controller.stop());
        if (mounted) {
          Navigator.pop(context, normalized);
        }
        return;
      }
    }

    if (!hasNonEmptyCode) {
      return;
    }

    final now = DateTime.now();
    if (_lastInvalidWarningAt == null ||
        now.difference(_lastInvalidWarningAt!) >= const Duration(seconds: 2)) {
      _lastInvalidWarningAt = now;
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(const SnackBar(content: Text('Itu bukan barcode ISBN')));
    }
  }

  Future<void> _openManualIsbn() async {
    if (_handled || _isManualDialogOpen) {
      return;
    }
    _isManualDialogOpen = true;
    final isbn = await showIsbnInputDialog(context);
    _isManualDialogOpen = false;

    if (!mounted || isbn == null) {
      return;
    }

    _handled = true;
    unawaited(_barcodeSub?.cancel());
    _barcodeSub = null;
    unawaited(_controller.stop());
    Navigator.pop(context, isbn);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ValueListenableBuilder<MobileScannerState>(
      valueListenable: _controller,
      builder: (context, state, _) {
        final error = state.error;
        final isBlocked = error != null;

        final scaffold = Scaffold(
          extendBodyBehindAppBar: !isBlocked,
          backgroundColor: isBlocked
              ? colorScheme.surface
              : ScanPalette.background,
          appBar: isBlocked
              ? AppBar()
              : AppBar(
                  backgroundColor: ScanPalette.background.withValues(alpha: 0),
                  foregroundColor: ScanPalette.text,
                  elevation: 0,
                  scrolledUnderElevation: 0,
                  title: const Text(
                    'PINDAI ISBN',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                      color: ScanPalette.muted,
                    ),
                  ),
                ),
          body: Stack(
            fit: StackFit.expand,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final frameRect = ScanOverlay.computeFrameRect(
                    constraints.biggest,
                  );

                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      MobileScanner(
                        controller: _controller,
                        fit: BoxFit.cover,
                        scanWindow: frameRect,
                        placeholderBuilder: (_) =>
                            const ColoredBox(color: ScanPalette.background),
                        errorBuilder: (_, _) => const SizedBox.shrink(),
                      ),
                      if (!isBlocked) ...[
                        ScanOverlay(frameRect: frameRect),
                        _CameraOverlayControls(
                          frameBottom: frameRect.bottom,
                          onManualInput: _openManualIsbn,
                        ),
                      ],
                    ],
                  );
                },
              ),
              if (isBlocked)
                Positioned.fill(
                  child: ColoredBox(
                    color: colorScheme.surface,
                    child: SafeArea(
                      child: _BlockedCameraView(
                        isPermissionDenied:
                            error.errorCode ==
                            MobileScannerErrorCode.permissionDenied,
                        onManualInput: _openManualIsbn,
                        onFillManual: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );

        if (isBlocked) {
          return scaffold;
        }

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light,
          child: scaffold,
        );
      },
    );
  }
}

class _CameraOverlayControls extends StatelessWidget {
  const _CameraOverlayControls({
    required this.frameBottom,
    required this.onManualInput,
  });

  final double frameBottom;
  final VoidCallback onManualInput;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: frameBottom + 16,
      left: 24,
      right: 24,
      bottom: 0,
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 16).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: const Text(
                        'Arahkan kamera ke barcode ISBN di sampul belakang.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: ScanPalette.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(44, 44),
                        foregroundColor: ScanPalette.accent,
                      ),
                      onPressed: onManualInput,
                      child: const Text(
                        'Ketik ISBN manual',
                        style: TextStyle(
                          color: ScanPalette.accent,
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: ScanPalette.accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BlockedCameraView extends StatelessWidget {
  const _BlockedCameraView({
    required this.isPermissionDenied,
    required this.onManualInput,
    required this.onFillManual,
  });

  final bool isPermissionDenied;
  final VoidCallback onManualInput;
  final VoidCallback onFillManual;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final title = isPermissionDenied
        ? 'Izin kamera ditolak'
        : 'Kamera tidak tersedia';
    final message = isPermissionDenied
        ? 'PustakaMini butuh izin kamera untuk memindai barcode. Kamu tetap bisa mengetik ISBN atau mengisi form secara manual.'
        : 'Perangkat ini tidak punya kamera yang bisa dipakai. Kamu tetap bisa mengetik ISBN atau mengisi form secara manual.';

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 48).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.no_photography_outlined,
                  size: 48,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  style: textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: onManualInput,
                  child: const Text('Ketik ISBN manual'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: onFillManual,
                  child: const Text('Isi form manual'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
