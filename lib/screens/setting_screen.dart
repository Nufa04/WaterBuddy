import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/settings_state.dart';
import '../cubits/navigation_cubit.dart';
import '../cubits/security_cubit.dart';
import '../cubits/security_state.dart';
import '../utils/app_theme.dart';
import 'onboarding_screen.dart';
import 'faq_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // ==========================================
  // SHOW STATUS MESSAGE
  // ==========================================

  void showMessage(
      BuildContext context,
      String message, {
        bool isError = false,
      }) {
    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError
            ? Colors.red.shade700
            : AppTheme.navy,
      ),
    );
  }

  // ==========================================
  // EDIT PROFILE NAME
  // ==========================================

  Future<void> editName(
      BuildContext context,
      String currentName,
      ) async {
    String input = currentName;
    final formKey = GlobalKey<FormState>();

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Profile'),

          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: currentName,
              maxLength: 40,

              textCapitalization:
              TextCapitalization.words,

              decoration: const InputDecoration(
                labelText: 'Display Name',
                prefixIcon: Icon(
                  Icons.person_outline_rounded,
                ),
              ),

              onChanged: (value) {
                input = value;
              },

              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Please enter your name.';
                }

                if (value.trim().length > 40) {
                  return 'Name is too long.';
                }

                return null;
              },
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    dialogContext,
                    input.trim(),
                  );
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (name != null && context.mounted) {
      await context
          .read<SettingsCubit>()
          .updateUserName(name);
    }
  }

  // ==========================================
  // OPTIONAL DAILY REFERENCE
  // ==========================================
  Future<void> editDailyGoal(BuildContext context, int currentGoal) async {
    final formKey = GlobalKey<FormState>();
    String input = currentGoal > 0 ? currentGoal.toString() : '';
    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Daily Reference (Optional)'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Optional reference for your records. This is not a medical recommendation or an amount you need to reach.'),
                const SizedBox(height: 18),
                TextFormField(
                  initialValue: input,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Reference amount', suffixText: 'ml',
                    prefixIcon: Icon(Icons.water_drop_outlined),
                  ),
                  onChanged: (value) => input = value,
                  validator: (value) {
                    final amount = int.tryParse(value ?? '');
                    return amount == null || amount <= 0 ? 'Enter a valid amount.' : null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          if (currentGoal > 0)
            TextButton(onPressed: () => Navigator.pop(dialogContext, 0), child: const Text('Remove')),
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(dialogContext, int.parse(input));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    final cubit = context.read<SettingsCubit>();
    if (result == 0) {
      await cubit.removeDailyGoal();
    } else {
      await cubit.updateDailyGoal(result);
    }
  }

  // ==========================================
  // REUSABLE PIN INPUT FIELD
  // ==========================================

  Widget buildPinField({
    required String label,
    required ValueChanged<String> onChanged,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 4,
      autocorrect: false,
      enableSuggestions: false,

      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
      ],

      decoration: InputDecoration(
        labelText: label,
        counterText: '',
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
        ),
      ),

      onChanged: onChanged,

      validator: validator ??
              (value) {
            if (value == null ||
                !RegExp(r'^[0-9]{4}$')
                    .hasMatch(value)) {
              return 'Enter a four-digit PIN.';
            }

            return null;
          },
    );
  }

  // ==========================================
  // CREATE SECURITY PIN
  // ==========================================

  Future<void> createPin(
      BuildContext context,
      ) async {
    final cubit = context.read<SecurityCubit>();
    final formKey = GlobalKey<FormState>();

    String pin = '';
    String confirmPin = '';

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Security PIN'),

          content: SingleChildScrollView(
            child: Form(
              key: formKey,

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Icon(
                    Icons.shield_outlined,
                    size: 48,
                    color: AppTheme.accentColor(
                      dialogContext,
                    ),
                  ),

                  const SizedBox(height: 15),

                  const Text(
                    'Create a four-digit PIN to '
                        'protect access to WaterBuddy.',
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Remember your PIN. There is no '
                        'online PIN recovery available.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),

                  const SizedBox(height: 20),

                  buildPinField(
                    label: 'New PIN',
                    onChanged: (value) {
                      pin = value;
                    },
                  ),

                  const SizedBox(height: 15),

                  buildPinField(
                    label: 'Confirm PIN',

                    onChanged: (value) {
                      confirmPin = value;
                    },

                    validator: (value) {
                      if (value == null ||
                          value.length != 4) {
                        return 'Enter four digits.';
                      }

                      if (value != pin) {
                        return 'PINs do not match.';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Create PIN'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final success = await cubit.createPin(
        pin,
        confirmPin,
      );

      if (context.mounted) {
        showMessage(
          context,
          success
              ? 'PIN Lock enabled successfully.'
              : cubit.state.error ??
              'Unable to create PIN.',
          isError: !success,
        );
      }
    }
  }

  // ==========================================
  // CHANGE SECURITY PIN
  // ==========================================

  Future<void> changePin(
      BuildContext context,
      ) async {
    final cubit = context.read<SecurityCubit>();
    final formKey = GlobalKey<FormState>();

    String currentPin = '';
    String newPin = '';
    String confirmPin = '';

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Change Security PIN'),

          content: SingleChildScrollView(
            child: Form(
              key: formKey,

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  const Text(
                    'Enter your current PIN before '
                        'creating a new security PIN.',
                  ),

                  const SizedBox(height: 20),

                  buildPinField(
                    label: 'Current PIN',
                    onChanged: (value) {
                      currentPin = value;
                    },
                  ),

                  const SizedBox(height: 15),

                  buildPinField(
                    label: 'New PIN',
                    onChanged: (value) {
                      newPin = value;
                    },
                  ),

                  const SizedBox(height: 15),

                  buildPinField(
                    label: 'Confirm New PIN',

                    onChanged: (value) {
                      confirmPin = value;
                    },

                    validator: (value) {
                      if (value == null ||
                          value.length != 4) {
                        return 'Enter four digits.';
                      }

                      if (value != newPin) {
                        return 'PINs do not match.';
                      }

                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Change PIN'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final success = await cubit.changePin(
        currentPin: currentPin,
        newPin: newPin,
        confirmPin: confirmPin,
      );

      if (context.mounted) {
        showMessage(
          context,
          success
              ? 'PIN changed successfully.'
              : cubit.state.error ??
              'Unable to change PIN.',
          isError: !success,
        );
      }
    }
  }

  // ==========================================
  // REUSABLE CURRENT PIN CONFIRMATION
  // ==========================================

  Future<String?> requestCurrentPin(
      BuildContext context, {
        required String title,
        required String description,
        required String buttonText,
        required IconData icon,
      }) async {
    final formKey = GlobalKey<FormState>();
    String pin = '';

    return showDialog<String>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 48,
                color: AppTheme.accentColor(
                  dialogContext,
                ),
              ),

              const SizedBox(height: 15),

              Text(
                title,
                textAlign: TextAlign.center,
              ),
            ],
          ),

          content: SingleChildScrollView(
            child: Form(
              key: formKey,

              child: Column(
                mainAxisSize: MainAxisSize.min,

                children: [
                  Text(
                    description,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 20),

                  buildPinField(
                    label: 'Current PIN',
                    onChanged: (value) {
                      pin = value;
                    },
                  ),
                ],
              ),
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(
                    dialogContext,
                    pin,
                  );
                }
              },
              child: Text(buttonText),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // DISABLE PIN LOCK
  // ==========================================

  Future<void> disablePin(
      BuildContext context,
      ) async {
    final cubit = context.read<SecurityCubit>();

    final pin = await requestCurrentPin(
      context,

      title: 'Disable PIN Lock?',

      description:
      'PIN protection and biometric unlock '
          'will both be disabled.',

      buttonText: 'Disable PIN',

      icon: Icons.lock_open_rounded,
    );

    if (pin == null || !context.mounted) return;

    final success = await cubit.disablePin(pin);

    if (context.mounted) {
      showMessage(
        context,
        success
            ? 'PIN Lock disabled successfully.'
            : cubit.state.error ??
            'Unable to disable PIN.',
        isError: !success,
      );
    }
  }

  // ==========================================
  // ENABLE BIOMETRIC AUTHENTICATION
  // ==========================================

  Future<void> enableBiometric(
      BuildContext context,
      ) async {
    final cubit = context.read<SecurityCubit>();

    if (!cubit.state.isPinEnabled) {
      showMessage(
        context,
        'Please enable PIN Lock first.',
        isError: true,
      );

      return;
    }

    await cubit.refreshBiometricStatus();

    if (!context.mounted) return;

    if (!cubit.state.isBiometricSupported ||
        !cubit.state.hasEnrolledBiometrics) {
      await showDialog<void>(
        context: context,

        builder: (dialogContext) {
          return AlertDialog(
            title: const Text(
              'Biometrics Unavailable',
            ),

            content: const Text(
              'Your device must support biometric '
                  'authentication and have a registered '
                  'fingerprint or supported biometric.\n\n'
                  'Please check your Android security '
                  'settings, then try again.',
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('OK'),
              ),
            ],
          );
        },
      );

      return;
    }

    final pin = await requestCurrentPin(
      context,

      title: 'Enable Biometric Unlock',

      description:
      'Confirm your current PIN to enable '
          'biometric authentication.\n\n'
          'You will then be asked to verify '
          'your identity using your device biometrics.',

      buttonText: 'Continue',

      icon: Icons.fingerprint_rounded,
    );

    if (pin == null || !context.mounted) return;

    final success = await cubit.enableBiometric(pin);

    if (context.mounted) {
      showMessage(
        context,
        success
            ? 'Biometric unlock enabled successfully.'
            : cubit.state.error ??
            'Biometric verification failed.',
        isError: !success,
      );
    }
  }

  // ==========================================
  // DISABLE BIOMETRIC AUTHENTICATION
  // ==========================================

  Future<void> disableBiometric(
      BuildContext context,
      ) async {
    final cubit = context.read<SecurityCubit>();

    final pin = await requestCurrentPin(
      context,

      title: 'Disable Biometric Unlock?',

      description:
      'You will need to use your security PIN '
          'to unlock WaterBuddy.',

      buttonText: 'Disable',

      icon: Icons.fingerprint_rounded,
    );

    if (pin == null || !context.mounted) return;

    final success =
    await cubit.disableBiometric(pin);

    if (context.mounted) {
      showMessage(
        context,
        success
            ? 'Biometric unlock disabled.'
            : cubit.state.error ??
            'Unable to disable biometric unlock.',
        isError: !success,
      );
    }
  }

  // ==========================================
  // LOG OUT APPLICATION
  // ==========================================

  Future<void> lockApplication(
      BuildContext context,
      ) async {
    final securityCubit =
    context.read<SecurityCubit>();

    if (!securityCubit.state.isPinEnabled ||
        securityCubit.state.isLoading ||
        securityCubit.state.isBiometricLoading) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        final dark = AppTheme.isDark(dialogContext);

        final iconColor = dark
            ? const Color(0xFFFF8A80)
            : const Color(0xFFDC2626);

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(28),
          ),

          title: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Icon(
                Icons.logout_rounded,
                size: 48,
                color: iconColor,
              ),

              const SizedBox(height: 18),

              const Text('Log Out?'),
            ],
          ),

          content: Text(
            securityCubit.state.isBiometricEnabled
                ? 'Are you sure you want to log out '
                'of WaterBuddy? You can unlock '
                'the application using your PIN '
                'or device biometrics.'
                : 'Are you sure you want to log out '
                'of WaterBuddy? You will need '
                'your security PIN to access '
                'the application again.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 14,
              height: 1.6,
            ),
          ),

          actionsAlignment:
          MainAxisAlignment.center,

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor:
                const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),

              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      ScaffoldMessenger.of(context)
          .hideCurrentSnackBar();

      context.read<NavigationCubit>().changeTab(0);

      securityCubit.lockApp();
    }
  }

  // ==========================================
  // RESET PERSONAL PREFERENCES
  // ==========================================

  Future<void> confirmReset(
      BuildContext context,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Reset Preferences?'),

          content: const Text(
            'Your personal settings will be '
                'restored to default. Your water records, '
                'reminders, security PIN and biometric '
                'preferences will not be deleted.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              child: Text(
                'Reset',
                style: TextStyle(
                  color: Theme.of(dialogContext)
                      .colorScheme.error,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await context
          .read<SettingsCubit>()
          .resetSettings();
    }
  }

  // ==========================================
  // MAIN SETTINGS SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      AppTheme.pageBackground(context),

      body: SafeArea(
        child: BlocConsumer<
            SettingsCubit, SettingsState>(

          listener: (context, state) {
            final message =
                state.error ?? state.message;

            if (message != null) {
              showMessage(
                context,
                message,
                isError: state.error != null,
              );
            }
          },

          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.all(20),

              children: [
                Text(
                  'Settings',

                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.8,

                    color: AppTheme.primaryText(
                      context,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Personalise your WaterBuddy experience.',

                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.secondaryText(
                      context,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                buildProfileCard(context, state),

                const SizedBox(height: 30),

                // ==================================
                // APPEARANCE
                // ==================================

                buildSectionTitle(
                  context,
                  'Appearance',
                ),

                const SizedBox(height: 15),

                buildSwitchCard(
                  context: context,

                  icon: state.isDarkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,

                  title: 'Dark Mode',

                  subtitle: state.isDarkMode
                      ? 'Midnight Ocean theme'
                      : 'Classic Ocean theme',

                  value: state.isDarkMode,

                  onChanged: state.isLoading
                      ? null
                      : (value) {
                    context
                        .read<SettingsCubit>()
                        .toggleDarkMode(value);
                  },
                ),

                const SizedBox(height: 30),

                // ==================================
                // SECURITY
                // ==================================

                buildSectionTitle(
                  context,
                  'Security',
                ),

                const SizedBox(height: 15),

                buildSecuritySection(context),

                const SizedBox(height: 30),

                // ==================================
                // PERSONAL PREFERENCES
                // ==================================

                buildSectionTitle(
                  context,
                  'Personal Preferences',
                ),

                const SizedBox(height: 15),

                buildSettingsCard(
                  context: context,
                  icon: Icons.water_drop_outlined,
                  title: 'Daily Reference (Optional)',
                  subtitle: state.hasDailyGoal ? '${state.dailyGoal} ml' : 'No reference set',
                  onTap: state.isLoading ? null : () => editDailyGoal(context, state.dailyGoal),
                ),
                const SizedBox(height: 12),

                buildSwitchCard(
                  context: context,

                  icon: Icons.waves_rounded,

                  title: 'Water Animation',

                  subtitle: 'Animated water bottle',

                  value: state.animationEnabled,

                  onChanged: state.isLoading
                      ? null
                      : (value) {
                    context
                        .read<SettingsCubit>()
                        .toggleAnimation(value);
                  },
                ),

                const SizedBox(height: 12),

                buildSettingsCard(
                  context: context,

                  icon: Icons.notifications_outlined,

                  title: 'Reminders',

                  subtitle: 'Manage daily notifications',

                  onTap: () {
                    context
                        .read<NavigationCubit>()
                        .changeTab(2);
                  },
                ),

                const SizedBox(height: 30),

                // ==================================
                // APPLICATION
                // ==================================

                buildSectionTitle(
                  context,
                  'Application',
                ),

                const SizedBox(height: 15),

                buildSettingsCard(
                  context: context,
                  icon: Icons.menu_book_rounded,
                  title: 'View App Introduction',
                  subtitle: "Explore WaterBuddy's features again.",
                  onTap: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (routeContext) {
                          return OnboardingScreen(
                            onCompleted: () async {
                              if (!routeContext.mounted) return;
                              Navigator.of(routeContext).pop();
                            },
                          );
                        },
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                buildSettingsCard(
                  context: context,
                  icon: Icons.help_outline_rounded,
                  title: 'FAQ & User Guide',
                  subtitle: 'Find answers and learn how to use WaterBuddy.',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const FaqScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                buildSettingsCard(
                  context: context,

                  icon: Icons.info_outline_rounded,

                  title: 'About WaterBuddy',

                  subtitle: 'Application information',

                  onTap: () {
                    showAboutDialog(
                      context: context,

                      applicationName: 'WaterBuddy',

                      applicationVersion: '1.0.0',

                      applicationIcon: Icon(
                        Icons.water_drop_rounded,
                        color: AppTheme.accentColor(
                          context,
                        ),
                        size: 45,
                      ),

                      children: const [
                        Text(
                          'WaterBuddy is your everyday companion '
                              'for recording water intake and building '
                              'mindful hydration habits.',
                        ),

                        SizedBox(height: 15),

                        Text(
                          'With a simple and personalised experience, '
                              'you can easily record your water intake, '
                              'explore your history, customise your drink '
                              'shortcuts and set daily reminders.',
                        ),

                        SizedBox(height: 15),

                        Text(
                          'Designed with simplicity, convenience '
                              'and privacy in mind, WaterBuddy makes '
                              'hydration tracking part of your '
                              'everyday routine.',
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 12),

                buildSettingsCard(
                  context: context,

                  icon: Icons.restart_alt_rounded,

                  title: 'Reset Preferences',

                  subtitle: 'Restore default settings',

                  onTap: state.isLoading
                      ? null
                      : () => confirmReset(context),
                ),

                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: LinearProgressIndicator(),
                  ),

                buildLogoutButton(context),

                const SizedBox(height: 35),

                Center(
                  child: Text(
                    'WaterBuddy • Version 1.0.0',

                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.secondaryText(
                        context,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // SECURITY SECTION
  // ==========================================

  Widget buildSecuritySection(
      BuildContext context,
      ) {
    return BlocBuilder<
        SecurityCubit, SecurityState>(

      builder: (context, state) {
        final busy =
            state.isLoading ||
                state.isBiometricLoading;

        final disabled =
            busy || state.lockoutRemaining > 0;

        return Column(
          children: [
            buildSwitchCard(
              context: context,

              icon: state.isPinEnabled
                  ? Icons.shield_rounded
                  : Icons.shield_outlined,

              title: 'PIN Lock',

              subtitle: state.isPinEnabled
                  ? 'PIN protection enabled'
                  : 'Protect access with a security PIN',

              value: state.isPinEnabled,

              onChanged: disabled
                  ? null
                  : (value) {
                if (value) {
                  createPin(context);
                } else {
                  disablePin(context);
                }
              },
            ),

            // Biometric options appear only
            // when PIN Lock is enabled.

            if (state.isPinEnabled) ...[
              const SizedBox(height: 12),

              buildSwitchCard(
                context: context,

                icon: Icons.fingerprint_rounded,

                title: 'Biometric Unlock',

                subtitle: state.isBiometricLoading
                    ? 'Verifying biometrics...'
                    : state.isBiometricEnabled
                    ? 'Biometric protection enabled'
                    : 'Unlock using device biometrics',

                value: state.isBiometricEnabled,

                onChanged: disabled
                    ? null
                    : (value) {
                  if (value) {
                    enableBiometric(context);
                  } else {
                    disableBiometric(context);
                  }
                },
              ),

              const SizedBox(height: 12),

              buildSettingsCard(
                context: context,

                icon: Icons.key_rounded,

                title: 'Change PIN',

                subtitle: 'Update your security PIN',

                onTap: disabled
                    ? null
                    : () => changePin(context),
              ),
            ],

            if (state.lockoutRemaining > 0)
              Padding(
                padding: const EdgeInsets.only(
                  top: 12,
                ),

                child: Text(
                  'Too many incorrect attempts. '
                      'Try again in '
                      '${state.lockoutRemaining} seconds.',

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 12,

                    color: Theme.of(context)
                        .colorScheme.error,
                  ),
                ),
              ),

            if (busy)
              const Padding(
                padding: EdgeInsets.only(top: 15),
                child: LinearProgressIndicator(),
              ),
          ],
        );
      },
    );
  }

  // ==========================================
  // LOG OUT BUTTON
  // ==========================================

  Widget buildLogoutButton(
      BuildContext context,
      ) {
    return BlocBuilder<
        SecurityCubit, SecurityState>(

      builder: (context, state) {
        if (!state.isPinEnabled) {
          return const SizedBox.shrink();
        }

        final dark = AppTheme.isDark(context);

        final logoutColor = dark
            ? const Color(0xFFFF8A80)
            : const Color(0xFFDC2626);

        final busy =
            state.isLoading ||
                state.isBiometricLoading;

        return Padding(
          padding: const EdgeInsets.only(top: 30),

          child: SizedBox(
            width: double.infinity,
            height: 56,

            child: OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () => lockApplication(context),

              icon: const Icon(
                Icons.logout_rounded,
                size: 23,
              ),

              label: const Text(
                'Log Out',

                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              style: OutlinedButton.styleFrom(
                foregroundColor: logoutColor,

                backgroundColor: dark
                    ? const Color(0xFF321F2B)
                    : const Color(0xFFFFF1F1),

                side: BorderSide(
                  color: logoutColor.withValues(
                    alpha: 0.4,
                  ),
                ),

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ==========================================
  // PROFILE CARD
  // ==========================================

  Widget buildProfileCard(
      BuildContext context,
      SettingsState state,
      ) {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: [
            AppTheme.navy,
            AppTheme.primary,
          ],
        ),

        borderRadius: BorderRadius.circular(28),

        boxShadow: const [
          BoxShadow(
            color: Color(0x350077B6),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),

      child: Row(
        children: [
          Container(
            width: 65,
            height: 65,

            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0x6090E0EF),
                  Color(0x2000B4D8),
                ],
              ),

              borderRadius:
              BorderRadius.circular(22),

              border: Border.all(
                color: const Color(0x4590E0EF),
              ),
            ),

            child: const Icon(
              Icons.person_rounded,
              color: Colors.white,
              size: 38,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                const Text(
                  'MY PROFILE',

                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 1.5,
                    color: AppTheme.iceBlue,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  state.userName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Personal profile',

                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.iceBlue,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Edit profile',

            onPressed: state.isLoading
                ? null
                : () => editName(
              context,
              state.userName,
            ),

            icon: const Icon(
              Icons.edit_outlined,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SECTION TITLE
  // ==========================================

  Widget buildSectionTitle(
      BuildContext context,
      String title,
      ) {
    return Text(
      title,

      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: AppTheme.primaryText(context),
      ),
    );
  }

  // ==========================================
  // REUSABLE SETTINGS CARD
  // ==========================================

  Widget buildSettingsCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: AppTheme.cardBackground(context),

      borderRadius: BorderRadius.circular(22),

      child: InkWell(
        onTap: onTap,

        borderRadius: BorderRadius.circular(22),

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Row(
            children: [
              buildIcon(context, icon),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Text(
                      title,

                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,

                        color: AppTheme.primaryText(
                          context,
                        ),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,

                      style: TextStyle(
                        fontSize: 12,

                        color: AppTheme.secondaryText(
                          context,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,

                color: AppTheme.secondaryText(
                  context,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // REUSABLE SWITCH CARD
  // ==========================================

  Widget buildSwitchCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool>? onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),

        borderRadius: BorderRadius.circular(22),
      ),

      child: Row(
        children: [
          buildIcon(context, icon),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  title,

                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,

                    color: AppTheme.primaryText(
                      context,
                    ),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  subtitle,

                  style: TextStyle(
                    fontSize: 12,

                    color: AppTheme.secondaryText(
                      context,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Switch(
            value: value,

            activeThumbColor:
            AppTheme.accentColor(context),

            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ADAPTIVE ICON
  // ==========================================

  Widget buildIcon(
      BuildContext context,
      IconData icon,
      ) {
    return Container(
      width: 48,
      height: 48,

      decoration: BoxDecoration(
        color: AppTheme.iconBackground(context),

        borderRadius: BorderRadius.circular(15),
      ),

      child: Icon(
        icon,
        color: AppTheme.accentColor(context),
        size: 25,
      ),
    );
  }
}
