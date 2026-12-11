
import 'package:equatable/equatable.dart';

class SecurityState extends Equatable {
  final bool isPinEnabled;
  final bool isUnlocked;
  final bool isLoading;
  final bool isInitialized;

  // Biometric settings
  final bool isBiometricSupported;
  final bool hasEnrolledBiometrics;
  final bool isBiometricEnabled;
  final bool isBiometricLoading;

  final int failedAttempts;
  final int lockoutRemaining;

  final String? message;
  final String? error;

  const SecurityState({
    this.isPinEnabled = false,
    this.isUnlocked = false,
    this.isLoading = false,
    this.isInitialized = false,

    this.isBiometricSupported = false,
    this.hasEnrolledBiometrics = false,
    this.isBiometricEnabled = false,
    this.isBiometricLoading = false,

    this.failedAttempts = 0,
    this.lockoutRemaining = 0,

    this.message,
    this.error,
  });

  SecurityState copyWith({
    bool? isPinEnabled,
    bool? isUnlocked,
    bool? isLoading,
    bool? isInitialized,

    bool? isBiometricSupported,
    bool? hasEnrolledBiometrics,
    bool? isBiometricEnabled,
    bool? isBiometricLoading,

    int? failedAttempts,
    int? lockoutRemaining,

    String? message,
    String? error,
  }) {
    return SecurityState(
      isPinEnabled:
      isPinEnabled ?? this.isPinEnabled,

      isUnlocked:
      isUnlocked ?? this.isUnlocked,

      isLoading:
      isLoading ?? this.isLoading,

      isInitialized:
      isInitialized ?? this.isInitialized,

      isBiometricSupported:
      isBiometricSupported ??
          this.isBiometricSupported,

      hasEnrolledBiometrics:
      hasEnrolledBiometrics ??
          this.hasEnrolledBiometrics,

      isBiometricEnabled:
      isBiometricEnabled ??
          this.isBiometricEnabled,

      isBiometricLoading:
      isBiometricLoading ??
          this.isBiometricLoading,

      failedAttempts:
      failedAttempts ?? this.failedAttempts,

      lockoutRemaining:
      lockoutRemaining ??
          this.lockoutRemaining,

      message: message,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    isPinEnabled,
    isUnlocked,
    isLoading,
    isInitialized,

    isBiometricSupported,
    hasEnrolledBiometrics,
    isBiometricEnabled,
    isBiometricLoading,

    failedAttempts,
    lockoutRemaining,

    message,
    error,
  ];
}
