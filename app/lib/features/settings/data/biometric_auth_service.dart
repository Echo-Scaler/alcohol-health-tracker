import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

abstract class BiometricAuthService {
  Future<bool> authenticate({required String localizedReason});
}

class LocalAuthBiometricService implements BiometricAuthService {
  LocalAuthBiometricService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  bool get _supportsNativeBiometrics {
    if (kIsWeb) {
      return false;
    }
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    if (!_supportsNativeBiometrics) {
      // Graceful fallback on Web/Desktop where native biometric APIs are absent.
      return true;
    }
    try {
      final supported = await _localAuth.isDeviceSupported();
      if (!supported) {
        return true;
      }
      return await _localAuth.authenticate(
        localizedReason: localizedReason,
      );
    } on PlatformException {
      return false;
    }
  }
}

final biometricAuthServiceProvider = Provider<BiometricAuthService>((ref) {
  return LocalAuthBiometricService();
});
