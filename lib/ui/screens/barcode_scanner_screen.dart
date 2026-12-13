import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScannedPerfumeMatch {
  final String barcode;
  final String? nameEn;
  final String? nameAr;
  final String? brandEn;
  final String? brandAr;

  const ScannedPerfumeMatch({
    required this.barcode,
    this.nameEn,
    this.nameAr,
    this.brandEn,
    this.brandAr,
  });
}

class BarcodeScannerScreen extends StatefulWidget {
  final bool isArabic;

  const BarcodeScannerScreen({super.key, this.isArabic = true});

  @override
  State<BarcodeScannerScreen> createState() => _BarcodeScannerScreenState();
}

class _BarcodeScannerScreenState extends State<BarcodeScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _hasScanned = false;
  bool _torchOn = false;

  static const Map<String, Map<String, String>> _knownBarcodes = {
    '3348901486385': {
      'nameEn': 'Sauvage Eau de Parfum',
      'nameAr': 'سوفاج أو دو بارفان',
      'brandEn': 'Dior',
      'brandAr': 'ديور',
    },
    '3145891073607': {
      'nameEn': 'Bleu de Chanel EDP',
      'nameAr': 'بلو دو شانيل',
      'brandEn': 'Chanel',
      'brandAr': 'شانيل',
    },
    '3508441001114': {
      'nameEn': 'Aventus',
      'nameAr': 'أفينتوس',
      'brandEn': 'Creed',
      'brandAr': 'كريد',
    },
    '3700559603116': {
      'nameEn': 'Baccarat Rouge 540',
      'nameAr': 'باكارا روج 540',
      'brandEn': 'Maison Francis Kurkdjian',
      'brandAr': 'مايسون فرانسيس كوركدجيان',
    },
    '888066000536': {
      'nameEn': 'Oud Wood',
      'nameAr': 'عود وود',
      'brandEn': 'Tom Ford',
      'brandAr': 'توم فورد',
    },
    '888066000512': {
      'nameEn': 'Tuscan Leather',
      'nameAr': 'توسكان ليذر',
      'brandEn': 'Tom Ford',
      'brandAr': 'توم فورد',
    },
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.isNotEmpty) {
        _hasScanned = true;
        final match = _knownBarcodes[raw];
        Navigator.of(context).pop(
          ScannedPerfumeMatch(
            barcode: raw,
            nameEn: match?['nameEn'],
            nameAr: match?['nameAr'],
            brandEn: match?['brandEn'],
            brandAr: match?['brandAr'],
          ),
        );
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isArabic ? 'مسح باركود العطر' : 'Scan Perfume Barcode';
    final hint = widget.isArabic
        ? 'وجّه الكاميرا نحو باركود علبة العطر'
        : 'Align the perfume box barcode inside the frame';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0D),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFFF5F2EB),
        title: Text(title),
        actions: [
          IconButton(
            icon: Icon(_torchOn ? Icons.flash_on : Icons.flash_off),
            color: const Color(0xFFD4AF37),
            onPressed: () {
              _controller.toggleTorch();
              setState(() => _torchOn = !_torchOn);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
          ),
          Center(
            child: Container(
              width: 260,
              height: 160,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
          Positioned(
            bottom: 48,
            left: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xCC0A0A0D),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x4DD4AF37)),
              ),
              child: Text(
                hint,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFF5F2EB), fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
