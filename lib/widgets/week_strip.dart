import 'package:flutter/material.dart';
import '../utils/app_colors.dart';
import '../utils/date_helper.dart';

class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.today,
    required this.selected,
    required this.onSelect,
    required this.doneCountOn,
  });

  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  final int Function(DateTime date) doneCountOn;

  @override
  Widget build(BuildContext context) {
    final start = startOfWeek(today);
    return Row(
      children: List<Widget>.generate(7, (i) {
        final day = addDays(start, i);
        return Expanded(
          child: _DayChip(
            day: day,
            isSelected: dateKey(day) == dateKey(selected),
            isFuture: day.isAfter(today),
            hasDone: doneCountOn(day) > 0,
            onTap: onSelect,
          ),
        );
      }),
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.day,
    required this.isSelected,
    required this.isFuture,
    required this.hasDone,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isFuture;
  final bool hasDone;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = isSelected ? scheme.onPrimary : scheme.onSurface;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: isFuture ? null : () => onTap(day),
      child: Opacity(
        opacity: isFuture ? 0.4 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 3),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                dayShortId[day.weekday - 1],
                style: TextStyle(
                  fontSize: 11,
                  color: isSelected
                      ? fg.withValues(alpha: 0.85)
                      : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasDone
                      ? (isSelected ? scheme.onPrimary : AppColors.accent)
                      : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}