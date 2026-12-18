import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../core/di/di.dart';

class AppConfiguration {
  AppConfiguration._();

  static const onboardingCompletedKey = 'onboarding_completed';
  static bool hasCompletedOnboarding = false;

  static Future<void> ensureAppConfiguration() async {
    await ScreenUtil.ensureScreenSize();
    await configureInjection();
    final preferences = await SharedPreferences.getInstance();
    hasCompletedOnboarding =
        preferences.getBool(onboardingCompletedKey) ?? false;
  }

  static const mainAppSize = Size(375, 812);
}
