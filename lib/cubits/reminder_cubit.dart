
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/notification_service.dart';
import 'reminder_state.dart';

class ReminderCubit extends Cubit<ReminderState> {
  final NotificationService _notificationService =
      NotificationService.instance;

  ReminderCubit() : super(const ReminderState());

  // Load saved reminder settings
  Future<void> loadSettings() async {
    emit(state.copyWith(isLoading: true));

    try {
      final prefs =
      await SharedPreferences.getInstance();

      if (isClosed) return;

      emit(state.copyWith(
        isEnabled:
        prefs.getBool('reminder_enabled') ?? false,
        hour:
        prefs.getInt('reminder_hour') ?? 9,
        minute:
        prefs.getInt('reminder_minute') ?? 0,
        isLoading: false,
      ));
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        error: 'Unable to load reminder settings.',
      ));
    }
  }

  // Change selected reminder status
  void toggleReminder(bool value) {
    if (state.isLoading) return;

    emit(state.copyWith(
      isEnabled: value,
    ));
  }

  // Change reminder time
  void changeTime(int hour, int minute) {
    if (state.isLoading) return;

    emit(state.copyWith(
      hour: hour,
      minute: minute,
    ));
  }

  // Save and schedule reminder
  Future<void> saveReminder() async {
    if (state.isLoading) return;

    emit(state.copyWith(isLoading: true));

    try {
      if (state.isEnabled) {
        final granted =
        await _notificationService.requestPermission();

        if (!granted) {
          if (isClosed) return;

          emit(state.copyWith(
            isLoading: false,
            error:
            'Please enable notification permission.',
          ));

          return;
        }

        await _notificationService.scheduleDailyReminder(
          hour: state.hour,
          minute: state.minute,
        );
      } else {
        await _notificationService.cancelReminder();
      }

      final prefs =
      await SharedPreferences.getInstance();

      await prefs.setBool(
        'reminder_enabled',
        state.isEnabled,
      );

      await prefs.setInt(
        'reminder_hour',
        state.hour,
      );

      await prefs.setInt(
        'reminder_minute',
        state.minute,
      );

      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        message: state.isEnabled
            ? 'Daily reminder saved successfully.'
            : 'Daily reminder disabled.',
      ));
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        error: 'Unable to save reminder: $e',
      ));
    }
  }

  // Test notification
  Future<void> testNotification() async {
    if (state.isLoading) return;

    emit(state.copyWith(isLoading: true));

    try {
      final granted =
      await _notificationService.requestPermission();

      if (!granted) {
        if (isClosed) return;

        emit(state.copyWith(
          isLoading: false,
          error:
          'Please enable notification permission.',
        ));

        return;
      }

      await _notificationService.showTestNotification();

      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        message: 'Test notification sent.',
      ));
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(
        isLoading: false,
        error: 'Notification failed: $e',
      ));
    }
  }
}
