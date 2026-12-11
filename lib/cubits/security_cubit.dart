
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/security_service.dart';
import '../services/biometric_service.dart';
import 'security_state.dart';

class SecurityCubit extends Cubit<SecurityState> {
  SecurityCubit() : super(const SecurityState());

  final SecurityService _service =
      SecurityService.instance;

  final BiometricService _biometricService =
      BiometricService.instance;

  Timer? _lockoutTimer;

  bool get _isBusy =>
      state.isLoading ||
          state.isBiometricLoading;

  // LOAD SECURITY SETTINGS

  Future<void> loadSettings() async {
    if (_isBusy) return;

    emit(state.copyWith(isLoading: true));

    try {
      final enabled =
      await _service.isPinEnabled();

      final remaining =
      await _service.getRemainingLockout();

      final attempts =
      await _service.getFailedAttempts();

      final biometricSupported =
      await _biometricService
          .isBiometricSupported();

      final biometricEnrolled =
      await _biometricService
          .hasEnrolledBiometrics();

      final biometricEnabled =
      await _biometricService
          .isBiometricEnabled();

      if (!enabled && biometricEnabled) {
        await _biometricService
            .disableBiometric();
      }

      if (isClosed) return;

      emit(state.copyWith(
        isPinEnabled: enabled,
        isUnlocked: !enabled,
        isInitialized: true,
        isLoading: false,

        isBiometricSupported:
        biometricSupported,

        hasEnrolledBiometrics:
        biometricEnrolled,

        isBiometricEnabled:
        enabled && biometricEnabled,

        failedAttempts: attempts,
        lockoutRemaining: remaining,
      ));

      if (remaining > 0) {
        _startLockoutTimer();
      }
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isInitialized: false,
        isUnlocked: false,
        isLoading: false,
        error: 'Unable to load security settings.',
      ));
    }
  }

  // REFRESH BIOMETRIC AVAILABILITY

  Future<void> refreshBiometricStatus() async {
    if (_isBusy) return;

    try {
      final supported =
      await _biometricService
          .isBiometricSupported();

      final enrolled =
      await _biometricService
          .hasEnrolledBiometrics();

      if (isClosed) return;

      emit(state.copyWith(
        isBiometricSupported: supported,
        hasEnrolledBiometrics: enrolled,
      ));
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isBiometricSupported: false,
        hasEnrolledBiometrics: false,
      ));
    }
  }

  // CREATE SECURITY PIN

  Future<bool> createPin(
      String pin,
      String confirmPin,
      ) async {
    if (_isBusy) return false;

    if (!_service.isValidPin(pin)) {
      emit(state.copyWith(
        error: 'Please enter a four-digit PIN.',
      ));

      return false;
    }

    if (pin != confirmPin) {
      emit(state.copyWith(
        error: 'PINs do not match.',
      ));

      return false;
    }

    emit(state.copyWith(isLoading: true));

    try {
      await _service.createPin(pin);

      if (isClosed) return false;

      emit(state.copyWith(
        isPinEnabled: true,
        isUnlocked: true,
        isLoading: false,
        isBiometricEnabled: false,
        failedAttempts: 0,
        lockoutRemaining: 0,
        message: 'PIN Lock enabled successfully.',
      ));

      return true;
    } catch (e) {
      if (isClosed) return false;

      emit(state.copyWith(
        isLoading: false,
        error: 'Unable to create PIN.',
      ));

      return false;
    }
  }

  // UNLOCK USING SECURITY PIN

  Future<bool> unlock(String pin) async {
    if (_isBusy ||
        !state.isPinEnabled ||
        state.lockoutRemaining > 0) {
      return false;
    }

    emit(state.copyWith(isLoading: true));

    try {
      final verified =
      await _service.verifyPin(pin);

      if (isClosed) return false;

      if (verified) {
        emit(state.copyWith(
          isUnlocked: true,
          isLoading: false,
          failedAttempts: 0,
          lockoutRemaining: 0,
        ));

        return true;
      }

      await _handleIncorrectPin();

      return false;
    } catch (e) {
      if (isClosed) return false;

      emit(state.copyWith(
        isLoading: false,
        error: 'Unable to verify PIN.',
      ));

      return false;
    }
  }

  // ENABLE BIOMETRIC AUTHENTICATION

  Future<bool> enableBiometric(
      String currentPin,
      ) async {
    if (_isBusy ||
        !state.isPinEnabled ||
        !state.isUnlocked ||
        state.lockoutRemaining > 0) {
      return false;
    }

    emit(state.copyWith(
      isBiometricLoading: true,
    ));

    try {
      // Verify current WaterBuddy PIN first
      final verified =
      await _service.verifyPin(currentPin);

      if (isClosed) return false;

      if (!verified) {
        await _handleIncorrectPin();
        return false;
      }

      final supported =
      await _biometricService
          .isBiometricSupported();

      final enrolled =
      await _biometricService
          .hasEnrolledBiometrics();

      if (isClosed) return false;

      if (!supported || !enrolled) {
        emit(state.copyWith(
          isBiometricLoading: false,

          isBiometricSupported: supported,

          hasEnrolledBiometrics: enrolled,

          failedAttempts: 0,

          error: !supported
              ? 'Biometric authentication is not '
              'supported on this device.'
              : 'Please register a fingerprint '
              'in your device settings first.',
        ));

        return false;
      }

      // Request Android biometric verification
      final enabled =
      await _biometricService
          .enableBiometric();

      if (isClosed) return false;

      emit(state.copyWith(
        isBiometricLoading: false,

        isBiometricSupported: supported,

        hasEnrolledBiometrics: enrolled,

        isBiometricEnabled: enabled,

        failedAttempts: 0,

        lockoutRemaining: 0,

        message: enabled
            ? 'Biometric unlock enabled successfully.'
            : null,

        error: enabled
            ? null
            : 'Biometric verification was not completed.',
      ));

      return enabled;
    } catch (e) {
      if (isClosed) return false;

      emit(state.copyWith(
        isBiometricLoading: false,
        error: 'Unable to enable biometric unlock.',
      ));

      return false;
    }
  }

  // ==========================================
  // UNLOCK USING BIOMETRICS
  // ==========================================

  Future<bool> unlockWithBiometric() async {
    if (_isBusy ||
        !state.isPinEnabled ||
        !state.isBiometricEnabled ||
        state.isUnlocked ||
        state.lockoutRemaining > 0) {
      return false;
    }

    emit(state.copyWith(
      isBiometricLoading: true,
    ));

    try {
      final remaining =
      await _service.getRemainingLockout();

      if (isClosed) return false;

      if (remaining > 0) {
        emit(state.copyWith(
          isBiometricLoading: false,
          lockoutRemaining: remaining,
          error: 'Please wait before trying again.',
        ));

        _startLockoutTimer();

        return false;
      }

      final authenticated =
      await _biometricService.authenticate();

      if (isClosed) return false;

      if (!authenticated) {
        emit(state.copyWith(
          isBiometricLoading: false,
          error: 'Biometric verification was not '
              'completed. You can use your PIN.',
        ));

        return false;
      }

      await _service.resetAttempts();

      if (isClosed) return false;

      _lockoutTimer?.cancel();

      emit(state.copyWith(
        isUnlocked: true,
        isBiometricLoading: false,
        isLoading: false,
        failedAttempts: 0,
        lockoutRemaining: 0,
      ));

      return true;
    } catch (e) {
      if (isClosed) return false;

      emit(state.copyWith(
        isBiometricLoading: false,
        error: 'Biometric authentication failed. '
            'Please use your PIN.',
      ));

      return false;
    }
  }

  // ==========================================
  // DISABLE BIOMETRIC AUTHENTICATION
  // ==========================================

  Future<bool> disableBiometric(
      String currentPin,
      ) async {
    if (_isBusy ||
        !state.isPinEnabled ||
        !state.isUnlocked ||
        state.lockoutRemaining > 0) {
      return false;
    }

    emit(state.copyWith(
      isBiometricLoading: true,
    ));

    try {
      final verified =
      await _service.verifyPin(currentPin);

      if (isClosed) return false;

      if (!verified) {
        await _handleIncorrectPin();
        return false;
      }

      await _biometricService
          .disableBiometric();

      if (isClosed) return false;

      emit(state.copyWith(
        isBiometricEnabled: false,
        isBiometricLoading: false,
        failedAttempts: 0,
        lockoutRemaining: 0,
        message: 'Biometric unlock disabled.',
      ));

      return true;
    } catch (e) {
      if (isClosed) return false;

      emit(state.copyWith(
        isBiometricLoading: false,
        error: 'Unable to disable biometric unlock.',
      ));

      return false;
    }
  }

  // CHANGE SECURITY PIN

  Future<bool> changePin({
    required String currentPin,
    required String newPin,
    required String confirmPin,
  }) async {
    if (_isBusy ||
        state.lockoutRemaining > 0) {
      return false;
    }

    if (!_service.isValidPin(newPin)) {
      emit(state.copyWith(
        error: 'PIN must contain four digits.',
      ));

      return false;
    }

    if (newPin != confirmPin) {
      emit(state.copyWith(
        error: 'New PINs do not match.',
      ));

      return false;
    }

    emit(state.copyWith(isLoading: true));

    try {
      final changed =
      await _service.changePin(
        currentPin: currentPin,
        newPin: newPin,
      );

      if (isClosed) return false;

      if (!changed) {
        await _handleIncorrectPin();
        return false;
      }

      emit(state.copyWith(
        isLoading: false,
        failedAttempts: 0,
        lockoutRemaining: 0,
        message: 'PIN changed successfully.',
      ));

      return true;
    } catch (e) {
      if (isClosed) return false;

      emit(state.copyWith(
        isLoading: false,
        error: 'Unable to change PIN.',
      ));

      return false;
    }
  }

  // DISABLE PIN LOCK

  Future<bool> disablePin(String pin) async {
    if (_isBusy ||
        state.lockoutRemaining > 0) {
      return false;
    }

    emit(state.copyWith(isLoading: true));

    try {
      final verified =
      await _service.verifyPin(pin);

      if (isClosed) return false;

      if (!verified) {
        await _handleIncorrectPin();
        return false;
      }

      // Disable biometrics before removing PIN
      await _biometricService
          .disableBiometric();

      if (isClosed) return false;

      emit(state.copyWith(
        isBiometricEnabled: false,
      ));

      final removed =
      await _service.removePin(pin);

      if (isClosed) return false;

      if (!removed) {
        await _handleIncorrectPin();
        return false;
      }

      _lockoutTimer?.cancel();

      emit(state.copyWith(
        isPinEnabled: false,
        isUnlocked: true,
        isLoading: false,
        isBiometricEnabled: false,
        isBiometricLoading: false,
        failedAttempts: 0,
        lockoutRemaining: 0,
        message: 'PIN Lock disabled successfully.',
      ));

      return true;
    } catch (e) {
      if (isClosed) return false;

      emit(state.copyWith(
        isLoading: false,
        error: 'Unable to disable PIN Lock.',
      ));

      return false;
    }
  }

  // INCORRECT PIN HANDLING

  Future<void> _handleIncorrectPin() async {
    final remaining =
    await _service.getRemainingLockout();

    final attempts =
    await _service.getFailedAttempts();

    if (isClosed) return;

    emit(state.copyWith(
      isLoading: false,
      isBiometricLoading: false,
      failedAttempts: attempts,
      lockoutRemaining: remaining,

      error: remaining > 0
          ? 'Too many attempts. Try again shortly.'
          : 'Incorrect PIN. Please try again.',
    ));

    if (remaining > 0) {
      _startLockoutTimer();
    }
  }

  // LOCKOUT COUNTDOWN

  void _startLockoutTimer() {
    _lockoutTimer?.cancel();

    _lockoutTimer = Timer.periodic(
      const Duration(seconds: 1),

          (timer) async {
        try {
          final remaining =
          await _service.getRemainingLockout();

          if (isClosed || !timer.isActive) {
            timer.cancel();
            return;
          }

          if (remaining <= 0) {
            timer.cancel();

            emit(state.copyWith(
              lockoutRemaining: 0,
              failedAttempts: 0,
            ));
          } else {
            emit(state.copyWith(
              lockoutRemaining: remaining,
            ));
          }
        } catch (e) {
          timer.cancel();

          if (!isClosed) {
            emit(state.copyWith(
              error:
              'Unable to refresh security status.',
            ));
          }
        }
      },
    );
  }

  // LOG OUT / LOCK APPLICATION

  void lockApp() {
    if (state.isPinEnabled && !_isBusy) {
      emit(state.copyWith(
        isUnlocked: false,
      ));
    }
  }

  // CLEAR STATUS MESSAGES

  void clearMessages() {
    emit(state.copyWith());
  }

  @override
  Future<void> close() {
    _lockoutTimer?.cancel();

    return super.close();
  }
}
