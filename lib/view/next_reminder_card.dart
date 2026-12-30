import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../models/reminder.dart';

/// Home ke header ka "Agla Reminder" glass card
class NextReminderCard extends StatelessWidget {
  const NextReminderCard(
      {super.key, required this.reminder, required this.countdown});
  final Reminder? reminder;
  final String countdown;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.16),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white.withOpacity(.28)),
      ),
      child: reminder == null
          ? const Text(
              'Abhi koi reminder nahi hai.\nNeeche + dabaa kar naya banayein.',
              style: TextStyle(color: Colors.white, fontSize: 15, height: 1.4))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('AGLA REMINDER',
                    style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFFD27A))),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(reminder!.timeLabel,
                                style: const TextStyle(
                                    fontSize: 44,
                                    height: 1.05,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ),
                          Text(reminder!.title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                          color: AppColors.amber,
                          borderRadius: BorderRadius.circular(14)),
                      child: Text(countdown,
                          style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Row(children: [
                  Icon(Icons.volume_up_rounded,
                      size: 18, color: Color(0xFFEDE9FE)),
                  SizedBox(width: 8),
                  Text('Awaz mein sunayegi',
                      style: TextStyle(fontSize: 13, color: Color(0xFFEDE9FE))),
                ]),
              ],
            ),
    );
  }
}
