import 'package:flutter/material.dart';

import 'onboarding_form.dart';

class Onboarding3Page extends StatelessWidget {
  const Onboarding3Page({super.key});

  @override
  Widget build(BuildContext context) => OnboardingForm(
    title: 'Kiểm soát tồn kho chính xác',
    description:
        'Quét barcode để kiểm kho nhanh và nhận cảnh báo khi sản phẩm sắp hết.',
    artwork: LayoutBuilder(
      builder: (context, constraints) => _InventoryArtwork(
        width: constraints.maxWidth,
        height: constraints.maxHeight,
      ),
    ),
    index: 2,
    isLast: true,
    onContinue: _noAction,
  );
}

void _noAction() {}

const _smallLabel = TextStyle(
  color: Color(0xFF65736E),
  fontSize: 8,
  fontWeight: FontWeight.w500,
);
const _tinyLabel = TextStyle(
  color: Color(0xFF72817B),
  fontSize: 7,
  height: 1.1,
);
const _cardShadow = [
  BoxShadow(color: Color(0x26003427), blurRadius: 14, offset: Offset(0, 5)),
];

class _InventoryArtwork extends StatelessWidget {
  const _InventoryArtwork({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: width * .18,
          top: height * .22,
          width: width * .64,
          height: height * .28,
          child: Container(
            padding: const EdgeInsets.fromLTRB(13, 12, 13, 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: _cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Basic cotton T-shirt', style: _smallLabel),
                const SizedBox(height: 10),
                const Expanded(child: _BarcodeArt()),
                const SizedBox(height: 5),
                const Text('TS-BASIC-001', style: _tinyLabel),
              ],
            ),
          ),
        ),
        Positioned(
          left: width * .11,
          top: height * .455,
          child: const _StatusPill(
            icon: '!',
            text: 'Sắp hết: 12',
            color: Color(0xFFF2B94B),
          ),
        ),
        Positioned(
          right: width * .08,
          top: height * .515,
          child: const _StatusPill(
            icon: '✓',
            text: 'Tồn kho: 256',
            color: Color(0xFF12A978),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.icon,
    required this.text,
    required this.color,
  });

  final String icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: _cardShadow,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 8,
          backgroundColor: color.withValues(alpha: .18),
          child: Text(
            icon,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 8,
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF263831),
            fontSize: 9,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _BarcodeArt extends StatelessWidget {
  const _BarcodeArt();

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _BarcodePainter(), child: const SizedBox.expand());
}

class _BarcodePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const widths = [
      2,
      1,
      3,
      1,
      2,
      2,
      1,
      4,
      1,
      2,
      3,
      1,
      1,
      3,
      2,
      1,
      4,
      2,
      1,
      3,
      1,
      2,
      1,
      4,
      2,
      1,
      3,
      2,
      1,
      1,
      3,
      1,
      2,
      4,
      1,
      2,
      1,
      3,
    ];
    final totalUnits =
        widths.fold<int>(0, (sum, value) => sum + value) + widths.length;
    final unit = size.width / totalUnits;
    var x = 0.0;
    final paint = Paint()..color = const Color(0xFF17251F);
    for (var index = 0; index < widths.length; index++) {
      canvas.drawRect(
        Rect.fromLTWH(x, 2, widths[index] * unit, size.height * .67),
        paint,
      );
      x += (widths[index] + 1) * unit;
    }
    canvas.drawLine(
      Offset(0, size.height * .82),
      Offset(size.width, size.height * .82),
      Paint()
        ..color = const Color(0xFF15BC8A)
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
