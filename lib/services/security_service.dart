
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecurityService {
  static final SecurityService instance =
  SecurityService._();

  SecurityService._();

  final FlutterSecureStorage _storage =
  const FlutterSecureStorage();

  static const String _pinKey =
      'waterbuddy_security_pin';

  static const String _attemptKey =
      'waterbuddy_failed_attempts';

  static const String _lockoutKey =
      'waterbuddy_lockout_until';

  static const int maxAttempts = 5;
  static const int lockoutSeconds = 30;

  // Check PIN format
  bool isValidPin(String pin) {
    return RegExp(r'^[0-9]{4}$').hasMatch(pin);
  }

  // Generate random secret key
  String _generateSecret() {
    final random = Random.secure();

    final bytes = List<int>.generate(
      32,
          (_) => random.nextInt(256),
    );

    return base64UrlEncode(bytes);
  }

  // Generate PIN verification hash
  String _hashPin(
      String pin,
      String secret,
      ) {
    final hmac = Hmac(
      sha256,
      base64Url.decode(secret),
    );

    return hmac.convert(
      utf8.encode(pin),
    ).toString();
  }

  // Check whether PIN Lock is enabled
  Future<bool> isPinEnabled() async {
    final value = await _storage.read(
      key: _pinKey,
    );

    return value != null && value.isNotEmpty;
  }

  // Create new PIN
  Future<void> createPin(String pin) async {
    if (!isValidPin(pin)) {
      throw Exception(
        'PIN must contain four digits.',
      );
    }

    if (await isPinEnabled()) {
      throw Exception(
        'PIN Lock is already enabled.',
      );
    }

    await _savePin(pin);
  }

  // Save PIN verification information
  Future<void> _savePin(String pin) async {
    final secret = _generateSecret();
    final hash = _hashPin(pin, secret);

    await _storage.write(
      key: _pinKey,
      value: jsonEncode({
        'secret': secret,
        'hash': hash,
      }),
    );

    await resetAttempts();
  }

  // Check remaining lockout duration
  Future<int> getRemainingLockout() async {
    final value = await _storage.read(
      key: _lockoutKey,
    );

    if (value == null) return 0;

    final timestamp = int.tryParse(value);

    if (timestamp == null) return 0;

    final remaining = timestamp -
        DateTime.now().millisecondsSinceEpoch;

    if (remaining <= 0) {
      await resetAttempts();
      return 0;
    }

    return (remaining / 1000).ceil();
  }

  // Get failed attempts
  Future<int> getFailedAttempts() async {
    final value = await _storage.read(
      key: _attemptKey,
    );

    return int.tryParse(value ?? '0') ?? 0;
  }

  // Register incorrect PIN attempt
  Future<void> _registerFailedAttempt() async {
    final attempts =
        await getFailedAttempts() + 1;

    await _storage.write(
      key: _attemptKey,
      value: attempts.toString(),
    );

    if (attempts >= maxAttempts) {
      final lockoutUntil = DateTime.now()
          .add(
        const Duration(
          seconds: lockoutSeconds,
        ),
      )
          .millisecondsSinceEpoch;

      await _storage.write(
        key: _lockoutKey,
        value: lockoutUntil.toString(),
      );
    }
  }

  // Verify entered PIN
  Future<bool> verifyPin(String pin) async {
    if (!isValidPin(pin)) return false;

    final remaining =
    await getRemainingLockout();

    if (remaining > 0) return false;

    final storedData = await _storage.read(
      key: _pinKey,
    );

    if (storedData == null) return false;

    final data = jsonDecode(storedData)
    as Map<String, dynamic>;

    final secret = data['secret'] as String;
    final savedHash = data['hash'] as String;

    final enteredHash = _hashPin(
      pin,
      secret,
    );

    if (enteredHash == savedHash) {
      await resetAttempts();
      return true;
    }

    await _registerFailedAttempt();

    return false;
  }

  // Change existing PIN
  Future<bool> changePin({
    required String currentPin,
    required String newPin,
  }) async {
    if (!isValidPin(newPin)) {
      throw Exception(
        'New PIN must contain four digits.',
      );
    }

    final verified =
    await verifyPin(currentPin);

    if (!verified) return false;

    await _savePin(newPin);

    return true;
  }

  // Disable PIN Lock
  Future<bool> removePin(String currentPin) async {
    final verified =
    await verifyPin(currentPin);

    if (!verified) return false;

    await _storage.delete(
      key: _pinKey,
    );

    await resetAttempts();

    return true;
  }

  // Reset failed attempts
  Future<void> resetAttempts() async {
    await _storage.delete(
      key: _attemptKey,
    );

    await _storage.delete(
      key: _lockoutKey,
    );
  }
}
