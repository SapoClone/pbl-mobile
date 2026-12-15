import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../common/resources/app_colors.dart';
import '../../../common/resources/app_theme.dart';

const _blue = AppColors.brand;
const _fontFamily = AppTheme.fontFamily;

class ProductScanPage extends StatefulWidget {
  const ProductScanPage({super.key});

  @override
  State<ProductScanPage> createState() => _ProductScanPageState();
}

class _ProductScanPageState extends State<ProductScanPage> {
  final MobileScannerController _controller = MobileScannerController();
  String? _scannedCode;

  Future<void> _handleDetection(BarcodeCapture capture) async {
    if (_scannedCode != null) return;

    final code = capture.barcodes
        .map((barcode) => barcode.rawValue)
        .firstWhere(
          (value) => value != null && value.isNotEmpty,
          orElse: () => null,
        );
    if (code == null || !mounted) return;

    setState(() => _scannedCode = code);
    await _controller.stop();
  }

  Future<void> _scanAgain() async {
    setState(() => _scannedCode = null);
    await _controller.start();
  }

  Future<void> _enterCodeManually() async {
    final inputController = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Nhập mã sản phẩm'),
        content: TextField(
          controller: inputController,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(hintText: 'SKU / Barcode'),
          onSubmitted: (value) => Navigator.of(dialogContext).pop(value.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(inputController.text.trim()),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
    inputController.dispose();

    if (!mounted || code == null || code.isEmpty) return;
    await _controller.stop();
    setState(() => _scannedCode = code);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10151D),
      appBar: AppBar(
        backgroundColor: const Color(0xFF111722),
        foregroundColor: Colors.white,
        leading: IconButton(
          onPressed: () => context.pop(_scannedCode),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text(
          'Quét mã sản phẩm',
          style: TextStyle(
            fontFamily: _fontFamily,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) => IconButton(
              tooltip: state.torchState == TorchState.on
                  ? 'Tắt đèn pin'
                  : 'Bật đèn pin',
              onPressed: _scannedCode == null ? _controller.toggleTorch : null,
              icon: Icon(
                state.torchState == TorchState.on
                    ? Icons.flash_on_rounded
                    : Icons.flash_off_rounded,
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_scannedCode == null)
            MobileScanner(
              controller: _controller,
              onDetect: _handleDetection,
              errorBuilder: (context, error) => _CameraError(
                message: error.errorCode.message,
                onEnterManually: _enterCodeManually,
              ),
            )
          else
            const ColoredBox(color: Color(0xFF10151D)),
          if (_scannedCode == null) ...[
            const _ScannerOverlay(),
            Positioned(
              top: 28,
              left: 24,
              right: 24,
              child: Text(
                'Đưa barcode vào trong khung để quét',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: _fontFamily,
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.8),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 28,
              child: OutlinedButton.icon(
                onPressed: _enterCodeManually,
                icon: const Icon(Icons.keyboard_alt_outlined),
                label: const Text('Nhập mã thủ công'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.7)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ] else
            _ScanResult(
              code: _scannedCode!,
              onScanAgain: _scanAgain,
              onFinish: () => context.pop(_scannedCode),
            ),
        ],
      ),
    );
  }
}

class _ScannerOverlay extends StatelessWidget {
  const _ScannerOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: Container(
          width: 300,
          height: 180,
          decoration: BoxDecoration(
            border: Border.all(color: _blue, width: 3),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: _blue.withValues(alpha: 0.32), blurRadius: 18),
            ],
          ),
          child: Align(
            alignment: Alignment.center,
            child: Container(height: 2, color: _blue.withValues(alpha: 0.75)),
          ),
        ),
      ),
    );
  }
}

class _ScanResult extends StatelessWidget {
  const _ScanResult({
    required this.code,
    required this.onScanAgain,
    required this.onFinish,
  });

  final String code;
  final VoidCallback onScanAgain;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: const Color(0xFF1C2634),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_rounded, color: _blue, size: 54),
              const SizedBox(height: 14),
              const Text(
                'Đã nhận diện mã',
                style: TextStyle(
                  color: Colors.white,
                  fontFamily: _fontFamily,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              SelectableText(
                code,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontFamily: _fontFamily,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: () => Clipboard.setData(ClipboardData(text: code)),
                icon: const Icon(Icons.copy_rounded),
                label: const Text('Sao chép mã'),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onScanAgain,
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: const Text('Quét mã khác'),
                ),
              ),
              TextButton(onPressed: onFinish, child: const Text('Hoàn tất')),
            ],
          ),
        ),
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.message, required this.onEnterManually});

  final String message;
  final VoidCallback onEnterManually;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.no_photography_outlined,
              color: Colors.white70,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Không thể mở camera',
              style: TextStyle(color: Colors.white, fontSize: 17),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onEnterManually,
              icon: const Icon(Icons.keyboard_alt_outlined),
              label: const Text('Nhập mã thủ công'),
            ),
          ],
        ),
      ),
    );
  }
}
