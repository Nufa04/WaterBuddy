
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubits/water_cubit.dart';
import 'cubits/reminder_cubit.dart';
import 'cubits/settings_cubit.dart';
import 'cubits/settings_state.dart';
import 'cubits/security_cubit.dart';
import 'cubits/security_state.dart';
import 'screens/splash_screen.dart';
import 'screens/pin_screen.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const WaterBuddyApp());
}

class WaterBuddyApp extends StatelessWidget {
  const WaterBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [

        BlocProvider<WaterCubit>(
          create: (context) =>
          WaterCubit()..loadRecords(),
        ),

        BlocProvider<ReminderCubit>(
          create: (context) =>
          ReminderCubit()..loadSettings(),
        ),

        BlocProvider<SettingsCubit>(
          create: (context) =>
          SettingsCubit()..loadSettings(),
        ),

        BlocProvider<SecurityCubit>(
          create: (context) =>
          SecurityCubit()..loadSettings(),
        ),
      ],

      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settingsState) {
          return MaterialApp(
            title: 'WaterBuddy',

            debugShowCheckedModeBanner: false,

            theme: AppTheme.lightTheme,

            darkTheme: AppTheme.darkTheme,

            themeMode: settingsState.isDarkMode
                ? ThemeMode.dark
                : ThemeMode.light,

            themeAnimationDuration:
            const Duration(milliseconds: 350),

            builder: (context, child) {
              return BlocBuilder<
                  SecurityCubit, SecurityState>(
                builder: (context, securityState) {
                  // Wait until security settings are loaded
                  if (!securityState.isInitialized) {
                    return Scaffold(
                      backgroundColor:
                      AppTheme.pageBackground(context),

                      body: Center(
                        child: securityState.error != null
                            ? Column(
                          mainAxisSize:
                          MainAxisSize.min,

                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 45,
                            ),

                            const SizedBox(height: 16),

                            const Text(
                              'Unable to load security settings.',
                              textAlign: TextAlign.center,
                            ),

                            const SizedBox(height: 16),

                            ElevatedButton(
                              onPressed:
                              securityState.isLoading
                                  ? null
                                  : () {
                                context
                                    .read<
                                    SecurityCubit>()
                                    .loadSettings();
                              },

                              child: const Text(
                                'Try Again',
                              ),
                            ),
                          ],
                        )
                            : const CircularProgressIndicator(),
                      ),
                    );
                  }

                  final isLocked =
                      securityState.isPinEnabled &&
                          !securityState.isUnlocked;

                  return Stack(
                    alignment: Alignment.center,
                    fit: StackFit.expand,

                    children: [
                      if (child != null)
                        ExcludeSemantics(
                          excluding: isLocked,

                          child: IgnorePointer(
                            ignoring: isLocked,

                            child: Offstage(
                              offstage: isLocked,

                              child: TickerMode(
                                enabled: !isLocked,
                                child: child,
                              ),
                            ),
                          ),
                        ),

                      if (isLocked)
                        const PinScreen(),
                    ],
                  );
                },
              );
            },

            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
