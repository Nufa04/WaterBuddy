import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubits/water_cubit.dart';
import '../cubits/water_state.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/settings_state.dart';
import '../cubits/navigation_cubit.dart';
import '../models/water_record.dart';
import '../utils/app_theme.dart';
import '../widgets/water_bottle.dart';
import '../widgets/quick_add_sheet.dart';


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // ==========================================
  // CUSTOM WATER AMOUNT
  // ==========================================

  Future<void> showCustomAmount(
      BuildContext context,
      ) async {
    final amount = await showAmountDialog(
      context,
      title: 'Custom Amount',
      buttonLabel: 'Save Record',
    );

    if (amount != null && context.mounted) {
      await context.read<WaterCubit>().addWater(amount);
    }
  }

  // ==========================================
  // EDIT WATER RECORD
  // ==========================================

  Future<void> editWaterRecord(
      BuildContext context,
      WaterRecord record,
      ) async {
    final amount = await showAmountDialog(
      context,
      title: 'Edit Water Record',
      buttonLabel: 'Save Changes',
      initialAmount: record.amount,
    );

    if (amount != null && context.mounted) {
      await context.read<WaterCubit>().updateWater(
        record.copyWith(amount: amount),
      );
    }
  }

  // ==========================================
  // REUSABLE INPUT DIALOG
  // ==========================================

  Future<int?> showAmountDialog(
      BuildContext context, {
        required String title,
        required String buttonLabel,
        int? initialAmount,
      }) {
    String input = initialAmount?.toString() ?? '';
    final formKey = GlobalKey<FormState>();

    return showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),

          content: Form(
            key: formKey,
            child: TextFormField(
              initialValue: input,
              keyboardType: TextInputType.number,

              decoration: const InputDecoration(
                labelText: 'Water amount',
                suffixText: 'ml',
                prefixIcon: Icon(
                  Icons.water_drop_outlined,
                ),
              ),

              onChanged: (value) {
                input = value;
              },

              validator: (value) {
                final number =
                int.tryParse(value ?? '');

                if (number == null || number <= 0) {
                  return 'Enter a valid amount.';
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
                    int.parse(input),
                  );
                }
              },
              child: Text(buttonLabel),
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // DELETE RECORD
  // ==========================================

  Future<void> confirmDelete(
      BuildContext context,
      int id,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Record?'),

          content: const Text(
            'This water record will be permanently removed.',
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
                'Delete',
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
      await context.read<WaterCubit>().deleteWater(id);
    }
  }

  // ==========================================
  // HOME DASHBOARD
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      AppTheme.pageBackground(context),

      body: SafeArea(
        child: BlocConsumer<WaterCubit, WaterState>(
          listenWhen: (previous, current) =>
          previous.error != current.error,

          listener: (context, state) {
            if (state.error != null) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(
                SnackBar(
                  content: Text(state.error!),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },

          builder: (context, state) {
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<WaterCubit>().loadRecords(),

              child: ListView(
                physics:
                const AlwaysScrollableScrollPhysics(),

                padding: const EdgeInsets.all(20),

                children: [
                  buildHeader(context),

                  const SizedBox(height: 28),

                  Text(
                    DateFormat('EEEE, d MMMM')
                        .format(DateTime.now()),
                    style: TextStyle(
                      fontSize: 13,
                      color:
                      AppTheme.secondaryText(context),
                    ),
                  ),

                  const SizedBox(height: 10),

                  BlocBuilder<SettingsCubit, SettingsState>(
                    builder: (context, settings) {
                      return Text(
                        'Hello, ${settings.userName}!',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.7,
                          color:
                          AppTheme.primaryText(context),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),

                  buildWaterCard(context, state),

                  const SizedBox(height: 12),
                  buildDailyHydrationCard(context, state),

                  const SizedBox(height: 26),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Quick Add',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color:
                            AppTheme.primaryText(context),
                          ),
                        ),
                      ),

                      BlocBuilder<SettingsCubit, SettingsState>(
                        builder: (context, settings) {
                          return Tooltip(
                            message: 'Edit Quick Add shortcuts',
                            child: TextButton.icon(
                              onPressed: settings.isLoading
                                  ? null
                                  : () => QuickAddSheet.show(context),
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 18,
                              ),
                              label: const Text('Edit'),
                              style: TextButton.styleFrom(
                                foregroundColor: AppTheme.accentColor(context),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),


                  BlocBuilder<SettingsCubit, SettingsState>(
                    builder: (context, settings) {
                      const icons = [
                        Icons.local_drink_outlined,
                        Icons.local_drink_rounded,
                        Icons.water_drop_outlined,
                      ];

                      return Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: List.generate(
                          3,
                              (index) {
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: index == 2 ? 0 : 10,
                                ),

                                child: buildQuickAddCard(
                                  context,

                                  settings.quickAddAmounts[index],

                                  settings.quickAddNames[index],

                                  icons[index],

                                  state.isLoading ||
                                      settings.isLoading,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),


                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: state.isLoading
                          ? null
                          : () => showCustomAmount(context),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Custom Amount'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.accentColor(context),
                        side: BorderSide(
                          color: AppTheme.accentColor(context),
                        ),
                        minimumSize: const Size(0, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recent Activity',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color:
                            AppTheme.primaryText(context),
                          ),
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          context
                              .read<NavigationCubit>()
                              .changeTab(1);
                        },
                        child: const Text('View all'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (state.isLoading)
                    const LinearProgressIndicator(),

                  if (state.todayRecords.isEmpty &&
                      !state.isLoading)
                    buildEmptyState(context),

                  ...state.todayRecords.map(
                        (record) => buildRecordCard(
                      context,
                      record,
                      state,
                    ),
                  ),

                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // APPLICATION HEADER
  // ==========================================

  Widget buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 55,
          height: 55,

          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppTheme.primary,
                AppTheme.secondary,
              ],
            ),

            borderRadius: BorderRadius.circular(17),

            boxShadow: const [
              BoxShadow(
                color: Color(0x350077B6),
                blurRadius: 15,
                offset: Offset(0, 6),
              ),
            ],
          ),

          child: const Icon(
            Icons.water_drop_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              Text(
                'WaterBuddy.',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.8,
                  color:
                  AppTheme.primaryText(context),
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Daily hydration journal',
                style: TextStyle(
                  fontSize: 12,
                  color:
                  AppTheme.secondaryText(context),
                ),
              ),
            ],
          ),
        ),

        IconButton(
          tooltip: 'Reminders',

          onPressed: () {
            context.read<NavigationCubit>().changeTab(2);
          },

          icon: Icon(
            Icons.notifications_none_rounded,
            color: AppTheme.accentColor(context),
          ),
        ),
      ],
    );
  }

  // ==========================================
  // DYNAMIC WATER BOTTLE CARD
  // ==========================================

  Widget buildWaterCard(
      BuildContext context,
      WaterState state,
      ) {
    final total = state.todayTotal;

    final double progress =
    (total / 1000).clamp(0.0, 1.0).toDouble();

    final recordCount = state.todayRecords.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),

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

        borderRadius: BorderRadius.circular(30),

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

      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                const Text(
                  "TODAY'S INTAKE",
                  style: TextStyle(
                    color: AppTheme.iceBlue,
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 14),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,

                  child: Text(
                    '${NumberFormat.decimalPattern().format(total)} ml',

                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -1,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Water recorded today',
                  style: TextStyle(
                    color: AppTheme.iceBlue,
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 18),

                const Divider(
                  color: Color(0x40FFFFFF),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(
                      Icons.water_drop_outlined,
                      size: 18,
                      color: AppTheme.iceBlue,
                    ),

                    const SizedBox(width: 7),

                    Flexible(
                      child: Text(
                        recordCount == 1
                            ? '1 record today'
                            : '$recordCount records today',

                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                const Text(
                  'Bottle illustration: 1 L capacity',

                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: BlocBuilder<
                SettingsCubit, SettingsState>(
              builder: (context, settings) {
                return SizedBox(
                  height: 200,

                  child: FittedBox(
                    fit: BoxFit.contain,

                    child: WaterBottle(
                      progress: progress,
                      animationEnabled:
                      settings.animationEnabled,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // DAILY HYDRATION OVERVIEW
  // ==========================================

  Widget buildDailyHydrationCard(
      BuildContext context,
      WaterState water,
      ) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) {
        final hasRecords = water.todayRecords.isNotEmpty;
        final loading = water.isLoading;
        final accent = AppTheme.accentColor(context);
        final statusColor = hasRecords && !loading && water.error == null
            ? (AppTheme.isDark(context)
            ? const Color(0xFF81C995)
            : const Color(0xFF237A45))
            : accent;
        final format = NumberFormat.decimalPattern();

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground(context),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.borderColor(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.water_drop_outlined, color: accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Daily Hydration',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryText(context),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => context
                        .read<NavigationCubit>().changeTab(3),
                    child: const Text('Settings'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Recorded today: ${format.format(water.todayTotal)} ml',
                style: TextStyle(color: AppTheme.primaryText(context)),
              ),
              const SizedBox(height: 8),
              Text(
                settings.isLoading
                    ? 'Loading reference amount...'
                    : settings.hasDailyGoal
                    ? 'Personal reference: ${format.format(settings.dailyGoal)} ml'
                    : 'No personal reference set',
                style: TextStyle(color: AppTheme.secondaryText(context)),
              ),
              const SizedBox(height: 14),
              Divider(color: AppTheme.borderColor(context)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    loading || water.error != null || !hasRecords
                        ? Icons.info_outline_rounded
                        : Icons.check_circle_rounded,
                    color: statusColor,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      loading
                          ? 'Updating records...'
                          : water.error != null
                          ? 'Unable to update records'
                          : hasRecords
                          ? 'Today’s records available'
                          : 'No records today',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Recorded amounts do not assess hydration status.',
                style: TextStyle(
                  fontSize: 11,
                  color: AppTheme.secondaryText(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ==========================================
  // QUICK ADD CARD
  // ==========================================

  Widget buildQuickAddCard(
      BuildContext context,
      int amount,
      String label,
      IconData icon,
      bool isLoading,
      ) {
    return Material(
      color: AppTheme.cardBackground(context),
      borderRadius: BorderRadius.circular(22),

      child: InkWell(
        borderRadius: BorderRadius.circular(22),

        onTap: isLoading
            ? null
            : () {
          context.read<WaterCubit>().addWater(amount);
        },

        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 18,
          ),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),

            border: Border.all(
              color: AppTheme.borderColor(context),
            ),
          ),

          child: Column(
            children: [
              Icon(
                icon,
                color: AppTheme.accentColor(context),
                size: 30,
              ),

              const SizedBox(height: 14),

              FittedBox(
                fit: BoxFit.scaleDown,

                child: Text(
                  '$amount ml',

                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color:
                    AppTheme.primaryText(context),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              SizedBox(
                height: 32,

                child: Text(
                  label,

                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 11,
                    color:
                    AppTheme.secondaryText(context),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              Container(
                width: 36,
                height: 36,

                decoration: BoxDecoration(
                  color:
                  AppTheme.iconBackground(context),
                  shape: BoxShape.circle,
                ),

                child: Icon(
                  Icons.add_rounded,
                  color:
                  AppTheme.accentColor(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // RECENT ACTIVITY CARD
  // ==========================================

  Widget buildRecordCard(
      BuildContext context,
      WaterRecord record,
      WaterState state,
      ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(22),

        border: Border.all(
          color: AppTheme.borderColor(context),
        ),
      ),

      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,

            decoration: BoxDecoration(
              color: AppTheme.iconBackground(context),
              borderRadius: BorderRadius.circular(15),
            ),

            child: Icon(
              Icons.water_drop_rounded,
              color: AppTheme.accentColor(context),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [
                Text(
                  '${record.amount} ml',

                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color:
                    AppTheme.primaryText(context),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  DateFormat('h:mm a')
                      .format(record.dateTime),

                  style: TextStyle(
                    fontSize: 12,
                    color:
                    AppTheme.secondaryText(context),
                  ),
                ),
              ],
            ),
          ),

          PopupMenuButton<String>(
            enabled:
            !state.isLoading && record.id != null,

            tooltip: 'Record options',

            color: AppTheme.cardBackground(context),

            icon: Icon(
              Icons.more_vert_rounded,
              color:
              AppTheme.secondaryText(context),
            ),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            onSelected: (value) {
              if (value == 'edit') {
                editWaterRecord(context, record);
              } else if (value == 'delete' &&
                  record.id != null) {
                confirmDelete(context, record.id!);
              }
            },

            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'edit',

                child: Row(
                  children: [
                    Icon(
                      Icons.edit_outlined,
                      color:
                      AppTheme.accentColor(context),
                    ),

                    const SizedBox(width: 12),

                    const Text('Edit Record'),
                  ],
                ),
              ),

              PopupMenuItem<String>(
                value: 'delete',

                child: Row(
                  children: [
                    Icon(
                      Icons.delete_outline_rounded,
                      color: Theme.of(context)
                          .colorScheme.error,
                    ),

                    const SizedBox(width: 12),

                    const Text('Delete Record'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================
  // EMPTY STATE
  // ==========================================

  Widget buildEmptyState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),

      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        children: [
          Icon(
            Icons.water_drop_outlined,
            size: 45,
            color: AppTheme.accentColor(context),
          ),

          const SizedBox(height: 15),

          Text(
            'No records yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryText(context),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Your water records will appear here.',
            textAlign: TextAlign.center,

            style: TextStyle(
              fontSize: 13,
              color: AppTheme.secondaryText(context),
            ),
          ),
        ],
      ),
    );
  }
}
