import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../navigation/route_const.dart';
import 'onboarding_form.dart';

class Onboarding2Page extends StatelessWidget {
  const Onboarding2Page({super.key});

  @override
  Widget build(BuildContext context) => OnboardingForm(
    title: 'Gom đơn từ mọi kênh về một nơi',
    description:
        'Shopee, Lazada, POS và Website được đồng bộ, bạn không còn bỏ sót đơn nào.',
    artwork: LayoutBuilder(
      builder: (context, constraints) => _ChannelsArtwork(
        width: constraints.maxWidth,
        height: constraints.maxHeight,
      ),
    ),
    index: 1,
    onContinue: () => context.goNamed(AppRouteName.onboarding3),
  );
}

const _cardShadow = [
  BoxShadow(color: Color(0x26003427), blurRadius: 14, offset: Offset(0, 5)),
];
const _greenDark = Color(0xFF08765D);

class _ChannelsArtwork extends StatelessWidget {
  const _ChannelsArtwork({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final side = math.min(width * .235, height * .52);
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(painter: const _ChannelLinesPainter()),
        ),
        Positioned(
          left: (width - side) / 2,
          top: height * .64 - side / 2,
          width: side,
          height: side,
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(19),
              boxShadow: _cardShadow,
            ),
            child: const Text(
              '24h',
              style: TextStyle(
                color: _greenDark,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        Positioned(
          left: width * .05,
          top: height * .16,
          child: const _ChannelPill(
            letter: 'S',
            label: 'Shopee',
            color: Color(0xFFF38740),
          ),
        ),
        Positioned(
          right: width * .05,
          top: height * .22,
          child: const _ChannelPill(
            letter: 'L',
            label: 'Lazada',
            color: Color(0xFF8A5DE8),
          ),
        ),
        Positioned(
          left: width * .05,
          top: height * .73,
          child: const _ChannelPill(
            letter: 'P',
            label: 'POS',
            color: Color(0xFF09A982),
          ),
        ),
        Positioned(
          right: width * .05,
          top: height * .70,
          child: const _ChannelPill(
            letter: 'W',
            label: 'Website',
            color: Color(0xFF3979E7),
          ),
        ),
      ],
    );
  }
}

class _ChannelPill extends StatelessWidget {
  const _ChannelPill({
    required this.letter,
    required this.label,
    required this.color,
  });

  final String letter;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 10, 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: _cardShadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 21,
            height: 21,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .16),
              shape: BoxShape.circle,
            ),
            child: Text(
              letter,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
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
}

class _ChannelLinesPainter extends CustomPainter {
  const _ChannelLinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const center = Offset(.5, .64);
    const points = [
      Offset(.12, .21),
      Offset(.84, .25),
      Offset(.12, .77),
      Offset(.84, .74),
    ];
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .58)
      ..strokeWidth = 1.2;
    for (final point in points) {
      final start = Offset(center.dx * size.width, center.dy * size.height);
      final end = Offset(point.dx * size.width, point.dy * size.height);
      final distance = (end - start).distance;
      final direction = (end - start) / distance;
      for (var d = 0.0; d < distance; d += 7) {
        canvas.drawCircle(start + direction * d, 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
