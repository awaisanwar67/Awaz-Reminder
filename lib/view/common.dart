import 'package:awaz_reminder/models/reminder.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

IconData iconFor(String title) {
  final t = title.toLowerCase();
  if (t.contains('class') || t.contains('study') || t.contains('assignment')) {
    return Icons.menu_book_rounded;
  }
  if (t.contains('dawai') || t.contains('medicine') || t.contains('tablet')) {
    return Icons.medication_rounded;
  }
  if (t.contains('gym') || t.contains('walk') || t.contains('exercise')) {
    return Icons.fitness_center_rounded;
  }
  return Icons.notifications_active_rounded;
}

/// Gol chhote M T W T F S S dots (Home card ke liye)
class DaysDots extends StatelessWidget {
  const DaysDots({super.key, required this.days, required this.color});
  final List<bool> days;
  final Color color;

  @override
  Widget build(BuildContext context) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      children: List.generate(7, (i) {
        final on = days[i];
        return Container(
          width: 22,
          height: 22,
          margin: const EdgeInsets.only(right: 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: on ? color : AppColors.chip,
          ),
          child: Text(letters[i],
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: on ? Colors.white : Colors.grey.shade600)),
        );
      }),
    );
  }
}

class WeekdaySelector extends StatelessWidget {
  const WeekdaySelector(
      {super.key, required this.days, required this.onToggle});
  final List<bool> days;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    const letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (i) {
        final on = days[i];
        return Column(
          children: [
            Semantics(
              button: true,
              selected: on,
              label: Reminder.dayShort[i],
              child: GestureDetector(
                onTap: () => onToggle(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: on ? AppColors.violet : Colors.white,
                    border: Border.all(
                        color: on ? AppColors.violet : AppColors.border,
                        width: 2),
                  ),
                  child: Text(letters[i],
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: on ? Colors.white : AppColors.navy)),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(Reminder.dayShort[i],
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.grey)),
          ],
        );
      }),
    );
  }
}
