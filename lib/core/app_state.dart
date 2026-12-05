import 'dart:async';
import 'package:flutter/foundation.dart';
import 'location_service.dart';
import 'models.dart';

/// Single app-wide state object (ChangeNotifier). Screens rebuild with
/// ListenableBuilder(listenable: appState, ...).
///
/// PROTOTYPE: data lives in memory ("demo mode"). Every method below is the
/// seam where a Supabase call goes later (see README, "Wiring Supabase").
final appState = AppState();

class AppState extends ChangeNotifier {
  Role role = Role.individual;
  bool signedIn = false;
  String pseudonym = 'Guest';
  Professional? currentProfessional;
  DateTime? lastCheckIn;
  final settings = SafetySettings();

  int _id = 100;
  String _nextId() => '${_id++}';

  // ---------- seed (synthetic) data ----------
  final services = <SupportService>[
    const SupportService(
      id: 's1', orgName: 'Demo Legal Aid Center', category: ServiceCategory.legal,
      title: 'Free legal consultation',
      description: 'Advice on protection orders, family law and reporting.',
      location: 'Addis Ababa (also by phone)', availability: 'Mon-Fri 9:00-17:00',
      languages: ['Amharic', 'English'], eligibility: 'Open to all women',
      contactPreferences: 'In-app message or call', requiresIdentity: false),
    const SupportService(
      id: 's2', orgName: 'Demo Women\'s Health Clinic', category: ServiceCategory.health,
      title: 'Post-incident medical care',
      description: 'Confidential examination, treatment and documentation.',
      location: 'Addis Ababa, Bole', availability: 'Daily 8:00-20:00',
      languages: ['Amharic', 'English', 'Oromo'], eligibility: 'Open to all women',
      contactPreferences: 'In-app message', requiresIdentity: true),
    const SupportService(
      id: 's3', orgName: 'Demo Counseling Circle', category: ServiceCategory.counseling,
      title: 'Trauma counseling',
      description: 'One-to-one counseling with trained professionals.',
      location: 'Online', availability: 'Mon-Sat 10:00-18:00',
      languages: ['Amharic', 'English'], eligibility: 'Adults 18+',
      contactPreferences: 'In-app message only', requiresIdentity: false),
    const SupportService(
      id: 's4', orgName: 'Demo Safe House', category: ServiceCategory.shelter,
      title: 'Emergency shelter',
      description: 'Short-term protected accommodation.',
      location: 'Undisclosed (shared after assessment)', availability: '24/7 intake',
      languages: ['Amharic'], eligibility: 'Women and children at risk',
      contactPreferences: 'Phone callback', requiresIdentity: true),
    const SupportService(
      id: 's5', orgName: 'Demo Support Hotline', category: ServiceCategory.general,
      title: 'Information and referral',
      description: 'Learn what options exist before deciding anything.',
      location: 'Phone and in-app', availability: '24/7',
      languages: ['Amharic', 'English'], eligibility: 'Anyone',
      contactPreferences: 'In-app message', requiresIdentity: false),
  ];

  final organizations = <Organization>[
    Organization('o1', 'Demo Legal Aid Center', 'verified'),
    Organization('o2', 'New Hope Women\'s Group', 'pending'),
    Organization('o3', 'Community Care Network', 'pending'),
  ];

  final professionals = <Professional>[
    Professional('p1', 'Hana', 'Counselor'),
    Professional('p2', 'Mulu', 'Legal advisor'),
    Professional('p3', 'Selam', 'Nurse'),
  ];

  final referrals = <Referral>[];
  final _messages = <String, List<ChatMessage>>{};
  final contacts = <TrustedContact>[];
  final alerts = <EmergencyAlert>[];
  final reports = <IncidentReport>[];
  final auditLog = <String>[];
  final adminCategories = <String>[
    'Legal', 'Healthcare', 'Counseling', 'Shelter', 'General support'
  ];

  Timer? _countdown;

  void _audit(String what) {
    final t = DateTime.now().toIso8601String().substring(11, 19);
    auditLog.insert(0, '$t  $what');
  }

  // ---------- session ----------
  void signIn(Role r, String name) {
    role = r;
    signedIn = true;
    pseudonym = name.trim().isEmpty ? 'Anonymous' : name.trim();
    currentProfessional = r == Role.professional ? professionals.first : null;
    _audit('Sign in as ${r.name}');
    notifyListeners();
  }

  void signOut() {
    signedIn = false;
    role = Role.individual;
    pseudonym = 'Guest';
    notifyListeners();
  }

  // ---------- referrals ----------
  Referral submitReferral(
      SupportService s, List<String> fields, String note) {
    final r = Referral(
      id: _nextId(), serviceId: s.id, serviceTitle: s.title,
      orgName: s.orgName, createdAt: DateTime.now(),
      disclosedFields: fields, note: note,
    );
    referrals.insert(0, r);
    _audit('Referral ${r.id} submitted (${fields.isEmpty ? "anonymous" : "shared: ${fields.join(", ")}"})');
    notifyListeners();
    return r;
  }

  void withdraw(Referral r) {
    r.status = ReferralStatus.withdrawn;
    _audit('Referral ${r.id} withdrawn by individual');
    notifyListeners();
  }

  void assign(Referral r, Professional p) {
    r.assignedProfessional = p.name;
    _audit('Referral ${r.id} assigned to ${p.name}');
    notifyListeners();
  }

