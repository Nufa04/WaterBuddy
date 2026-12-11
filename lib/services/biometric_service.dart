
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class BiometricService {
  static final BiometricService instance =
  BiometricService._();

  BiometricService._();

  final LocalAuthentication _auth =
  LocalAuthentication();

  final FlutterSecureStorage _storage =
  const FlutterSecureStorage();

  static const String _biometricKey =
      'waterbuddy_biometric_enabled';

  // ==========================================
  // CHECK BIOMETRIC HARDWARE
  // ==========================================

  Future<bool> isBiometricSupported() async {
    try {
      return await _auth.canCheckBiometrics;
    } catch (_) {
      return false;
    }
  }

  // ==========================================
  // CHECK REGISTERED BIOMETRICS
  // ==========================================

  Future<bool> hasEnrolledBiometrics() async {
    try {
      final availableBiometrics =
      await _auth.getAvailableBiometrics();

      return availableBiometrics.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // ==========================================
  // CHECK BIOMETRIC PREFERENCE
  // ==========================================

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(
      key: _biometricKey,
    );

    return value == 'true';
  }

  // ==========================================
  // SAVE BIOMETRIC PREFERENCE
  // ==========================================

  Future<void> setBiometricEnabled(
      bool enabled,
      ) async {
    await _storage.write(
      key: _biometricKey,
      value: enabled.toString(),
    );
  }

  // ==========================================
  // AUTHENTICATE USER
  // ==========================================

  Future<bool> authenticate() async {
    try {
      final supported =
      await isBiometricSupported();

      if (!supported) {
        return false;
      }

      final enrolled =
      await hasEnrolledBiometrics();

      if (!enrolled) {
        return false;
      }

      final authenticated =
      await _auth.authenticate(
        localizedReason:
        'Verify your identity to unlock WaterBuddy.',

        biometricOnly: true,

        persistAcrossBackgrounding: false,
      );

      return authenticated;
    } catch (_) {
      return false;
    }
  }

  // ==========================================
  // ENABLE BIOMETRIC AUTHENTICATION
  // ==========================================

  Future<bool> enableBiometric() async {
    final authenticated = await authenticate();

    if (!authenticated) {
      return false;
    }

    await setBiometricEnabled(true);

    return true;
  }

  // ==========================================
  // DISABLE BIOMETRIC AUTHENTICATION
  // ==========================================

  Future<void> disableBiometric() async {
    await _storage.delete(
      key: _biometricKey,
    );
  }
}
