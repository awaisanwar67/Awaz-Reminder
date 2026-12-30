import 'dart:math' as math;

import 'package:awaz_reminder/viewmodel/done_viewmodel.dart';
import 'package:awaz_reminder/viewmodel/ringing_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import 'done_screen.dart';

class RingingScreen extends StatefulWidget {
  const RingingScreen({super.key});

  @override
  State<RingingScreen> createState() => _RingingScreenState();
}

class _RingingScreenState extends State<RingingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 2))
        ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RingingViewModel>();
    final r = vm.reminder;

    return PopScope(
      canPop: false, // alarm sirf buttons se band ho
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(gradient: AppColors.gradient),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              child: Column(
                children: [
                  const Text('REMINDER',
                      style: TextStyle(
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFFFD27A))),
                  const SizedBox(height: 8),
                  Text(r.timeLabel,
                      style: const TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: 240,
                    height: 210,
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (_, __) => Stack(
                        alignment: Alignment.center,
                        children: [
                          _ring(180 + 60 * _c.value, .25 * (1 - _c.value)),
                          _ring(130 + 60 * _c.value, .35 * (1 - _c.value)),
                          Container(
                            width: 112,
                            height: 112,
                            decoration: const BoxDecoration(
                                shape: BoxShape.circle, color: AppColors.amber),
                            child: const Icon(
                                Icons.notifications_active_rounded,
                                size: 54,
                                color: AppColors.navy),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(r.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.16),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: Colors.white.withOpacity(.28)),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 36,
                          child: AnimatedBuilder(
                            animation: _c,
                            builder: (_, __) => Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(8, (i) {
                                final h = vm.isSpeaking
                                    ? 10 +
                                        24 *
                                            (math
                                                .sin(_c.value * 2 * math.pi + i)
                                                .abs())
                                    : 8.0;
                                return Container(
                                  width: 6,
                                  height: h,
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 3),
                                  decoration: BoxDecoration(
                                    color: i.isEven
                                        ? AppColors.amber
                                        : const Color(0xFFDDD6FE),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text('"${r.message}"',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 17,
                                height: 1.45,
                                fontWeight: FontWeight.w700,
                                color: Colors.white)),
                      ],
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: () async {
                      final stats = await vm.done();
                      if (!context.mounted) return;
                      Navigator.of(context).pushReplacement(MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => DoneViewModel(stats),
                          child: const DoneScreen(),
                        ),
                      ));
                    },
                    icon: const Icon(Icons.check_rounded, size: 26),
                    label: const Text('Kaam Ho Gaya'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(60),
                      backgroundColor: AppColors.green,
                      foregroundColor: const Color(0xFF052E16),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20)),
                      textStyle: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () async {
                      await vm.snooze();
                      if (context.mounted) Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withOpacity(.5), width: 2),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    child: const Text('5 minute baad yaad dilayein'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _ring(double size, double opacity) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border:
              Border.all(color: Colors.white.withOpacity(opacity), width: 2),
        ),
      );
}
