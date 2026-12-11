import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsState());
  static const String _quickAddKey = 'quick_add_presets';
  static const String _dailyGoalKey = 'daily_goal';

  Future<void> loadSettings() async {
    if (isClosed) return;
    emit(state.copyWith(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      List<String> quickAddNames = SettingsState.defaultQuickAddNames;
      List<int> quickAddAmounts = SettingsState.defaultQuickAddAmounts;
      final savedPresets = prefs.getString(_quickAddKey);
      if (savedPresets != null) {
        try {
          final decoded = jsonDecode(savedPresets);
          if (decoded is Map<String, dynamic>) {
            final names = List<String>.from(decoded['names'] as List);
            final amounts = List<int>.from(decoded['amounts'] as List);
            if (_areValidPresets(names, amounts)) {
              quickAddNames = names;
              quickAddAmounts = amounts;
            }
          }
        } catch (_) {
          // Use default presets if saved data is invalid.
        }
      }
      final savedGoal = prefs.getInt(_dailyGoalKey) ?? 0;
      if (isClosed) return;
      emit(state.copyWith(
        userName: prefs.getString('user_name') ?? 'WaterBuddy Member',
        animationEnabled: prefs.getBool('animation_enabled') ?? true,
        isDarkMode: prefs.getBool('dark_mode') ?? false,
        dailyGoal: savedGoal >= 0 ? savedGoal : 0,
        quickAddNames: quickAddNames,
        quickAddAmounts: quickAddAmounts,
        isLoading: false,
      ));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, error: 'Unable to load settings.'));
    }
  }

  Future<bool> updateDailyGoal(int amount) async {
    if (isClosed || state.isLoading) return false;
    if (amount <= 0) {
      emit(state.copyWith(error: 'Please enter a valid reference amount.'));
      return false;
    }
    emit(state.copyWith(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setInt(_dailyGoalKey, amount);
      if (!saved) throw Exception('Unable to save reference');
      if (isClosed) return false;
      emit(state.copyWith(dailyGoal: amount, isLoading: false, message: 'Daily reference updated successfully.'));
      return true;
    } catch (e) {
      if (isClosed) return false;
      emit(state.copyWith(isLoading: false, error: 'Unable to save daily reference.'));
      return false;
    }
  }

  Future<bool> removeDailyGoal() async {
    if (isClosed || state.isLoading) return false;
    emit(state.copyWith(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      final removed = await prefs.remove(_dailyGoalKey);
      if (!removed) throw Exception('Unable to remove reference');
      if (isClosed) return false;
      emit(state.copyWith(dailyGoal: 0, isLoading: false, message: 'Daily reference removed.'));
      return true;
    } catch (e) {
      if (isClosed) return false;
      emit(state.copyWith(isLoading: false, error: 'Unable to remove daily reference.'));
      return false;
    }
  }

  Future<void> updateUserName(String name) async {
    if (isClosed || state.isLoading) return;
    final cleanedName = name.trim();
    if (cleanedName.isEmpty || cleanedName.length > 40) {
      emit(state.copyWith(error: 'Please enter a valid name.'));
      return;
    }
    emit(state.copyWith(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setString('user_name', cleanedName);
      if (!saved) throw Exception('Unable to save name');
      if (isClosed) return;
      emit(state.copyWith(userName: cleanedName, isLoading: false, message: 'Profile updated successfully.'));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, error: 'Unable to update profile.'));
    }
  }

  Future<void> toggleAnimation(bool value) async {
    if (isClosed || state.isLoading) return;
    emit(state.copyWith(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setBool('animation_enabled', value);
      if (!saved) throw Exception('Unable to save preference');
      if (isClosed) return;
      emit(state.copyWith(animationEnabled: value, isLoading: false, message: value ? 'Animation enabled.' : 'Animation disabled.'));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, error: 'Unable to update animation settings.'));
    }
  }

  Future<void> toggleDarkMode(bool value) async {
    if (isClosed || state.isLoading) return;
    emit(state.copyWith(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = await prefs.setBool('dark_mode', value);
      if (!saved) throw Exception('Unable to save theme');
      if (isClosed) return;
      emit(state.copyWith(isDarkMode: value, isLoading: false, message: value ? 'Dark Mode enabled.' : 'Light Mode enabled.'));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, error: 'Unable to update theme.'));
    }
  }

  bool _areValidPresets(List<String> names, List<int> amounts) {
    if (names.length != 3 || amounts.length != 3) return false;
    final validNames = names.every((name) => name.trim().isNotEmpty && name.trim().length <= 20);
    final validAmounts = amounts.every((amount) => amount > 0 && amount <= 5000);
    return validNames && validAmounts;
  }

  Future<bool> updateQuickAddPresets({required List<String> names, required List<int> amounts}) async {
    if (isClosed || state.isLoading) return false;
    final cleanedNames = names.map((name) => name.trim()).toList();
    final cleanedAmounts = List<int>.from(amounts);
    if (!_areValidPresets(cleanedNames, cleanedAmounts)) {
      emit(state.copyWith(error: 'Please enter valid Quick Add presets.'));
      return false;
    }
    emit(state.copyWith(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedPresets = jsonEncode({'names': cleanedNames, 'amounts': cleanedAmounts});
      final saved = await prefs.setString(_quickAddKey, encodedPresets);
      if (!saved) throw Exception('Unable to save Quick Add presets');
      if (isClosed) return false;
      emit(state.copyWith(quickAddNames: cleanedNames, quickAddAmounts: cleanedAmounts, isLoading: false, message: 'Quick Add preferences updated.'));
      return true;
    } catch (e) {
      if (isClosed) return false;
      emit(state.copyWith(isLoading: false, error: 'Unable to save Quick Add preferences.'));
      return false;
    }
  }

  Future<bool> resetQuickAddPresets() {
    return updateQuickAddPresets(names: SettingsState.defaultQuickAddNames, amounts: SettingsState.defaultQuickAddAmounts);
  }

  Future<void> resetSettings() async {
    if (isClosed || state.isLoading) return;
    emit(state.copyWith(isLoading: true));
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_name');
      await prefs.remove('animation_enabled');
      await prefs.remove('dark_mode');
      await prefs.remove(_quickAddKey);
      await prefs.remove(_dailyGoalKey);
      if (isClosed) return;
      emit(const SettingsState(message: 'Preferences restored.'));
    } catch (e) {
      if (isClosed) return;
      emit(state.copyWith(isLoading: false, error: 'Unable to reset preferences.'));
    }
  }
}
