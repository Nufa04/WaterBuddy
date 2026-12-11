
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/navigation_cubit.dart';
import '../utils/app_theme.dart';

import 'home_screen.dart';
import 'history_screen.dart';
import 'reminder_screen.dart';
import 'setting_screen.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  static const List<Widget> screens = [
    HomeScreen(),
    HistoryScreen(),
    ReminderScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NavigationCubit(),

      child: BlocBuilder<NavigationCubit, int>(
        builder: (context, selectedIndex) {
          final dark = AppTheme.isDark(context);

          final activeColor =
          AppTheme.accentColor(context);

          final inactiveColor =
          AppTheme.secondaryText(context);

          return Scaffold(
            backgroundColor:
            AppTheme.pageBackground(context),

            body: IndexedStack(
              index: selectedIndex,

              children: List.generate(
                screens.length,
                    (index) => TickerMode(
                  enabled: index == selectedIndex,
                  child: screens[index],
                ),
              ),
            ),

            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color:
                AppTheme.cardBackground(context),

                boxShadow: [
                  BoxShadow(
                    color: dark
                        ? const Color(0x40000000)
                        : const Color(0x15123B63),
                    blurRadius: 22,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),

              child: NavigationBar(
                height: 72,
                elevation: 0,

                backgroundColor:
                AppTheme.cardBackground(context),

                indicatorColor: dark
                    ? const Color(0xFF254F69)
                    : const Color(0xFFDDF2FC),

                selectedIndex: selectedIndex,

                onDestinationSelected: (index) {
                  context
                      .read<NavigationCubit>()
                      .changeTab(index);
                },

                destinations: [
                  NavigationDestination(
                    icon: Icon(
                      Icons.home_outlined,
                      color: inactiveColor,
                    ),
                    selectedIcon: Icon(
                      Icons.home_rounded,
                      color: activeColor,
                    ),
                    label: 'Home',
                  ),

                  NavigationDestination(
                    icon: Icon(
                      Icons.bar_chart_outlined,
                      color: inactiveColor,
                    ),
                    selectedIcon: Icon(
                      Icons.bar_chart_rounded,
                      color: activeColor,
                    ),
                    label: 'History',
                  ),

                  NavigationDestination(
                    icon: Icon(
                      Icons.notifications_none_rounded,
                      color: inactiveColor,
                    ),
                    selectedIcon: Icon(
                      Icons.notifications_rounded,
                      color: activeColor,
                    ),
                    label: 'Reminder',
                  ),

                  NavigationDestination(
                    icon: Icon(
                      Icons.settings_outlined,
                      color: inactiveColor,
                    ),
                    selectedIcon: Icon(
                      Icons.settings_rounded,
                      color: activeColor,
                    ),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}