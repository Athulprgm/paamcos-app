import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:multicred_agent/core/theme/app_typography.dart';
import 'package:multicred_agent/core/theme/theme_context.dart';
import 'package:multicred_agent/core/utils/date_period_utils.dart';

/// Horizontal `YYYY-MM` period selector (newest first) with theme adaptation.
class MonthPeriodSelector extends StatelessWidget {
  const MonthPeriodSelector({
    super.key,
    required this.period,
    required this.onChanged,
    this.monthsBack = 12,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  });

  /// Currently selected period (`YYYY-MM`).
  final String period;

  final ValueChanged<String> onChanged;

  /// How many months to offer (current month included).
  final int monthsBack;

  final EdgeInsetsGeometry padding;

  static final DateFormat _label = DateFormat('MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final List<String> periods =
        DatePeriodUtils.recentPeriods(count: monthsBack);

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: periods.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final String value = periods[index];
          final bool selected = value == period;
          final DateTime? date = DatePeriodUtils.parsePeriod(value);

          return GestureDetector(
            onTap: () => onChanged(value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: selected
                    ? context.primaryColor.withValues(alpha: 0.16)
                    : context.cardBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: selected
                      ? context.primaryColor
                      : context.cardBorderColor,
                  width: selected ? 1.4 : 1.0,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (selected) ...<Widget>[
                    Icon(Icons.circle,
                        size: 7, color: context.primaryColor),
                    const SizedBox(width: 7),
                  ],
                  Text(
                    date == null ? value : _label.format(date),
                    style: AppTypography.label.copyWith(
                      color: selected
                          ? context.primaryColor
                          : context.textSecondary,
                      fontSize: 12.5,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                    ),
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
