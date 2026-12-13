import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const bool allowHttp = bool.fromEnvironment(
    'ALLOW_HTTP',
    defaultValue: false,
  );
  static const bool _hasOtpUji = bool.hasEnvironment('OTP_UJI');
  static const bool _envOtpUji = bool.fromEnvironment(
    'OTP_UJI',
    defaultValue: false,
  );

  static bool get otpUji => resolveOtpUji();

  static bool resolveOtpUji({
    bool isDebug = kDebugMode,
    bool hasEnvOtpUji = _hasOtpUji,
    bool envOtpUji = _envOtpUji,
  }) {
    if (hasEnvOtpUji) {
      return envOtpUji;
    }
    return isDebug;
  }

  static bool shouldShowDebugOtpHint({
    bool isDebug = kDebugMode,
    bool? otpUjiValue,
  }) {
    return isDebug && (otpUjiValue ?? otpUji);
  }

  static String get baseUrl => resolveBaseUrl();

  static String resolveBaseUrl({
    String? envBaseUrl,
    bool isRelease = kReleaseMode,
    bool isWeb = kIsWeb,
    TargetPlatform? targetPlatform,
  }) {
    final configured = (envBaseUrl ?? _envBaseUrl).trim();
    if (configured.isNotEmpty) {
      return configured.replaceAll(RegExp(r'/+$'), '');
    }

    if (isRelease) {
      return '';
    }

    if (isWeb) {
      return 'http://127.0.0.1:8000/api';
    }

    if ((targetPlatform ?? defaultTargetPlatform) == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }

    return 'http://127.0.0.1:8000/api';
  }

  static String? validateBaseUrl(
    String baseUrl, {
    bool isRelease = kReleaseMode,
    bool allowHttpInRelease = allowHttp,
  }) {
    final trimmed = baseUrl.trim();
    if (trimmed.isEmpty) {
      return 'Alamat server belum dikonfigurasi.';
    }

    if (isRelease &&
        !allowHttpInRelease &&
        trimmed.toLowerCase().startsWith('http://')) {
      return 'Alamat server harus https.';
    }

    return null;
  }
}
