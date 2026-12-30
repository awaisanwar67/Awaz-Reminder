import 'package:awaz_reminder/viewmodel/done_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';

class DoneScreen extends StatelessWidget {
  const DoneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DoneViewModel>();

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.gradient),
        child: SafeArea(
          child: Stack(
            children: [
              const _Dot(top: 40, left: 36, size: 14, color: AppColors.amber),
              const _Dot(
                  top: 90,
                  right: 40,
                  size: 18,
                  color: Colors.white,
                  square: true),
              const _Dot(top: 190, left: 60, size: 12, color: AppColors.green),
              const _Dot(
                  top: 50, right: 120, size: 12, color: Color(0xFFF472B6)),
              const _Dot(
                  top: 230, right: 50, size: 14, color: Color(0xFFFFD27A)),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                child: Column(
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (_, v, child) =>
                          Transform.scale(scale: v, child: child),
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.green,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.white.withOpacity(.18),
                                spreadRadius: 16),
                            BoxShadow(
                                color: Colors.white.withOpacity(.08),
                                spreadRadius: 34),
                          ],
                        ),
                        child: const Icon(Icons.check_rounded,
                            size: 80, color: Colors.white),
                      ),
                    ),
                    const SizedBox(height: 64),
                    Text(vm.title,
                        style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    const SizedBox(height: 10),
                    Text(vm.subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 17,
                            height: 1.5,
                            color: Color(0xFFEDE9FE))),
                    const SizedBox(height: 26),
                    Row(children: [
                      Expanded(
                          child: _stat('${vm.stats.streak}', 'din ka streak',
                              Colors.white, AppColors.violet, AppColors.grey)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: _stat('${vm.stats.completed}', 'kaam mukammal',
                              AppColors.amber, AppColors.navy, AppColors.navy)),
                    ]),
                    const Spacer(),
                    FilledButton(
                      onPressed: () =>
                          Navigator.of(context).popUntil((r) => r.isFirst),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF4C1D95),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        textStyle: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      child: const Text('Wapas Home'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(
          String n, String label, Color bg, Color numColor, Color labelColor) =>
      Container(
        padding: const EdgeInsets.all(16),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n,
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: numColor)),
            Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: labelColor)),
          ],
        ),
      );
}

class _Dot extends StatelessWidget {
  const _Dot(
      {this.top,
      this.left,
      this.right,
      required this.size,
      required this.color,
      this.square = false});
  final double? top, left, right;
  final double size;
  final Color color;
  final bool square;

  @override
  Widget build(BuildContext context) => Positioned(
        top: top,
        left: left,
        right: right,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: square ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: square ? BorderRadius.circular(3) : null,
          ),
        ),
      );
}