  void acknowledge(Referral r) {
    r.status = ReferralStatus.acknowledged;
    messagesFor(r.id).add(ChatMessage(Role.professional,
        'Hello, I\'m ${r.assignedProfessional ?? "a professional"} from ${r.orgName}. How can I help?'));
    _audit('Referral ${r.id} acknowledged');
    notifyListeners();
  }

  void setStatus(Referral r, ReferralStatus s) {
    r.status = s;
    _audit('Referral ${r.id} status -> ${s.label}');
    notifyListeners();
  }

  List<Referral> get assignedToMe => referrals
      .where((r) => r.assignedProfessional == currentProfessional?.name)
      .toList();

  // ---------- messaging ----------
  List<ChatMessage> messagesFor(String referralId) =>
      _messages.putIfAbsent(referralId, () => []);

  void sendMessage(String referralId, String text) {
    if (text.trim().isEmpty) return;
    messagesFor(referralId).add(ChatMessage(role, text.trim()));
    notifyListeners();
  }

  void reportConduct(Referral r, String description) {
    reports.insert(0,
        IncidentReport(r.id, r.assignedProfessional ?? 'unknown', description));
    _audit('Conduct report filed for referral ${r.id}');
    notifyListeners();
  }

  // ---------- trusted contacts ----------
  void addContact(String name, String phone) {
    contacts.add(TrustedContact(_nextId(), name, phone));
    notifyListeners();
  }

  void removeContact(TrustedContact c) {
    contacts.remove(c);
    notifyListeners();
  }

  // ---------- emergency ----------
  EmergencyAlert? get activeAlert {
    for (final a in alerts) {
      if (a.isActive) return a;
    }
    return null;
  }

  /// Creates an alert. Duplicate protection: if one is already active, that
  /// one is returned and nothing new is created.
  Future<EmergencyAlert> triggerSos({String source = 'In-app'}) async {
    final existing = activeAlert;
    if (existing != null) return existing;

    LocationFix? fix;
    if (settings.shareLocationInSos) fix = await getLocationFix();

    final alert = EmergencyAlert(
      id: _nextId(), createdAt: DateTime.now(), source: source,
      recipients: [
        for (final c in contacts) AlertRecipient(c, DeliveryStatus.pending)
      ],
      locationShared: fix != null, lat: fix?.lat, lng: fix?.lng,
      locationAt: fix?.at, secondsLeft: settings.responseSeconds,
    );
    alerts.insert(0, alert);
    _audit('SOS ${alert.id} created via $source');
    notifyListeners();

    // Simulated delivery. Real version: Edge Function `send-sos` + SMS gateway.
    Future.delayed(const Duration(seconds: 1), () {
      for (final r in alert.recipients) {
        r.status = r.contact.phone.replaceAll(RegExp(r'\D'), '').length < 7
            ? DeliveryStatus.failed
            : DeliveryStatus.sent;
      }
      notifyListeners();
    });

    _countdown?.cancel();
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!alert.isActive) {
        t.cancel();
        return;
      }
      alert.secondsLeft--;
      if (alert.secondsLeft <= 0) {
        t.cancel();
        _evaluateEscalation(alert);
      }
      notifyListeners();
    });
    return alert;
  }

  void _evaluateEscalation(EmergencyAlert a) {
    if (a.anyAcknowledged) {
      a.escalation = EscalationStatus.acknowledgedByContact;
    } else if (settings.escalationEnabled) {
      a.escalation = EscalationStatus.simulatedSubmitted;
      _audit('SOS ${a.id} escalation SIMULATED');
    } else {
      a.escalation = EscalationStatus.notAuthorized;
    }
  }

  void cancelAlert(EmergencyAlert a) {
    a.status = 'cancelled';
    _countdown?.cancel();
    _audit('SOS ${a.id} cancelled by user');
    notifyListeners();
  }

  /// Demo helper: pretend a trusted contact tapped "I got it".
  void simulateAcknowledgement(EmergencyAlert a) {
    for (final r in a.recipients) {
      if (r.status == DeliveryStatus.sent) {
        r.status = DeliveryStatus.acknowledged;
        break;
      }
    }
    if (a.secondsLeft > 0 && a.anyAcknowledged) {
      a.escalation = EscalationStatus.acknowledgedByContact;
      _countdown?.cancel();
    }
    notifyListeners();
  }

  void checkIn() {
    lastCheckIn = DateTime.now();
    _audit('Safe check-in recorded');
    notifyListeners();
  }

  // ---------- admin ----------
  void setOrgStatus(Organization o, String status) {
    o.status = status;
    _audit('Organization ${o.name} -> $status');
    notifyListeners();
  }

  void addProfessional(String name, String specialty) {
    professionals.add(Professional(_nextId(), name, specialty));
    notifyListeners();
  }

  void toggleProfessional(Professional p) {
    p.active = !p.active;
    notifyListeners();
  }

  void toggleAvailability(Professional p) {
    p.available = !p.available;
    notifyListeners();
  }

  /// For settings screens that mutate [settings] directly.
  void refresh() => notifyListeners();

  void deleteMyData() {
    referrals.clear();
    _messages.clear();
    contacts.clear();
    alerts.clear();
    lastCheckIn = null;
    _audit('User deleted own demo data');
    notifyListeners();
  }
}
