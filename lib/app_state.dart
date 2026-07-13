import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Contact {
  Contact({required this.name, required this.phone});

  final String name;
  final String phone;
}

enum ReminderStatus { pending, acknowledged, missed }

class CareReminder {
  CareReminder({
    required this.id,
    required this.title,
    required this.time,
    this.enabled = true,
    this.status = ReminderStatus.pending,
  });

  final String id;
  String title;
  TimeOfDay time;
  bool enabled;
  ReminderStatus status;
}

enum IncidentType { sos, geofence, missedReminder }

class CareIncident {
  CareIncident({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    required this.time,
    this.acknowledged = false,
  });

  final String id;
  final IncidentType type;
  final String title;
  final String body;
  final DateTime time;
  bool acknowledged;
}

class CareAppState extends ChangeNotifier {
  String? patientName;
  String? patientId;
  double? patientLat;
  double? patientLng;
  DateTime? locationUpdatedAt;

  double? safeZoneLat;
  double? safeZoneLng;
  double safeZoneRadius = 0; // in meters

  bool sosAlerts = true;
  bool geofenceAlerts = true;
  bool missedReminderAlerts = true;
  bool sosActive = false;

  final List<Contact> contacts = [];
  final List<CareReminder> reminders = [];
  final List<CareIncident> incidents = [];

  StreamSubscription? _locationSub;
  StreamSubscription? _incidentSub;
  StreamSubscription? _reminderSub;

  bool get hasPatient => patientId != null && patientId!.trim().isNotEmpty;

  String get patientTitle =>
      (patientName != null && patientName!.isNotEmpty) ? patientName! : (hasPatient ? 'Patient ($patientId)' : 'No patient linked');

  CareAppState() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    patientName = prefs.getString('patientName');
    safeZoneRadius = prefs.getDouble('safeZoneRadius') ?? 0;
    safeZoneLat = prefs.getDouble('safeZoneLat');
    safeZoneLng = prefs.getDouble('safeZoneLng');
    sosAlerts = prefs.getBool('sosAlerts') ?? true;
    geofenceAlerts = prefs.getBool('geofenceAlerts') ?? true;
    missedReminderAlerts = prefs.getBool('missedReminderAlerts') ?? true;
    
