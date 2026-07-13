import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets/shared_widgets.dart';
import 'sos_alert_screen.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.watch(context);
    final pending = app.reminders.where((r) => r.status == ReminderStatus.pending).toList();
    final done = app.reminders.where((r) => r.status == ReminderStatus.acknowledged).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PatientHeader(
            title: app.patientTitle,
            subtitle: 'Daily Care Schedule',
            hasPatient: app.hasPatient,
            alertRed: app.sosActive,
            onEmergencyPressed: () => _triggerSos(context),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                ScreenPadding(
                  child: CareSummaryStrip(
                    items: [
                      SummaryItem('${pending.length}', 'Pending', const Color(0xFFEDEEF1), AppColors.ink),
                      SummaryItem('${done.length}', 'Completed', const Color(0xFFDDF8E9), const Color(0xFF087847)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (app.reminders.isEmpty)
                  ScreenPadding(
                    child: EmptyStateCard(
                      icon: Icons.alarm_add_outlined,
                      title: 'No Reminders',
                      message: 'Add medication, meals, or activity reminders for your patient.',
                      actionLabel: 'Add First Reminder',
                      onPressed: () => _showReminderDialog(context),
                    ),
                  )
                else ...[
                  if (pending.isNotEmpty) ...[
                    const _SectionHeader(title: 'Pending Reminders'),
                    ...pending.map((r) => _ReminderTile(reminder: r)),
                  ],
                  if (done.isNotEmpty) ...[
                    const _SectionHeader(title: 'Recently Completed'),
                    ...done.map((r) => _ReminderTile(reminder: r)),
                  ],
                ],
                const SizedBox(height: 80),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReminderDialog(context),
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  void _triggerSos(BuildContext context) {
    AppScope.read(context).triggerSos();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SosAlertScreen()));
  }

  Future<void> _showReminderDialog(BuildContext context, {CareReminder? reminder}) async {
    final app = AppScope.read(context);
    final titleController = TextEditingController(text: reminder?.title ?? '');
    var selectedTime = reminder?.time ?? TimeOfDay.now();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reminder == null ? 'New Reminder' : 'Edit Reminder', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            TextField(
              controller: titleController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Reminder Title',
                hintText: 'e.g., Afternoon Medicine',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.access_time),
              title: const Text('Reminder Time'),
              subtitle: Text(selectedTime.format(context)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final picked = await showTimePicker(context: context, initialTime: selectedTime);
                if (picked != null) selectedTime = picked;
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (reminder != null)
                  TextButton(
                    onPressed: () {
                      app.removeReminder(reminder);
                      Navigator.pop(context);
                    },
                    child: const Text('Delete', style: TextStyle(color: AppColors.red)),
                  ),
                const Spacer(),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) return;
                    if (reminder == null) {
                      app.addReminder(titleController.text, selectedTime);
                    } else {
                      app.updateReminder(reminder, titleController.text, selectedTime);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Save Reminder'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.muted)),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({required this.reminder});
  final CareReminder reminder;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.read(context);
    final isDone = reminder.status == ReminderStatus.acknowledged;

    return ScreenPadding(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SettingsCard(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isDone ? AppColors.success.withValues(alpha: 0.1) : AppColors.blue.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDone ? Icons.check : Icons.notifications_none,
                  color: isDone ? AppColors.success : AppColors.blue,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                        color: isDone ? AppColors.muted : AppColors.ink,
                      ),
                    ),
                    Text(reminder.time.format(context), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ],
                ),
              ),
              if (!isDone)
                IconButton(
                  onPressed: () => app.acknowledgeReminder(reminder),
                  icon: const Icon(Icons.check_circle_outline, color: AppColors.muted),
                ),
              IconButton(
                onPressed: () {}, // Edit logic could go here or long press
                icon: const Icon(Icons.more_vert, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
