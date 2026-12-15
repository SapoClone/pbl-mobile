import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../common/resources/app_config.dart';
import '../../common/resources/app_theme.dart';
import '../../navigation/route_const.dart';

const _green = Color(0xFF078867);
const _greenDark = Color(0xFF08765D);
const _greenLight = Color(0xFF19A978);

class OnboardingForm extends StatelessWidget {
  const OnboardingForm({
    super.key,
    required this.title,
    required this.description,
    required this.artwork,
    required this.index,
    required this.onContinue,
    this.isLast = false,
  });

  final String title;
  final String description;
  final Widget artwork;
  final int index;
  final bool isLast;
  final VoidCallback onContinue;

  Future<void> _finish(BuildContext context) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(AppConfiguration.onboardingCompletedKey, true);
    AppConfiguration.hasCompletedOnboarding = true;
    if (context.mounted) context.goNamed(AppRouteName.signIn);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _green,
        body: GestureDetector(
          onHorizontalDragEnd: (details) {
            final velocity = details.primaryVelocity ?? 0;
            if (velocity < -250 && !isLast) {
              onContinue();
            } else if (velocity > 250 && index > 0) {
              context.goNamed(
                index == 2 ? AppRouteName.onboarding2 : AppRouteName.onboarding,
              );
            }
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final safeBottom = MediaQuery.paddingOf(context).bottom;
              final sheetTop = constraints.maxHeight * .555;
              return Stack(
                fit: StackFit.expand,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [_greenDark, _green, _greenLight],
                        stops: [0, .55, 1],
                      ),
                    ),
                  ),
                  const _GreenDecoration(),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: sheetTop,
                    child: ClipRect(child: IgnorePointer(child: artwork)),
                  ),
                  Positioned(
                    top: 0,
                    right: 16,
                    child: SafeArea(
                      bottom: false,
                      child: TextButton(
                        onPressed: () => _finish(context),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: const Color(
                            0xFF006F55,
                          ).withValues(alpha: .72),
                          minimumSize: const Size(0, 32),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: const StadiumBorder(),
                        ),
                        child: const Text(
                          'Bỏ qua',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: sheetTop,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        17,
                        20,
                        math.max(16, safeBottom),
                      ),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x1A003D2D),
                            blurRadius: 12,
                            offset: Offset(0, -3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: List.generate(3, (dotIndex) {
                              final active = dotIndex == index;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                margin: const EdgeInsets.only(right: 5),
                                width: active ? 17 : 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: active
                                      ? _greenDark
                                      : const Color(0xFFD5E9E2),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 19),
                          Text(
                            title,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              color: Color(0xFF12251F),
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              height: 1.16,
                              letterSpacing: -.35,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            description,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontFamily,
                              color: Color(0xFF63716D),
                              fontSize: 11,
                              height: 1.45,
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: FilledButton(
                              onPressed: isLast
                                  ? () => _finish(context)
                                  : onContinue,
                              style: FilledButton.styleFrom(
                                backgroundColor: _greenDark,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: Text(
                                isLast ? 'Bắt đầu' : 'Tiếp tục',
                                style: const TextStyle(
                                  fontFamily: AppTheme.fontFamily,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _GreenDecoration extends StatelessWidget {
  const _GreenDecoration();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Positioned(
              right: -constraints.maxWidth * .16,
              top: constraints.maxHeight * .08,
              child: _circle(constraints.maxWidth * .55, .09),
            ),
            Positioned(
              left: -constraints.maxWidth * .24,
              top: constraints.maxHeight * .36,
              child: _circle(constraints.maxWidth * .48, .08),
            ),
            Positioned(
              right: constraints.maxWidth * .16,
              top: constraints.maxHeight * .43,
              child: _circle(constraints.maxWidth * .18, .04),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: opacity),
      shape: BoxShape.circle,
    ),
  );
}
