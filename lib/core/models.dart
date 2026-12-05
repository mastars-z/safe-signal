// Plain data classes. Kept free of Flutter imports so they are easy to test
// and later map 1:1 onto the Supabase tables.

enum Role { individual, organization, professional, admin }

enum ServiceCategory { legal, health, counseling, shelter, general }

extension CategoryLabel on ServiceCategory {
  String get label => switch (this) {
        ServiceCategory.legal => 'Legal',
        ServiceCategory.health => 'Healthcare',
        ServiceCategory.counseling => 'Counseling',
        ServiceCategory.shelter => 'Shelter',
        ServiceCategory.general => 'General support',
      };
}

enum ReferralStatus {
  submitted,
  acknowledged,
  inProgress,
  completed,
  referredElsewhere,
  withdrawn,
  unableToContact,
}

extension ReferralStatusLabel on ReferralStatus {
  String get label => switch (this) {
        ReferralStatus.submitted => 'Submitted',
        ReferralStatus.acknowledged => 'Acknowledged',
        ReferralStatus.inProgress => 'In progress',
        ReferralStatus.completed => 'Completed',
        ReferralStatus.referredElsewhere => 'Referred elsewhere',
        ReferralStatus.withdrawn => 'Withdrawn',
        ReferralStatus.unableToContact => 'Unable to contact',
      };
}

class SupportService {
  final String id;
  final String orgName;
  final ServiceCategory category;
  final String title;
  final String description;
  final String location;
  final String availability;
  final List<String> languages;
  final String eligibility;
  final String contactPreferences;
  final bool verified;
  final bool requiresIdentity;

  const SupportService({
    required this.id,
    required this.orgName,
    required this.category,
    required this.title,
    required this.description,
    required this.location,
    required this.availability,
    required this.languages,
    required this.eligibility,
    required this.contactPreferences,
    this.verified = true,
    this.requiresIdentity = false,
  });
}

class Referral {
  final String id;
  final String serviceId;
  final String serviceTitle;
  final String orgName;
  final DateTime createdAt;
  ReferralStatus status;
  final List<String> disclosedFields; // empty = anonymous inquiry
  final String note;
  String? assignedProfessional;

  Referral({
    required this.id,
    required this.serviceId,
    required this.serviceTitle,
    required this.orgName,
    required this.createdAt,
    required this.disclosedFields,
    required this.note,
    this.status = ReferralStatus.submitted,
    this.assignedProfessional,
  });

  bool get chatAvailable =>
      status != ReferralStatus.submitted && status != ReferralStatus.withdrawn;
}

class ChatMessage {
  final Role from;
  final String text;
  final DateTime at;
  ChatMessage(this.from, this.text) : at = DateTime.now();
}

class TrustedContact {
  final String id;
  final String name;
  final String phone;
  TrustedContact(this.id, this.name, this.phone);
}

enum DeliveryStatus { pending, sent, failed, acknowledged }

class AlertRecipient {
  final TrustedContact contact;
  DeliveryStatus status;
  AlertRecipient(this.contact, this.status);
}

enum EscalationStatus {
  none,
  notAuthorized, // user did not enable escalation
  simulatedSubmitted, // simulation only
  acknowledgedByContact,
}

class EmergencyAlert {
  final String id;
  final DateTime createdAt;
  final String source; // in-app, widget, USSD (simulated)
  final List<AlertRecipient> recipients;
  final bool locationShared;
  final double? lat;
  final double? lng;
  final DateTime? locationAt;
  String status; // active | cancelled | resolved
  EscalationStatus escalation;
  int secondsLeft;

  EmergencyAlert({
    required this.id,
    required this.createdAt,
    required this.source,
    required this.recipients,
    required this.locationShared,
    required this.secondsLeft,
    this.lat,
    this.lng,
    this.locationAt,
    this.status = 'active',
    this.escalation = EscalationStatus.none,
  });

  bool get isActive => status == 'active';
  bool get anyAcknowledged =>
      recipients.any((r) => r.status == DeliveryStatus.acknowledged);
}

class SafetySettings {
  bool shareLocationInSos = false; // off by default: explicit opt-in
  bool escalationEnabled = false; // off by default: explicit opt-in
  bool hideNotificationPreviews = true;
  int responseSeconds = 60;
}

class Organization {
  final String id;
  final String name;
  String status; // pending | verified | suspended
  Organization(this.id, this.name, this.status);
}

class Professional {
  final String id;
  final String name;
  final String specialty;
  bool active;
  bool available;
  Professional(this.id, this.name, this.specialty,
      {this.active = true, this.available = true});
}

class IncidentReport {
  final String referralId;
  final String professional;
  final String description;
  final DateTime at = DateTime.now();
  IncidentReport(this.referralId, this.professional, this.description);
}
