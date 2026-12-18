import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../navigation/route_const.dart';
import 'onboarding_form.dart';

class Onboarding1Page extends StatelessWidget {
  const Onboarding1Page({super.key});

  @override
  Widget build(BuildContext context) => OnboardingForm(
    title: 'Quản lý bán hàng mọi lúc, mọi nơi',
    description:
        'Theo dõi doanh thu, đơn hàng và khách hàng ngay trên điện thoại, cập nhật liên tục.',
    artwork: LayoutBuilder(
      builder: (context, constraints) => _DashboardArtwork(
        width: constraints.maxWidth,
        height: constraints.maxHeight,
      ),
    ),
    index: 0,
    onContinue: () => context.goNamed(AppRouteName.onboarding2),
  );
}

const _greenDark = Color(0xFF08765D);
const _smallLabel = TextStyle(
  color: Color(0xFF65736E),
  fontSize: 8,
  fontWeight: FontWeight.w500,
);
const _strongLabel = TextStyle(
  color: Color(0xFF17251F),
  fontSize: 13,
  fontWeight: FontWeight.w800,
);
const _cardTitle = TextStyle(
  color: Color(0xFF17251F),
  fontSize: 9,
  fontWeight: FontWeight.w800,
);
const _tinyLabel = TextStyle(
  color: Color(0xFF72817B),
  fontSize: 7,
  height: 1.1,
);
const _cardShadow = [
  BoxShadow(color: Color(0x26003427), blurRadius: 14, offset: Offset(0, 5)),
];

class _DashboardArtwork extends StatelessWidget {
  const _DashboardArtwork({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: width * .08,
          top: height * .22,
          width: width * .69,
          height: height * .29,
          child: Container(
            padding: const EdgeInsets.fromLTRB(13, 11, 13, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: _cardShadow,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Doanh thu hôm nay', style: _smallLabel),
                const SizedBox(height: 3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text('18.500.000 đ', style: _strongLabel),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6F8EF),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        '+12.8%',
                        style: TextStyle(
                          color: _greenDark,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                const Expanded(child: _TrendChart()),
              ],
            ),
          ),
        ),
        Positioned(
          right: width * .07,
          top: height * .62,
          width: width * .48,
          height: 57,
          child: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
              boxShadow: _cardShadow,
            ),
            child: Row(
              children: [
                Container(
                  width: 29,
                  height: 29,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F0FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '42',
                    style: TextStyle(
                      color: Color(0xFF3869C8),
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Đơn hàng mới', style: _cardTitle),
                      SizedBox(height: 2),
                      Text(
                        'Cập nhật theo thời gian thực',
                        style: _tinyLabel,
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart();

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _TrendPainter(), child: const SizedBox.expand());
}

class _TrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * .78)
      ..cubicTo(
        size.width * .14,
        size.height * .69,
        size.width * .19,
        size.height * .67,
        size.width * .31,
        size.height * .65,
      )
      ..cubicTo(
        size.width * .44,
        size.height * .64,
        size.width * .47,
        size.height * .48,
        size.width * .61,
        size.height * .55,
      )
      ..cubicTo(
        size.width * .73,
        size.height * .64,
        size.width * .79,
        size.height * .32,
        size.width,
        size.height * .35,
      );
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(area, Paint()..color = const Color(0xFFCFF7E5))
      ..drawPath(
        path,
        Paint()
          ..color = _greenDark
          ..strokeWidth = 1.7
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
