import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/shared_widgets.dart';

class SosAlertScreen extends StatelessWidget {
  const SosAlertScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.watch(context);
    final contact = app.contacts.isEmpty ? null : app.contacts.first;

    return Scaffold(
      backgroundColor: AppColors.sos,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 48,
                backgroundColor: Color(0x33FFFFFF),
                child: Icon(Icons.emergency, color: Colors.white, size: 54),
              ),
              const SizedBox(height: 24),
              const Text(
                'EMERGENCY - SOS\nACTIVATED',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0x30FFFFFF),
                  shape: BoxShape.circle,
                ),
                child: PatientAvatar(size: 140, showPerson: app.hasPatient),
              ),
              const SizedBox(height: 16),
              Text(
                app.patientTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0x55A12D14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 5,
                      backgroundColor: app.hasPatient ? const Color(0xFF54E27A) : Colors.white70,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      app.hasPatient ? 'ACTIVE PROFILE' : 'AWAITING PROFILE',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0x88FFFFFF)),
                ),
                clipBehavior: Clip.antiAlias,
                child: FauxMap(
                  showCircle: app.safeZoneRadius > 0,
                  showMarker: app.hasPatient,
                  muted: true,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                app.sosActive ? 'Triggered just now' : 'SOS dismissed',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 64,
                child: FilledButton.icon(
                  onPressed: () {
                    final message = contact == null
                        ? 'Add an emergency contact in Settings first'
                        : 'Calling ${contact.name} at ${contact.phone}';
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.sos,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.call_outlined, size: 28),
                  label: Text(
                    contact == null ? 'ADD EMERGENCY CONTACT' : 'CALL ${contact.name.toUpperCase()}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextButton(
                onPressed: () {
                  app.dismissSos();
                  Navigator.of(context).maybePop();
                },
                child: const Text(
                  'DISMISS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
