import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets/shared_widgets.dart';
import 'sos_alert_screen.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.watch(context);
    final pendingReminders = app.reminders.where((r) => r.status == ReminderStatus.pending && r.enabled).toList();
    final recentIncidents = app.incidents.where((i) => !i.acknowledged).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: PatientHeader(
              title: app.patientTitle,
              subtitle: app.hasPatient ? 'Live Tracking Active' : 'No patient profile',
              hasPatient: app.hasPatient,
              alertRed: app.sosActive,
              onEmergencyPressed: () => _triggerSos(context),
            ),
          ),
          SliverToBoxAdapter(
            child: ScreenPadding(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  const Text('Patient Status', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  _StatusGrid(app: app),
                  const SizedBox(height: 24),
                  if (pendingReminders.isNotEmpty) ...[
                    const Text('Next Reminders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    ...pendingReminders.take(2).map((r) => _ReminderQuickTile(reminder: r)),
                    const SizedBox(height: 16),
                  ],
                  if (recentIncidents.isNotEmpty) ...[
                    const Text('Active Alerts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    ...recentIncidents.take(2).map((i) => _IncidentQuickTile(incident: i)),
                    const SizedBox(height: 16),
                  ],
                  if (!app.hasPatient)
                    EmptyStateCard(
                      icon: Icons.person_add_outlined,
                      title: 'Link a Patient',
                      message: 'Enter your patient\'s unique ID to start tracking their location and care.',
                      actionLabel: 'Link Now',
                      onPressed: () => DefaultTabController.of(context).animateTo(4), // Settings
                    ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _triggerSos(BuildContext context) {
    AppScope.read(context).triggerSos();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SosAlertScreen()));
  }
}

class _StatusGrid extends StatelessWidget {
  const _StatusGrid({required this.app});
  final CareAppState app;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatusCard(
            icon: Icons.location_on,
            label: 'Location',
            value: app.locationUpdatedAt != null ? 'Near Home' : 'Unknown',
            color: AppColors.blue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusCard(
            icon: Icons.battery_charging_full,
            label: 'Safe Zone',
            value: app.safeZoneRadius > 0 ? 'Inside' : 'Not set',
            color: AppColors.success,
          ),
        ),
      ],
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _ReminderQuickTile extends StatelessWidget {
  const _ReminderQuickTile({required this.reminder});
  final CareReminder reminder;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SettingsCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.access_time, size: 18, color: AppColors.blue),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(reminder.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(reminder.time.format(context), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncidentQuickTile extends StatelessWidget {
  const _IncidentQuickTile({required this.incident});
  final CareIncident incident;

  @override
  Widget build(BuildContext context) {
    final color = incident.type == IncidentType.sos ? AppColors.red : Colors.orange;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SettingsCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, size: 18, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(incident.title, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
                  Text(incident.body, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
