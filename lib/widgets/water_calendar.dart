import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/water_record.dart';
import '../utils/app_theme.dart';

class WaterCalendar extends StatelessWidget {
  const WaterCalendar({
    super.key,
    required this.selectedDate,
    required this.records,
    required this.onDateSelected,
    this.onMonthTap,
  });

  final DateTime selectedDate;
  final List<WaterRecord> records;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback? onMonthTap;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = DateUtils.dateOnly(selectedDate);
    final month = DateTime(selected.year, selected.month);
    final firstAllowed = DateTime(2000);
    final currentMonth = DateTime(today.year, today.month);
    final offset = month.weekday - 1;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final recordedDays = records
        .where((record) => record.dateTime.year == month.year &&
        record.dateTime.month == month.month)
        .map((record) => record.dateTime.day)
        .toSet();
    final accent = AppTheme.accentColor(context);
    final primaryText = AppTheme.primaryText(context);
    final secondaryText = AppTheme.secondaryText(context);
    final markerColor = AppTheme.isDark(context)
        ? AppTheme.iceBlue
        : AppTheme.primary;
    final rowCount = (offset + days + 6) ~/ 7;

    void moveMonth(int delta) {
      final target = DateTime(month.year, month.month + delta);
      if (target.isBefore(firstAllowed) || target.isAfter(currentMonth)) {
        return;
      }
      onDateSelected(target);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground(context),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: AppTheme.borderColor(context)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.calendar_month_rounded, color: accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your Calendar',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryText,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => onDateSelected(today),
                child: const Text('Today'),
              ),
            ],
          ),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous month',
                onPressed: month.isAfter(firstAllowed)
                    ? () => moveMonth(-1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: TextButton(
                  onPressed: onMonthTap,
                  style: TextButton.styleFrom(
                    foregroundColor: primaryText,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Text(
                          DateFormat('MMMM yyyy').format(month),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.keyboard_arrow_down_rounded, color: accent, size: 20),
                    ],
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: month.isBefore(currentMonth)
                    ? () => moveMonth(1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: _weekdays.map((day) => Expanded(
              child: Text(day, textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: secondaryText)),
            )).toList(),
          ),
          const SizedBox(height: 8),
          ...List.generate(rowCount, (row) => Row(
            children: List.generate(7, (column) {
              final day = row * 7 + column - offset + 1;
              if (day < 1 || day > days) {
                return const Expanded(child: SizedBox(height: 48));
              }
              final date = DateTime(month.year, month.month, day);
              final isSelected = DateUtils.isSameDay(date, selected);
              final isToday = DateUtils.isSameDay(date, today);
              final isFuture = date.isAfter(today);
              final hasRecord = recordedDays.contains(day);
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: isSelected,
                  enabled: !isFuture,
                  label: '${DateFormat('EEEE, d MMMM yyyy').format(date)}'
                      '${hasRecord ? ', has records' : ', no records'}',
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.all(1),
                    child: Material(
                      color: isSelected ? AppTheme.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: isFuture ? null : () => onDateSelected(date),
                        child: Container(
                          height: 46,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: isToday && !isSelected
                                ? Border.all(color: accent)
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text('$day', style: TextStyle(
                                fontSize: 14,
                                fontWeight: isSelected || isToday
                                    ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? Colors.white : isFuture
                                    ? secondaryText.withValues(alpha: 0.45)
                                    : primaryText,
                              )),
                              const SizedBox(height: 3),
                              Container(
                                width: 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: !hasRecord ? Colors.transparent
                                      : isSelected ? Colors.white : markerColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          )),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              _legend(markerColor, 'Recorded day', secondaryText, true),
              _legend(AppTheme.primary, 'Selected date', secondaryText, false),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: AppTheme.borderColor(context), height: 1),
          const SizedBox(height: 12),
          Text(
            'Selected: ${DateFormat('EEEE, d MMMM yyyy').format(selected)}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: secondaryText),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label, Color textColor, bool dot) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: dot ? 7 : 10,
          height: dot ? 7 : 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(dot ? 8 : 3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 11, color: textColor)),
      ],
    );
  }
}
