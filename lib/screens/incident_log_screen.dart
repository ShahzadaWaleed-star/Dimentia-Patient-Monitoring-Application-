import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets/shared_widgets.dart';
import 'sos_alert_screen.dart';

class IncidentLogScreen extends StatelessWidget {
  const IncidentLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.watch(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PatientHeader(
            title: app.patientTitle,
            subtitle: 'Historical Alerts & Logs',
            hasPatient: app.hasPatient,
            alertRed: app.sosActive,
            onEmergencyPressed: () => _triggerSos(context),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                if (app.incidents.isEmpty)
                  ScreenPadding(
                    child: EmptyStateCard(
                      icon: Icons.history,
                      title: 'Clear History',
                      message: 'All SOS alerts and geofence events will be logged here for your review.',
                      actionLabel: 'Refresh Logs',
                      onPressed: () {},
                    ),
                  )
                else ...[
                  ScreenPadding(
                    child: Row(
                      children: [
                        const Text('Recent Activity', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.muted)),
                        const Spacer(),
                        Pill(label: '${app.incidents.length} events', color: AppColors.line),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...app.incidents.map((i) => _IncidentTile(incident: i)),
                ],
                const SizedBox(height: 80),
              ],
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

class _IncidentTile extends StatelessWidget {
  const _IncidentTile({required this.incident});
  final CareIncident incident;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.read(context);
    final isSos = incident.type == IncidentType.sos;
    final color = isSos ? AppColors.red : Colors.orange;

    return ScreenPadding(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SettingsCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(isSos ? Icons.emergency : Icons.location_off, color: color, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      incident.title,
                      style: TextStyle(fontWeight: FontWeight.w800, color: incident.acknowledged ? AppColors.muted : color),
                    ),
                  ),
                  Text(
                    '${incident.time.hour}:${incident.time.minute.toString().padLeft(2, '0')}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                incident.body,
                style: TextStyle(color: AppColors.ink, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!incident.acknowledged)
                    FilledButton.tonal(
                      onPressed: () => app.acknowledgeIncident(incident),
                      style: FilledButton.styleFrom(
                        backgroundColor: color.withValues(alpha: 0.1),
                        foregroundColor: color,
                        minimumSize: const Size(100, 36),
                      ),
                      child: const Text('Acknowledge', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                    )
                  else
                    const Pill(label: 'Reviewed', color: Color(0xFFEAF1FF), textColor: AppColors.muted),
                  const Spacer(),
                  if (incident.type == IncidentType.geofence)
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.map_outlined, size: 16),
                      label: const Text('View Location', style: TextStyle(fontSize: 12)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
