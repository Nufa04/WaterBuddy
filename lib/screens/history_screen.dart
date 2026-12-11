import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../cubits/water_cubit.dart';
import '../cubits/water_state.dart';
import '../cubits/settings_cubit.dart';
import '../cubits/settings_state.dart';
import '../models/water_record.dart';
import '../utils/app_theme.dart';
import '../widgets/water_calendar.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() =>
      _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime selectedDate = DateTime.now();
  bool showMonthly = false;

  // ==========================================
  // DATE AND RECORD FUNCTIONS
  // ==========================================

  bool isSameDate(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  List<WaterRecord> getSelectedRecords(
      List<WaterRecord> records,
      ) {
    final selectedRecords = records
        .where(
          (record) => isSameDate(
        record.dateTime,
        selectedDate,
      ),
    )
        .toList();

    selectedRecords.sort(
          (a, b) => b.dateTime.compareTo(a.dateTime),
    );

    return selectedRecords;
  }

  List<DateTime> getWeekDates() {
    final monday = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day -
          (selectedDate.weekday - 1),
    );

    return List.generate(
      7,
          (index) => DateTime(
        monday.year,
        monday.month,
        monday.day + index,
      ),
    );
  }

  List<DateTime> getPeriodDates() {
    if (!showMonthly) return getWeekDates();
    final days = DateTime(selectedDate.year, selectedDate.month + 1, 0).day;
    return List.generate(days, (i) => DateTime(
      selectedDate.year, selectedDate.month, i + 1,
    ));
  }

  List<WaterRecord> getPeriodRecords(List<WaterRecord> records) {
    final dates = getPeriodDates();
    return records.where((record) => dates.any(
          (date) => isSameDate(record.dateTime, date),
    )).toList();
  }

  List<int> getPeriodAmounts(List<WaterRecord> records) {
    final dates = getPeriodDates();
    final daily = dates.map((date) => records.where(
          (record) => isSameDate(record.dateTime, date),
    ).fold<int>(0, (sum, record) => sum + record.amount)).toList();
    if (!showMonthly) return daily;
    // Monthly groups: 1–7, 8–14, 15–21, 22–28, 29–end.
    return List.generate((daily.length / 7).ceil(), (i) =>
        daily.skip(i * 7).take(7).fold<int>(0, (sum, value) => sum + value),
    );
  }

  // ==========================================
  // DATE PICKER
  // ==========================================

  Future<void> selectDate(
      BuildContext context,
      ) async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // ==========================================
  // EDIT WATER RECORD
  // ==========================================

  Future<void> editRecord(
      BuildContext context,
      WaterRecord record,
      ) async {
    String input = record.amount.toString();
    final formKey = GlobalKey<FormState>();

    final amount = await showDialog<int>(
      context: context,

      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Edit Water Record'),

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
              child: const Text('Save Changes'),
            ),
          ],
        );
      },
    );

    if (amount != null && context.mounted) {
      await context.read<WaterCubit>().updateWater(
        record.copyWith(amount: amount),
      );
    }
  }

  // ==========================================
  // DELETE RECORD
  // ==========================================

  Future<void> deleteRecord(
      BuildContext context,
      WaterRecord record,
      ) async {
    if (record.id == null) return;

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
      await context
          .read<WaterCubit>()
          .deleteWater(record.id!);
    }
  }

  // ==========================================
  // MAIN HISTORY SCREEN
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
            final selectedRecords =
            getSelectedRecords(state.records);

            final total = selectedRecords.fold<int>(
              0,
                  (sum, record) => sum + record.amount,
            );

            final periodRecords = getPeriodRecords(state.records);
            final periodAmounts = getPeriodAmounts(periodRecords);

            return RefreshIndicator(
              onRefresh: () =>
                  context.read<WaterCubit>().loadRecords(),

              child: ListView(
                physics:
                const AlwaysScrollableScrollPhysics(),

                padding: const EdgeInsets.all(20),

                children: [
                  Text(
                    'History',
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
                    'Review your daily water records.',
                    style: TextStyle(
                      fontSize: 14,
                      color:
                      AppTheme.secondaryText(context),
                    ),
                  ),

                  const SizedBox(height: 25),

                  WaterCalendar(
                    selectedDate: selectedDate,
                    records: state.records,
                    onMonthTap: () => selectDate(context),
                    onDateSelected: (date) {
                      setState(() {
                        selectedDate = date;
                      });
                    },
                  ),

                  const SizedBox(height: 18),

                  buildSummaryCard(
                    context,
                    total,
                    selectedRecords.length,
                  ),

                  BlocBuilder<SettingsCubit, SettingsState>(
                    builder: (context, settings) {
                      if (settings.isLoading || !settings.hasDailyGoal) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBackground(context),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppTheme.borderColor(context)),
                          ),
                          child: Row(children: [
                            Icon(Icons.info_outline_rounded, color: AppTheme.accentColor(context)),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Personal Reference', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryText(context))),
                                const SizedBox(height: 5),
                                Text('${settings.dailyGoal} ml', style: TextStyle(color: AppTheme.secondaryText(context))),
                                const SizedBox(height: 5),
                                Text('Current preference, not a medical assessment.', style: TextStyle(fontSize: 11, color: AppTheme.secondaryText(context))),
                              ],
                            )),
                          ]),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 26),

                  buildStatisticsChart(
                    context,
                    periodAmounts,
                    periodRecords,
                  ),

                  const SizedBox(height: 16),

                  buildSmartInsights(context, periodRecords),

                  const SizedBox(height: 28),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Water Records',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color:
                            AppTheme.primaryText(context),
                          ),
                        ),
                      ),

                      Text(
                        '${selectedRecords.length} records',
                        style: TextStyle(
                          fontSize: 12,
                          color:
                          AppTheme.secondaryText(context),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 15),

                  if (state.isLoading)
                    const LinearProgressIndicator(),

                  if (selectedRecords.isEmpty &&
                      !state.isLoading)
                    buildEmptyState(context),

                  ...selectedRecords.map(
                        (record) => buildRecordCard(
                      context,
                      record,
                      state.isLoading,
                    ),
                  ),

                  const SizedBox(height: 25),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ==========================================
  // DAILY SUMMARY CARD
  // ==========================================

  Widget buildSummaryCard(
      BuildContext context,
      int total,
      int recordCount,
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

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
                : const Color(0x300077B6),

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
                  'DAILY SUMMARY',
                  style: TextStyle(
                    color: AppTheme.iceBlue,
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 12),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,

                  child: Text(
                    '${NumberFormat.decimalPattern().format(total)} ml',

                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  recordCount == 1
                      ? '1 recorded entry'
                      : '$recordCount recorded entries',

                  style: const TextStyle(
                    color: AppTheme.iceBlue,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 80,
            height: 80,

            decoration: BoxDecoration(
              shape: BoxShape.circle,

              gradient: const LinearGradient(
                colors: [
                  Color(0x6090E0EF),
                  Color(0x2000B4D8),
                ],
              ),

              border: Border.all(
                color: const Color(0x4590E0EF),
              ),
            ),

            child: const Icon(
              Icons.water_drop_rounded,
              color: Colors.white,
              size: 44,

              shadows: [
                Shadow(
                  color: Color(0x50001D36),
                  blurRadius: 12,
                  offset: Offset(0, 5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // WEEKLY BAR CHART
  // ==========================================

  Widget buildStatisticsChart(
      BuildContext context,
      List<int> amounts,
      List<WaterRecord> periodRecords,
      ) {
    final dates = getPeriodDates();
    final recordedDays = periodRecords.map((r) => DateTime(r.dateTime.year, r.dateTime.month, r.dateTime.day)).toSet().length;

    final periodTotal = amounts.fold<int>(
      0,
          (sum, amount) => sum + amount,
    );

    final highest = amounts.fold<int>(
      0,
          (maximum, amount) =>
      amount > maximum ? amount : maximum,
    );

    final double interval = highest <= 1000
        ? 250.0
        : ((highest / 4 / 100).ceil() * 100)
        .toDouble();

    final double maxY = highest == 0
        ? 1000.0
        : ((highest / interval).ceil() * interval)
        .toDouble();

    final dayLabels = showMonthly
        ? List.generate(amounts.length, (i) => 'W${i + 1}')
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(26),

        border: Border.all(
          color: AppTheme.borderColor(context),
        ),
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [
          Text(
            'Your Insights',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryText(context),
            ),
          ),

          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: ChoiceChip(
                label: const Text('Weekly'),
                selected: !showMonthly,
                onSelected: (_) => setState(() => showMonthly = false),
              )),
              const SizedBox(width: 8),
              Expanded(child: ChoiceChip(
                label: const Text('Monthly'),
                selected: showMonthly,
                onSelected: (_) => setState(() => showMonthly = true),
              )),
            ],
          ),
          const SizedBox(height: 12),

          Text(
            '${DateFormat('d MMM').format(dates.first)}'
                ' - '
                '${DateFormat('d MMM').format(dates.last)}',

            style: TextStyle(
              fontSize: 12,
              color: AppTheme.secondaryText(context),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            '${NumberFormat.decimalPattern().format(periodTotal)} ml',

            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: AppTheme.accentColor(context),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            showMonthly ? 'Total recorded for selected month' : 'Total recorded for selected week',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.secondaryText(context),
            ),
          ),

          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: buildInsightMetric(context, Icons.calendar_today_rounded, 'Recorded days', '$recordedDays')),
            const SizedBox(width: 10),
            Expanded(child: buildInsightMetric(context, Icons.list_alt_rounded, 'Total entries', '${periodRecords.length}')),
          ]),
          if (periodRecords.isEmpty) ...[
            const SizedBox(height: 12),
            Text('No records for this period.', style: TextStyle(color: AppTheme.secondaryText(context))),
          ],
          const SizedBox(height: 28),

          SizedBox(
            height: 220,

            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: maxY,
                alignment: BarChartAlignment.spaceAround,

                borderData: FlBorderData(
                  show: false,
                ),

                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: interval,

                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color:
                      AppTheme.borderColor(context),
                      strokeWidth: 1,
                    );
                  },
                ),

                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ),
                  ),

                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: false,
                    ),
                  ),

                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      interval: interval,

                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),

                          style: TextStyle(
                            fontSize: 10,
                            color:
                            AppTheme.secondaryText(context),
                          ),
                        );
                      },
                    ),
                  ),

                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,

                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();

                        if (index < 0 || index >= amounts.length) {
                          return const SizedBox.shrink();
                        }

                        return Padding(
                          padding:
                          const EdgeInsets.only(top: 9),

                          child: Text(
                            dayLabels[index],

                            style: TextStyle(
                              fontSize: 10,
                              fontWeight:
                              FontWeight.w500,
                              color:
                              AppTheme.secondaryText(context),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                barGroups: List.generate(
                  amounts.length,
                      (index) {
                    final selected = showMonthly
                        ? index == (selectedDate.day - 1) ~/ 7
                        : isSameDate(dates[index], selectedDate);

                    return BarChartGroupData(
                      x: index,

                      barRods: [
                        BarChartRodData(
                          toY: amounts[index].toDouble(),
                          width: 17,

                          borderRadius:
                          BorderRadius.circular(6),

                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,

                            colors: selected
                                ? const [
                              AppTheme.primary,
                              AppTheme.iceBlue,
                            ]
                                : const [
                              Color(0xFF075B89),
                              Color(0xFF00B4D8),
                            ],
                          ),

                          backDrawRodData:
                          BackgroundBarChartRodData(
                            show: true,
                            toY: maxY,
                            color: AppTheme.iconBackground(
                              context,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                barTouchData: BarTouchData(
                  enabled: true,
                ),
              ),
            ),
          ),

          const SizedBox(height: 15),

          Center(
            child: Text(
              showMonthly ? 'W1: 1–7 • W2: 8–14 • W3: 15–21 • W4: 22–28 • W5: 29–end (if present)' : 'Recorded water intake (ml)',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.secondaryText(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // SMART HYDRATION INSIGHTS — RECORD ANALYSIS
  // ==========================================

  Widget buildSmartInsights(
      BuildContext context,
      List<WaterRecord> periodRecords,
      ) {
    final today = DateUtils.dateOnly(DateTime.now());
    final elapsedDates = getPeriodDates()
        .where((date) => !date.isAfter(today))
        .toList();
    final elapsedDays = elapsedDates.length;
    final dailyTotals = <DateTime, int>{};
    for (final record in periodRecords) {
      final day = DateUtils.dateOnly(record.dateTime);
      if (!day.isAfter(today)) {
        dailyTotals.update(day, (value) => value + record.amount,
            ifAbsent: () => record.amount);
      }
    }
    final recordedDays = dailyTotals.length;
    final consistency = elapsedDays == 0 ? 0.0 : recordedDays / elapsedDays;
    final total = dailyTotals.values.fold<int>(0, (sum, amount) => sum + amount);
    final average = recordedDays == 0 ? 0 : (total / recordedDays).round();
    final period = showMonthly ? 'month' : 'week';
    String status;
    String feedback;
    IconData statusIcon;
    final entryCount = periodRecords.where((record) =>
    !DateUtils.dateOnly(record.dateTime).isAfter(today)).length;
    if (entryCount == 0) {
      status = 'No Records Yet';
      feedback = 'There are no recorded entries for this $period.';
      statusIcon = Icons.calendar_today_rounded;
    } else if (entryCount == 1) {
      status = 'First Entry Recorded';
      feedback = 'Your first entry for this $period has been recorded successfully.';
      statusIcon = Icons.check_circle_outline_rounded;
    } else if (recordedDays == 1) {
      status = 'Single-Day Overview';
      feedback = '$entryCount entries are available for one day in this $period.';
      statusIcon = Icons.event_note_rounded;
    } else {
      status = 'Multi-Day Overview';
      feedback = '$entryCount entries are available across $recordedDays days this $period.';
      statusIcon = Icons.calendar_month_rounded;
    }
    final accent = AppTheme.accentColor(context);
    final primary = AppTheme.primaryText(context);
    final secondary = AppTheme.secondaryText(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(Icons.auto_awesome_rounded, color: accent),
            const SizedBox(width: 10),
            Expanded(child: Text('Smart Hydration Insights',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primary))),
          ]),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.iconBackground(context),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(children: [
              Icon(statusIcon, color: entryCount == 1 ? Colors.green : accent, size: 30),
              const SizedBox(width: 12),
              Expanded(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('RECORDING STATUS', style: TextStyle(fontSize: 10, letterSpacing: 1, color: secondary)),
                  const SizedBox(height: 5),
                  Text(status, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: primary)),
                ],
              )),
            ]),
          ),
          const SizedBox(height: 14),
          Text(feedback, style: TextStyle(fontSize: 13, height: 1.5, color: secondary)),
          const SizedBox(height: 16),
          Text('Record coverage: $recordedDays of $elapsedDays elapsed days',
              style: TextStyle(fontSize: 13, color: primary)),
          const SizedBox(height: 8),
          Text('${(consistency * 100).toStringAsFixed(1)}% of days recorded',
              style: TextStyle(fontSize: 13, color: secondary)),
          const SizedBox(height: 12),
          Text(recordedDays == 0 ? 'Average on recorded days: —' :
          'Average on recorded days: ${NumberFormat.decimalPattern().format(average)} ml',
              style: TextStyle(fontSize: 13, color: primary)),
          const SizedBox(height: 14),
          Divider(color: AppTheme.borderColor(context)),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.info_outline_rounded, color: secondary, size: 17),
            const SizedBox(width: 8),
            Expanded(child: Text(
              'Based on recorded data only. This does not assess whether your hydration is sufficient.',
              style: TextStyle(fontSize: 11, height: 1.4, color: secondary),
            )),
          ]),
        ],
      ),
    );
  }

  Widget buildInsightMetric(BuildContext context, IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.iconBackground(context),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppTheme.accentColor(context)),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(fontSize: 12, color: AppTheme.secondaryText(context))),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primaryText(context))),
      ]),
    );
  }

  // ==========================================
  // WATER RECORD CARD
  // ==========================================

  Widget buildRecordCard(
      BuildContext context,
      WaterRecord record,
      bool isLoading,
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
          buildIcon(
            context,
            Icons.water_drop_rounded,
          ),

          const SizedBox(width: 13),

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
                    color: AppTheme.primaryText(context),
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
            enabled: !isLoading && record.id != null,

            tooltip: 'Record options',

            color: AppTheme.cardBackground(context),

            icon: Icon(
              Icons.more_vert_rounded,
              color: AppTheme.secondaryText(context),
            ),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),

            onSelected: (value) {
              if (value == 'edit') {
                editRecord(context, record);
              } else if (value == 'delete') {
                deleteRecord(context, record);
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
            Icons.history_rounded,
            size: 48,
            color: AppTheme.accentColor(context),
          ),

          const SizedBox(height: 15),

          Text(
            'No records found',

            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryText(context),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'There are no water records for this date.',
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
}
