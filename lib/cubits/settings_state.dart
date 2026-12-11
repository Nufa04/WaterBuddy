import 'package:equatable/equatable.dart';

class SettingsState extends Equatable {
  final String userName;
  final bool animationEnabled;
  final bool isDarkMode;
  final bool isLoading;
  final String? message;
  final String? error;
  final int dailyGoal;
  bool get hasDailyGoal => dailyGoal > 0;

  static const List<String> defaultQuickAddNames = ['Small glass', 'Glass', 'Bottle'];
  static const List<int> defaultQuickAddAmounts = [150, 250, 500];
  final List<String> quickAddNames;
  final List<int> quickAddAmounts;

  const SettingsState({
    this.userName = 'WaterBuddy Member',
    this.animationEnabled = true,
    this.isDarkMode = false,
    this.isLoading = false,
    this.message,
    this.error,
    this.dailyGoal = 0,
    this.quickAddNames = defaultQuickAddNames,
    this.quickAddAmounts = defaultQuickAddAmounts,
  });

  SettingsState copyWith({
    String? userName,
    bool? animationEnabled,
    bool? isDarkMode,
    bool? isLoading,
    String? message,
    String? error,
    int? dailyGoal,
    List<String>? quickAddNames,
    List<int>? quickAddAmounts,
  }) {
    return SettingsState(
      userName: userName ?? this.userName,
      animationEnabled: animationEnabled ?? this.animationEnabled,
      isDarkMode: isDarkMode ?? this.isDarkMode,
      isLoading: isLoading ?? this.isLoading,
      message: message,
      error: error,
      dailyGoal: dailyGoal ?? this.dailyGoal,
      quickAddNames: quickAddNames == null ? this.quickAddNames : List<String>.unmodifiable(quickAddNames),
      quickAddAmounts: quickAddAmounts == null ? this.quickAddAmounts : List<int>.unmodifiable(quickAddAmounts),
    );
  }

  @override
  List<Object?> get props => [userName, animationEnabled, isDarkMode, isLoading, message, error, dailyGoal, quickAddNames, quickAddAmounts];
}
