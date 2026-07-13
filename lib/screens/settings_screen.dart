import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets/shared_widgets.dart';
import 'sos_alert_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.watch(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          CompactTitleHeader(
            title: 'Settings',
            hasPatient: app.hasPatient,
            onEmergencyPressed: () => _triggerSos(context),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                const _SettingsSectionHeader(title: 'Patient Connection'),
                _PatientLinkCard(app: app),
                const SizedBox(height: 24),
                const _SettingsSectionHeader(title: 'Alert Preferences'),
                _NotificationsCard(app: app),
                const SizedBox(height: 24),
                const _SettingsSectionHeader(title: 'Safe Zone'),
                _SafeZoneSettingsCard(app: app),
                const SizedBox(height: 24),
                const _SettingsSectionHeader(title: 'Emergency Contacts'),
                _FamilyContactsCard(app: app),
                const SizedBox(height: 40),
                Center(
                  child: Text(
                    'MemorAid Caregiver v1.0.0',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 20),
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

class _SettingsSectionHeader extends StatelessWidget {
  const _SettingsSectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.muted)),
    );
  }
}

class _PatientLinkCard extends StatefulWidget {
  const _PatientLinkCard({required this.app});
  final CareAppState app;

  @override
  State<_PatientLinkCard> createState() => _PatientLinkCardState();
}

class _PatientLinkCardState extends State<_PatientLinkCard> {
  late final TextEditingController _idController;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _idController = TextEditingController(text: widget.app.patientId ?? '');
    _nameController = TextEditingController(text: widget.app.patientName ?? '');
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenPadding(
      child: SettingsCard(
        child: Column(
          children: [
            TextField(
              controller: _idController,
              decoration: const InputDecoration(
                labelText: 'Patient ID',
                prefixIcon: Icon(Icons.link),
                hintText: 'Enter unique patient ID',
              ),
              onSubmitted: (val) => widget.app.linkPatientId(val),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Patient Display Name',
                prefixIcon: Icon(Icons.person_outline),
              ),
              onSubmitted: (val) => widget.app.savePatient(val),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  widget.app.linkPatientId(_idController.text);
                  widget.app.savePatient(_nameController.text);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Connection updated')));
                },
                child: const Text('Update Connection'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationsCard extends StatelessWidget {
  const _NotificationsCard({required this.app});
  final CareAppState app;

  @override
  Widget build(BuildContext context) {
    return ScreenPadding(
      child: SettingsCard(
        child: Column(
          children: [
            NotificationRow(
              icon: Icons.emergency,
              iconColor: AppColors.red,
              iconBg: const Color(0xFFFFD8D8),
              title: 'SOS Alerts',
              subtitle: 'High priority emergencies',
              enabled: app.sosAlerts,
              onChanged: app.toggleSosAlerts,
            ),
            NotificationRow(
              icon: Icons.pin_drop_outlined,
              iconColor: AppColors.blue,
              iconBg: const Color(0xFFDCE8FF),
              title: 'Geofence Alerts',
              subtitle: 'Patient leaves safe zone',
              enabled: app.geofenceAlerts,
              onChanged: app.toggleGeofenceAlerts,
            ),
            NotificationRow(
              icon: Icons.event_busy_outlined,
              iconColor: AppColors.muted,
              iconBg: const Color(0xFFE1E4EA),
              title: 'Missed Reminders',
              subtitle: 'Track daily activity',
              enabled: app.missedReminderAlerts,
              onChanged: app.toggleMissedReminderAlerts,
            ),
          ],
        ),
      ),
    );
  }
}

class _SafeZoneSettingsCard extends StatelessWidget {
  const _SafeZoneSettingsCard({required this.app});
  final CareAppState app;

  @override
  Widget build(BuildContext context) {
    return ScreenPadding(
      child: SettingsCard(
        child: Column(
          children: [
            Row(
              children: [
                const Text('Active Radius', style: TextStyle(fontWeight: FontWeight.w600)),
                const Spacer(),
                Text('${app.safeZoneRadius.round()} m', style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800)),
              ],
            ),
            Slider(
              value: app.safeZoneRadius,
              min: 0,
              max: 1000,
              divisions: 20,
              onChanged: app.setSafeZoneRadius,
            ),
            const SizedBox(height: 8),
            const Text(
              'Use the Map screen to set the safe zone center point.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyContactsCard extends StatelessWidget {
  const _FamilyContactsCard({required this.app});
  final CareAppState app;

  @override
  Widget build(BuildContext context) {
    return ScreenPadding(
      child: SettingsCard(
        child: Column(
          children: [
            if (app.contacts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text('No emergency contacts added.', style: TextStyle(color: AppColors.muted, fontSize: 13)),
              )
            else
              ...app.contacts.map((c) => _ContactTile(contact: c, onDelete: () => app.removeContact(c))),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _showContactDialog(context, app),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Contact'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 44)),
            ),
          ],
        ),
      ),
    );
  }

  void _showContactDialog(BuildContext context, CareAppState app) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Contact'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone'), keyboardType: TextInputType.phone),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              app.addContact(nameController.text, phoneController.text);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({required this.contact, required this.onDelete});
  final Contact contact;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.blue.withValues(alpha: 0.1),
            child: Text(contact.name[0].toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.blue)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(contact.phone, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
          IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline, color: AppColors.red, size: 20)),
        ],
      ),
    );
  }
}
