import 'package:flutter/material.dart';
import '../app_state.dart';
import '../widgets/shared_widgets.dart';
import 'sos_alert_screen.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.watch(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          PatientHeader(
            title: app.patientTitle,
            subtitle: app.locationUpdatedAt != null 
                ? 'Last updated ${_formatTime(app.locationUpdatedAt!)}' 
                : 'Waiting for location...',
            hasPatient: app.hasPatient,
            alertRed: app.sosActive,
            onEmergencyPressed: () => _triggerSos(context),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: FauxMap(
                    showCircle: app.safeZoneRadius > 0,
                    showMarker: app.hasPatient,
                  ),
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Column(
                    children: [
                      _MapActionButton(
                        icon: Icons.my_location,
                        onPressed: () {},
                        tooltip: 'Center on Patient',
                      ),
                      const SizedBox(height: 8),
                      _MapActionButton(
                        icon: Icons.security,
                        onPressed: () => _showSafeZoneDialog(context, app),
                        tooltip: 'Safe Zone Settings',
                        active: app.safeZoneRadius > 0,
                      ),
                    ],
                  ),
                ),
                if (app.hasPatient)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: _MapStatusCard(app: app),
                  ),
                if (!app.hasPatient)
                  Center(
                    child: ScreenPadding(
                      child: EmptyStateCard(
                        icon: Icons.person_add_alt_1,
                        title: 'No Patient Linked',
                        message: 'To see live location, link a patient profile in Settings.',
                        actionLabel: 'Go to Settings',
                        onPressed: () => DefaultTabController.of(context).animateTo(4),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $ampm';
  }

  void _triggerSos(BuildContext context) {
    AppScope.read(context).triggerSos();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SosAlertScreen()));
  }

  void _showSafeZoneDialog(BuildContext context, CareAppState app) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Safe Zone Radius', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              const Text('Patient will trigger an alert if they leave this area.', style: TextStyle(color: AppColors.muted, fontSize: 13)),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Text('Radius', style: TextStyle(fontWeight: FontWeight.w600)),
                  const Spacer(),
                  Text('${app.safeZoneRadius.round()} meters', style: const TextStyle(color: AppColors.blue, fontWeight: FontWeight.w800)),
                ],
              ),
              Slider(
                value: app.safeZoneRadius,
                min: 0,
                max: 1000,
                divisions: 10,
                onChanged: (val) {
                  setState(() => app.setSafeZoneRadius(val));
                },
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    // Set current patient location as safe zone center if not set
                    if (app.patientLat != null && app.patientLng != null) {
                      app.setSafeZone(app.patientLat!, app.patientLng!, app.safeZoneRadius);
                    }
                    Navigator.pop(context);
                  },
                  child: const Text('Save Settings'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapActionButton extends StatelessWidget {
  const _MapActionButton({required this.icon, required this.onPressed, required this.tooltip, this.active = false});
  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.small(
      heroTag: null,
      onPressed: onPressed,
      tooltip: tooltip,
      backgroundColor: active ? AppColors.blue : Colors.white,
      foregroundColor: active ? Colors.white : AppColors.ink,
      child: Icon(icon, size: 20),
    );
  }
}

class _MapStatusCard extends StatelessWidget {
  const _MapStatusCard({required this.app});
  final CareAppState app;

  @override
  Widget build(BuildContext context) {
    final hasContact = app.contacts.isNotEmpty;

    return SettingsCard(
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFFEAF1FF),
                child: Icon(Icons.location_on, color: AppColors.blue, size: 16),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Current Location', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                    Text('Near 123 Maple Street', style: TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              if (hasContact)
                IconButton.filled(
                  onPressed: () {},
                  icon: const Icon(Icons.call, size: 18),
                  style: IconButton.styleFrom(backgroundColor: AppColors.success),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
