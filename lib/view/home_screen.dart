import 'dart:async';

import 'package:awaz_reminder/models/reminder.dart';
import 'package:awaz_reminder/view/next_reminder_card.dart';
import 'package:awaz_reminder/view/reminder_card.dart';
import 'package:awaz_reminder/viewmodel/add_reminder_viewmodel.dart';
import 'package:awaz_reminder/viewmodel/home_viewmodel.dart';
import 'package:awaz_reminder/viewmodel/ringing_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../repositories/reminder_repository.dart';
import '../services/notification_service.dart';
import '../services/tts_service.dart';
import 'add_reminder_screen.dart';
import 'ringing_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.launchReminderId});
  final int? launchReminderId; // notification se app khuli to

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  StreamSubscription<Reminder>? _sub;
  bool _ringingOpen = false;

  @override
  void initState() {
    super.initState();
    final vm = context.read<HomeViewModel>();
    context.read<NotificationService>().onSelect = (id) {
      final r = vm.findById(id);
      if (r != null) _openRinging(r);
    };
    _sub = vm.onDue.listen(_openRinging);
    vm.init().then((_) {
      final id = widget.launchReminderId;
      final r = id == null ? null : vm.findById(id);
      if (r != null && mounted) _openRinging(r);
    });
  }

  Future<void> _openRinging(Reminder r) async {
    if (_ringingOpen || !mounted) return;
    _ringingOpen = true;
    final repo = context.read<ReminderRepository>();
    final tts = context.read<TtsService>();
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => RingingViewModel(repo, tts, r)..start(),
        child: const RingingScreen(),
      ),
    ));
    _ringingOpen = false;
    if (mounted) context.read<HomeViewModel>().refresh();
  }

  Future<void> _openAdd([Reminder? editing]) async {
    final repo = context.read<ReminderRepository>();
    final tts = context.read<TtsService>();
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => AddReminderViewModel(repo, tts, editing: editing),
        child: const AddReminderScreen(),
      ),
    ));
    if (mounted) context.read<HomeViewModel>().refresh();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(22, top + 16, 22, 24),
                decoration: const BoxDecoration(
                  gradient: AppColors.gradient,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(40)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Assalam o Alaikum',
                                style: TextStyle(
                                    color: Color(0xFFDDD6FE), fontSize: 14)),
                            Text(vm.userName,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                        CircleAvatar(
                          radius: 23,
                          backgroundColor: AppColors.amber,
                          child: Text(vm.userName[0],
                              style: const TextStyle(
                                  color: AppColors.navy,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    NextReminderCard(
                        reminder: vm.nextReminder, countdown: vm.countdown),
                  ],
                ),
              ),
              Expanded(
                child: vm.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Aap ke reminders',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.navy)),
                              Text('Sab dekhein',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.violet)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          if (vm.reminders.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 40),
                              child: Center(
                                  child: Text('Abhi koi reminder nahi.',
                                      style: TextStyle(color: AppColors.grey))),
                            ),
                          for (var i = 0; i < vm.reminders.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Dismissible(
                                key: ValueKey(vm.reminders[i].id),
                                direction: DismissDirection.endToStart,
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 24),
                                  decoration: BoxDecoration(
                                      color: AppColors.rose,
                                      borderRadius: BorderRadius.circular(22)),
                                  child: const Icon(Icons.delete_rounded,
                                      color: Colors.white),
                                ),
                                onDismissed: (_) => vm.delete(vm.reminders[i]),
                                child: ReminderCard(
                                  reminder: vm.reminders[i],
                                  color: AppColors.cardColors[
                                      i % AppColors.cardColors.length],
                                  onTap: () => _openAdd(vm.reminders[i]),
                                  onToggle: () => vm.toggle(vm.reminders[i]),
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 24,
            child: _BottomBar(onAdd: _openAdd),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    const off = Color(0xFFA78BFA);
    return Container(
      height: 68,
      decoration: BoxDecoration(
          color: AppColors.navy, borderRadius: BorderRadius.circular(34)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const Icon(Icons.home_rounded, color: Colors.white),
          const Icon(Icons.calendar_month_rounded, color: off),
          Transform.translate(
            offset: const Offset(0, -18),
            child: Semantics(
              button: true,
              label: 'Naya reminder',
              child: GestureDetector(
                onTap: onAdd,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.amber,
                    border: Border.all(color: AppColors.bg, width: 4),
                  ),
                  child: const Icon(Icons.add_rounded,
                      size: 32, color: AppColors.navy),
                ),
              ),
            ),
          ),
          const Icon(Icons.notifications_rounded, color: off),
          const Icon(Icons.settings_rounded, color: off),
        ],
      ),
    );
  }
}
