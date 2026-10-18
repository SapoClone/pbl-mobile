import 'package:flutter/foundation.dart';

class Env {
  static String get restApiEndpoint {
    const configured = String.fromEnvironment('REST_API_ENDPOINT');
    if (configured.isNotEmpty) return configured;

    if (kIsWeb) return 'http://localhost:3000';
    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:3000'
        : 'http://localhost:3000';
  }
}
