import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../../../core/theme/app_theme.dart';

class BarcodeScannerPage extends StatefulWidget {
  const BarcodeScannerPage({super.key});

  @override
  State<BarcodeScannerPage> createState() => _BarcodeScannerPageState();
}

class _BarcodeScannerPageState extends State<BarcodeScannerPage> {
  final MobileScannerController _controller = MobileScannerController();
  String? _scannedCode;
  _HalalResult? _result;
  bool _isScanning = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (!_isScanning) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() {
      _isScanning = false;
      _scannedCode = barcode!.rawValue;
      _result = _checkHalalStatus(_scannedCode!);
    });
  }

  // Simulated halal check — in production, call a halal product API
  _HalalResult _checkHalalStatus(String barcode) {
    // Demo logic
    final lastDigit = int.tryParse(barcode.substring(barcode.length - 1)) ?? 0;
    if (lastDigit >= 7) {
      return _HalalResult(
        status: HalalProductStatus.halal,
        productName: 'Product #$barcode',
        message: 'This product is certified Halal',
        confidence: 92,
      );
    } else if (lastDigit >= 4) {
      return _HalalResult(
        status: HalalProductStatus.unknown,
        productName: 'Product #$barcode',
        message: 'Halal status unknown — check ingredients',
        confidence: 50,
      );
    } else {
      return _HalalResult(
        status: HalalProductStatus.notHalal,
        productName: 'Product #$barcode',
        message: 'This product may contain non-halal ingredients',
        confidence: 15,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Halal Barcode Scanner'),
        actions: [
          IconButton(
            onPressed: () => _controller.toggleTorch(),
            icon: const Icon(Icons.flashlight_on),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),

          // Scan overlay
          if (_isScanning) _buildScanOverlay(),

          // Result sheet
          if (_result != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildResultSheet(),
            ),
        ],
      ),
    );
  }

  Widget _buildScanOverlay() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.gold, width: 3),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Point camera at barcode',
              style: TextStyle(
                fontFamily: 'Cairo',
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultSheet() {
    final r = _result!;
    final color = r.status == HalalProductStatus.halal
        ? AppColors.halalGreen
        : r.status == HalalProductStatus.notHalal
            ? AppColors.error
            : AppColors.warning;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              r.status == HalalProductStatus.halal
                  ? Icons.check_circle
                  : r.status == HalalProductStatus.notHalal
                      ? Icons.cancel
                      : Icons.help,
              color: color,
              size: 36,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            r.status == HalalProductStatus.halal
                ? '✓ HALAL'
                : r.status == HalalProductStatus.notHalal
                    ? '✗ NOT HALAL'
                    : '? UNKNOWN',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(r.productName,
              style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 16,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(r.message,
              style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 14,
                  color: AppColors.textSecondary),
              textAlign: TextAlign.center),
          const SizedBox(height: 16),
          // Confidence bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: r.confidence / 100,
              backgroundColor: color.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 4),
          Text('Confidence: ${r.confidence}%',
              style: const TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12,
                  color: AppColors.textHint)),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() {
                _result = null;
                _isScanning = true;
                _scannedCode = null;
              }),
              child: const Text('Scan Another'),
            ),
          ),
        ],
      ),
    );
  }
}

enum HalalProductStatus { halal, notHalal, unknown }

class _HalalResult {
  final HalalProductStatus status;
  final String productName;
  final String message;
  final int confidence;

  _HalalResult({
    required this.status,
    required this.productName,
    required this.message,
    required this.confidence,
  });
}
