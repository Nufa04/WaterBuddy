
import 'package:equatable/equatable.dart';

class ReminderState extends Equatable {
  final bool isEnabled;
  final int hour;
  final int minute;
  final bool isLoading;
  final String? message;
  final String? error;

  const ReminderState({
    this.isEnabled = false,
    this.hour = 9,
    this.minute = 0,
    this.isLoading = false,
    this.message,
    this.error,
  });

  ReminderState copyWith({
    bool? isEnabled,
    int? hour,
    int? minute,
    bool? isLoading,
    String? message,
    String? error,
  }) {
    return ReminderState(
      isEnabled: isEnabled ?? this.isEnabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      isLoading: isLoading ?? this.isLoading,
      message: message,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
    isEnabled,
    hour,
    minute,
    isLoading,
    message,
    error,
  ];
}
