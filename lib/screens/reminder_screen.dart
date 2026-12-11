
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/reminder_cubit.dart';
import '../cubits/reminder_state.dart';
import '../utils/app_theme.dart';

class ReminderScreen extends StatelessWidget {
  const ReminderScreen({super.key});

  // ==========================================
  // SELECT REMINDER TIME
  // ==========================================

  Future<void> selectTime(
      BuildContext context,
      ReminderState state,
      ) async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: state.hour,
        minute: state.minute,
      ),
    );

    if (selectedTime != null && context.mounted) {
      context.read<ReminderCubit>().changeTime(
        selectedTime.hour,
        selectedTime.minute,
      );
    }
  }

  // ==========================================
  // MAIN REMINDER SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      AppTheme.pageBackground(context),

      body: SafeArea(
        child: BlocConsumer<
            ReminderCubit, ReminderState>(

          listener: (context, state) {
            final message =
                state.error ?? state.message;

            if (message != null) {
              ScaffoldMessenger.of(context)
                  .hideCurrentSnackBar();

              ScaffoldMessenger.of(context)
                  .showSnackBar(
                SnackBar(
                  content: Text(
                    message,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),

                  backgroundColor:
                  state.error != null
                      ? Colors.red.shade700
                      : AppTheme.navy,

                  behavior:
                  SnackBarBehavior.floating,
                ),
              );
            }
          },

          builder: (context, state) {
            final time = TimeOfDay(
              hour: state.hour,
              minute: state.minute,
            ).format(context);

            return ListView(
              padding: const EdgeInsets.all(20),

              children: [
                Text(
                  'Reminders',

                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.8,
                    color:
                    AppTheme.primaryText(context),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Manage your personal water reminders.',

                  style: TextStyle(
                    fontSize: 14,
                    color:
                    AppTheme.secondaryText(context),
                  ),
                ),

                const SizedBox(height: 25),

                buildHeroCard(context),

                const SizedBox(height: 30),

                Text(
                  'Reminder Settings',

                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color:
                    AppTheme.primaryText(context),
                  ),
                ),

                const SizedBox(height: 15),

                buildReminderSwitch(context, state),

                const SizedBox(height: 14),

                buildTimeCard(context, state, time),

                const SizedBox(height: 16),

                buildInformationCard(context),

                const SizedBox(height: 26),

                // Save Reminder Button
                SizedBox(
                  width: double.infinity,
                  height: 56,

                  child: ElevatedButton.icon(
                    onPressed: state.isLoading
                        ? null
                        : () {
                      context
                          .read<ReminderCubit>()
                          .saveReminder();
                    },

                    icon: const Icon(
                      Icons.check_circle_outline_rounded,
                    ),

                    label: const Text(
                      'Save Reminder',

                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.only(top: 20),

                    child: LinearProgressIndicator(),
                  ),

                const SizedBox(height: 30),
              ],
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // PREMIUM HERO CARD
  // ==========================================

  Widget buildHeroCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),

      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,

          colors: AppTheme.isDark(context)
              ? const [
            Color(0xFF123550),
            Color(0xFF075B89),
          ]
              : const [
            AppTheme.navy,
            AppTheme.primary,
          ],
        ),

        borderRadius: BorderRadius.circular(28),

        boxShadow: [
          BoxShadow(
            color: AppTheme.isDark(context)
                ? const Color(0x40000000)
                : const Color(0x350077B6),

            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),

      child: Column(
        children: [
          Container(
            width: 115,
            height: 115,

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,

                colors: [
                  Color(0x6090E0EF),
                  Color(0x100077B6),
                ],
              ),

              border: Border.all(
                color: const Color(0x4590E0EF),
              ),

              boxShadow: const [
                BoxShadow(
                  color: Color(0x40001D36),
                  blurRadius: 22,
                  offset: Offset(0, 12),
                ),
              ],
            ),

            child: const Icon(
              Icons.notifications_active_rounded,
              color: Colors.white,
              size: 65,

              shadows: [
                Shadow(
                  color: Color(0x80001D36),
                  offset: Offset(0, 7),
                  blurRadius: 12,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Stay on track.',

            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.6,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Personal reminders for your daily routine.',

            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 13,
              color: AppTheme.iceBlue,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DAILY REMINDER SWITCH
  // ==========================================

  Widget buildReminderSwitch(
      BuildContext context,
      ReminderState state,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),

      decoration: cardDecoration(context),

      child: Row(
        children: [
          buildIcon(
            context,
            Icons.notifications_active_outlined,
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  'Daily Reminder',

                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color:
                    AppTheme.primaryText(context),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  state.isEnabled
                      ? 'Reminder enabled'
                      : 'Reminder disabled',

                  style: TextStyle(
                    fontSize: 12,
                    color:
                    AppTheme.secondaryText(context),
                  ),
                ),
              ],
            ),
          ),

          Switch(
            value: state.isEnabled,

            activeThumbColor:
            AppTheme.accentColor(context),

            onChanged: state.isLoading
                ? null
                : (value) {
              context
                  .read<ReminderCubit>()
                  .toggleReminder(value);
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // REMINDER TIME CARD
  // ==========================================

  Widget buildTimeCard(
      BuildContext context,
      ReminderState state,
      String time,
      ) {
    return Material(
      color: AppTheme.cardBackground(context),

      borderRadius: BorderRadius.circular(22),

      child: InkWell(
        borderRadius: BorderRadius.circular(22),

        onTap: state.isLoading ||
            !state.isEnabled
            ? null
            : () => selectTime(context, state),

        child: Container(
          padding: const EdgeInsets.all(18),

          decoration: cardDecoration(context),

          child: Row(
            children: [
              buildIcon(
                context,
                Icons.schedule_rounded,
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [
                    Text(
                      'Reminder Time',

                      style: TextStyle(
                        fontSize: 14,
                        color:
                        AppTheme.secondaryText(context),
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      time,

                      style: TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: state.isEnabled
                            ? AppTheme.accentColor(context)
                            : AppTheme.secondaryText(context),
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right_rounded,

                color: state.isEnabled
                    ? AppTheme.accentColor(context)
                    : AppTheme.secondaryText(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // INFORMATION CARD
  // ==========================================

  Widget buildInformationCard(
      BuildContext context,
      ) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: AppTheme.isDark(context)
            ? const Color(0xFF203D54)
            : const Color(0xFFDDF2FC),

        borderRadius: BorderRadius.circular(18),
      ),

      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          Icon(
            Icons.info_outline_rounded,

            color: AppTheme.accentColor(context),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              'Tap Save Reminder to apply your settings. '
                  'Android may deliver scheduled reminders '
                  'slightly later than the selected time.',

              style: TextStyle(
                fontSize: 12,
                color: AppTheme.isDark(context)
                    ? AppTheme.darkText
                    : AppTheme.navy,

                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // REUSABLE ICON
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

  // ==========================================
  // ADAPTIVE CARD DECORATION
  // ==========================================

  BoxDecoration cardDecoration(
      BuildContext context,
      ) {
    return BoxDecoration(
      color: AppTheme.cardBackground(context),

      borderRadius: BorderRadius.circular(22),

      border: Border.all(
        color: AppTheme.borderColor(context),
      ),

      boxShadow: [
        BoxShadow(
          color: AppTheme.isDark(context)
              ? const Color(0x15000000)
              : const Color(0x08123B63),

          blurRadius: 15,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }
}
