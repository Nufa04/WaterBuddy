
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingService {
  static const String _onboardingKey =
      'waterbuddy_onboarding_completed';

  // Check whether onboarding has been completed.
  static Future<bool> isCompleted() async {
    final prefs =
    await SharedPreferences.getInstance();

    return prefs.getBool(_onboardingKey) ?? false;
  }

  // Save onboarding completion status.
  static Future<void> completeOnboarding() async {
    final prefs =
    await SharedPreferences.getInstance();

    final success =
    await prefs.setBool(_onboardingKey, true);

    if (!success) {
      throw StateError('Unable to save onboarding status.');
    }
  }

  // Reset onboarding status for testing.
  static Future<void> resetOnboarding() async {
    final prefs =
    await SharedPreferences.getInstance();

    await prefs.remove(_onboardingKey);
  }
}