    final savedId = prefs.getString('caregiverPatientId');
    if (savedId != null && savedId.isNotEmpty) {
      patientId = savedId;
      _startListeners();
    }
    notifyListeners();
  }

  void savePatient(String name) async {
    patientName = name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('patientName', patientName!);
    notifyListeners();
  }

  Future<void> linkPatientId(String id) async {
    final trimmed = id.trim();
    if (trimmed.isEmpty) return;
    patientId = trimmed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('caregiverPatientId', trimmed);
    _startListeners();
    notifyListeners();
  }

  void _startListeners() {
    _locationSub?.cancel();
    _incidentSub?.cancel();
    _reminderSub?.cancel();

    if (patientId == null) return;

    // 1. Listen to Location
    _locationSub = FirebaseFirestore.instance
        .collection('locations')
        .doc(patientId)
        .snapshots()
        .listen((snapshot) {
      if (!snapshot.exists) return;
      final data = snapshot.data()!;
      patientLat = (data['lat'] as num?)?.toDouble();
      patientLng = (data['lng'] as num?)?.toDouble();
      final ts = data['timestamp'];
      if (ts is Timestamp) {
        locationUpdatedAt = ts.toDate();
      }
      _checkGeofence();
      notifyListeners();
    });

    // 2. Listen to Incidents (SOS from patient)
    _incidentSub = FirebaseFirestore.instance
        .collection('incidents')
        .doc(patientId)
        .collection('log')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen((snapshot) {
      incidents.clear();
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final typeStr = data['type'] as String?;
        final type = typeStr == 'sos' ? IncidentType.sos : IncidentType.geofence;
        final ts = data['timestamp'] as Timestamp?;
        
        incidents.add(CareIncident(
          id: doc.id,
          type: type,
          title: type == IncidentType.sos ? 'SOS Activated' : 'Geofence Breach',
          body: type == IncidentType.sos ? 'Emergency alert triggered by patient.' : 'Patient left the safe zone.',
          time: ts?.toDate() ?? DateTime.now(),
          acknowledged: data['status'] == 'acknowledged',
        ));
        
        if (type == IncidentType.sos && data['status'] != 'acknowledged') {
          sosActive = true;
        }
      }
      notifyListeners();
    });

    // 3. Listen to Reminders
    _reminderSub = FirebaseFirestore.instance
        .collection('reminders')
        .doc(patientId)
        .collection('items')
        .snapshots()
        .listen((snapshot) {
      reminders.clear();
      for (var doc in snapshot.docs) {
        final data = doc.data();
        final timeStr = data['time'] as String? ?? '08:00';
        final parts = timeStr.split(':');
        final time = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 8,
          minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
        );

        reminders.add(CareReminder(
          id: doc.id,
          title: data['title'] ?? data['message'] ?? 'Reminder',
          time: time,
          enabled: data['enabled'] ?? true,
          status: data['acknowledged'] == true ? ReminderStatus.acknowledged : ReminderStatus.pending,
        ));
      }
      notifyListeners();
    });
  }

  void _checkGeofence() {
    if (!geofenceAlerts || patientLat == null || patientLng == null || safeZoneLat == null || safeZoneLng == null || safeZoneRadius <= 0) {
      return;
    }

    final distance = Geolocator.distanceBetween(patientLat!, patientLng!, safeZoneLat!, safeZoneLng!);
    if (distance > safeZoneRadius) {
      // Check if we already have a recent geofence incident to avoid spam
      final hasRecent = incidents.any((i) => 
        i.type == IncidentType.geofence && 
        !i.acknowledged && 
        DateTime.now().difference(i.time).inMinutes < 15
      );
      
      if (!hasRecent) {
        _addIncidentToFirestore(IncidentType.geofence, 'Geofence Breach', '$patientTitle left the configured safe zone.');
      }
    }
  }

  void setSafeZone(double lat, double lng, double radius) async {
    safeZoneLat = lat;
    safeZoneLng = lng;
    safeZoneRadius = radius;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('safeZoneLat', lat);
    await prefs.setDouble('safeZoneLng', lng);
    await prefs.setDouble('safeZoneRadius', radius);
    notifyListeners();
  }

  void setSafeZoneRadius(double value) async {
    safeZoneRadius = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('safeZoneRadius', value);
    notifyListeners();
  }

  void addContact(String name, String phone) {
    if (name.trim().isEmpty || phone.trim().isEmpty) return;
    contacts.add(Contact(name: name.trim(), phone: phone.trim()));
    notifyListeners();
  }

  void removeContact(Contact contact) {
    contacts.remove(contact);
    notifyListeners();
  }

  Future<void> addReminder(String title, TimeOfDay time) async {
    if (!hasPatient || title.trim().isEmpty) return;
    final timeStr = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    await FirebaseFirestore.instance
        .collection('reminders')
        .doc(patientId)
        .collection('items')
        .add({
      'title': title.trim(),
      'time': timeStr,
      'enabled': true,
      'acknowledged': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateReminder(CareReminder reminder, String title, TimeOfDay time) async {
    if (!hasPatient) return;
    final timeStr = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    await FirebaseFirestore.instance
        .collection('reminders')
        .doc(patientId)
        .collection('items')
        .doc(reminder.id)
        .update({
      'title': title.trim(),
      'time': timeStr,
    });
  }

  Future<void> toggleReminder(CareReminder reminder, bool value) async {
    if (!hasPatient) return;
    await FirebaseFirestore.instance
        .collection('reminders')
        .doc(patientId)
        .collection('items')
        .doc(reminder.id)
        .update({'enabled': value});
  }

  Future<void> removeReminder(CareReminder reminder) async {
    if (!hasPatient) return;
    await FirebaseFirestore.instance
        .collection('reminders')
        .doc(patientId)
        .collection('items')
        .doc(reminder.id)
        .delete();
  }

  void acknowledgeReminder(CareReminder reminder) {
    // Usually acknowledged by patient app, but caregiver can do it too
    if (!hasPatient) return;
    FirebaseFirestore.instance
        .collection('reminders')
        .doc(patientId)
        .collection('items')
        .doc(reminder.id)
        .update({'acknowledged': true});
  }

  void toggleSosAlerts(bool value) async {
    sosAlerts = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('sosAlerts', value);
    notifyListeners();
  }

  void toggleGeofenceAlerts(bool value) async {
    geofenceAlerts = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('geofenceAlerts', value);
    notifyListeners();
  }

  void toggleMissedReminderAlerts(bool value) async {
    missedReminderAlerts = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('missedReminderAlerts', value);
    notifyListeners();
  }

  void triggerSos() {
    if (!hasPatient) return;
    _addIncidentToFirestore(IncidentType.sos, 'SOS Activated', 'Emergency alert triggered for $patientTitle.');
  }

  void dismissSos() {
    sosActive = false;
    // We don't necessarily delete the incident from Firestore, just mark it locally as seen/dismissed for UI
    notifyListeners();
  }

  Future<void> acknowledgeIncident(CareIncident incident) async {
    if (!hasPatient) return;
    await FirebaseFirestore.instance
        .collection('incidents')
        .doc(patientId)
        .collection('log')
        .doc(incident.id)
        .update({'status': 'acknowledged'});
  }

  Future<void> _addIncidentToFirestore(IncidentType type, String title, String body) async {
    if (!hasPatient) return;
    await FirebaseFirestore.instance
        .collection('incidents')
        .doc(patientId)
        .collection('log')
        .add({
      'type': type == IncidentType.sos ? 'sos' : 'geofence',
      'title': title,
      'body': body,
      'status': 'requested',
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  void dispose() {
    _locationSub?.cancel();
    _incidentSub?.cancel();
    _reminderSub?.cancel();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<CareAppState> {
  const AppScope({
    required CareAppState super.notifier,
    required super.child,
    super.key,
  });

  static CareAppState watch(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope was not found in the widget tree.');
    return scope!.notifier!;
  }

  static CareAppState read(BuildContext context) {
    final element = context.getElementForInheritedWidgetOfExactType<AppScope>();
    final scope = element?.widget as AppScope?;
    assert(scope != null, 'AppScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
