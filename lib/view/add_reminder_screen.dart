import 'package:awaz_reminder/view/common.dart';
import 'package:awaz_reminder/viewmodel/add_reminder_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';

class AddReminderScreen extends StatefulWidget {
  const AddReminderScreen({super.key});

  @override
  State<AddReminderScreen> createState() => _AddReminderScreenState();
}

class _AddReminderScreenState extends State<AddReminderScreen> {
  late final TextEditingController _title;
  late final TextEditingController _message;

  @override
  void initState() {
    super.initState();
    final vm = context.read<AddReminderViewModel>();
    _title = TextEditingController(text: vm.title);
    _message = TextEditingController(text: vm.message);
  }

  @override
  void dispose() {
    context.read<AddReminderViewModel>().stopPreview();
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _pickTime(AddReminderViewModel vm) async {
    final t = await showTimePicker(context: context, initialTime: vm.time);
    if (t != null) vm.setTime(t);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AddReminderViewModel>();
    final top = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.deepViolet,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.gradient),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(22, top + 12, 22, 20),
              child: Row(
                children: [
                  IconButton.filled(
                    style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(.18)),
                    tooltip: 'Wapas',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Text(vm.isEditing ? 'Reminder Edit' : 'Naya Reminder',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                  children: [
                    TextField(
                      controller: _title,
                      onChanged: (v) {
                        vm.setTitle(v);
                        if (!vm.messageEdited) _message.text = vm.message;
                      },
                      style: const TextStyle(
                          fontWeight: FontWeight.w700, color: AppColors.navy),
                      decoration: _dec('Reminder ka naam (jaise: Class)'),
                    ),
                    const SizedBox(height: 14),
                    _timeCard(vm),
                    const SizedBox(height: 14),
                    _daysCard(vm),
                    const SizedBox(height: 14),
                    const Text('App kya bolegi? (text likhein)',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _message,
                      maxLines: 3,
                      onChanged: vm.setMessage,
                      decoration: _dec(
                          'Awais, aap ki class ka time ho chuka hai.',
                          borderColor: AppColors.violet),
                    ),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, children: [
                      _pill('Urdu', vm.language == 'ur-PK',
                          () => vm.setLanguage('ur-PK')),
                      _pill('English', vm.language == 'en-US',
                          () => vm.setLanguage('en-US')),
                    ]),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: vm.preview,
                      icon: const Icon(Icons.volume_up_rounded),
                      label: const Text('Awaz sun kar dekhein'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AppColors.violet,
                        backgroundColor: Colors.white,
                        side:
                            const BorderSide(color: AppColors.violet, width: 2),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                    ),
                    if (vm.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(vm.error!,
                            style: const TextStyle(
                                color: AppColors.rose,
                                fontWeight: FontWeight.w700)),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () async {
                        if (await vm.save() && context.mounted)
                          Navigator.pop(context);
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        backgroundColor: AppColors.amber,
                        foregroundColor: AppColors.navy,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18)),
                        textStyle: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 17),
                      ),
                      child: const Text('Reminder Save Karein'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timeCard(AddReminderViewModel vm) {
    Widget box(String t) => GestureDetector(
          onTap: () => _pickTime(vm),
          child: Container(
            width: 72,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: AppColors.chip, borderRadius: BorderRadius.circular(18)),
            child: Text(t,
                style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF4C1D95))),
          ),
        );

    Widget ampm(String t, bool on) => GestureDetector(
          onTap: () => vm.setPm(t == 'PM'),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            margin: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
                color: on ? AppColors.violet : AppColors.chip,
                borderRadius: BorderRadius.circular(12)),
            child: Text(t,
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: on ? Colors.white : const Color(0xFF4C1D95))),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          box(vm.hour12.toString().padLeft(2, '0')),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Text(':',
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: AppColors.violet)),
          ),
          box(vm.time.minute.toString().padLeft(2, '0')),
          const SizedBox(width: 10),
          Column(children: [ampm('AM', !vm.isPm), ampm('PM', vm.isPm)]),
        ],
      ),
    );
  }

  Widget _daysCard(AddReminderViewModel vm) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kin dinon mein bajna hai?',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy)),
          const SizedBox(height: 10),
          WeekdaySelector(days: vm.days, onToggle: vm.toggleDay),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            _chip('Roz', vm.activePreset == 0, () => vm.applyPreset(0)),
            _chip('Mon se Fri', vm.activePreset == 1, () => vm.applyPreset(1)),
            _chip('Weekend', vm.activePreset == 2, () => vm.applyPreset(2)),
          ]),
        ],
      ),
    );
  }

  Widget _chip(String t, bool on, VoidCallback f) => GestureDetector(
        onTap: f,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
              color: on ? AppColors.amber : const Color(0xFFEDE9FE),
              borderRadius: BorderRadius.circular(18)),
          child: Text(t,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: on ? AppColors.navy : const Color(0xFF4C1D95))),
        ),
      );

  Widget _pill(String t, bool on, VoidCallback f) => GestureDetector(
        onTap: f,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
              color: on ? AppColors.violet : Colors.white,
              borderRadius: BorderRadius.circular(20)),
          child: Text(t,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: on ? Colors.white : AppColors.navy)),
        ),
      );

  InputDecoration _dec(String hint, {Color borderColor = AppColors.border}) =>
      InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: borderColor, width: 2)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: AppColors.violet, width: 2)),
      );
}
