import 'package:flutter/material.dart';
import '../core/app_state.dart';
import '../core/models.dart';
import '../features/admin/admin_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/contacts/contacts_screen.dart';
import '../features/directory/directory_screen.dart';
import '../features/directory/request_form_screen.dart';
import '../features/directory/service_details_screen.dart';
import '../features/home/home_screen.dart';
import '../features/messaging/chat_screen.dart';
import '../features/org/org_screens.dart';
import '../features/privacy/privacy_screen.dart';
import '../features/professional/professional_screen.dart';
import '../features/referrals/my_referrals_screen.dart';
import '../features/sos/sos_screen.dart';
import '../features/ussd/ussd_screen.dart';

/// Simple named-route table. '/home' picks the right dashboard for the role.
Route<dynamic> onGenerateRoute(RouteSettings s) {
  Widget page;
  switch (s.name) {
    case '/':
      page = const WelcomeScreen();
    case '/login':
      page = const LoginScreen();
    case '/home':
      page = switch (appState.role) {
        Role.individual => const HomeScreen(),
        Role.organization => const OrgDashboardScreen(),
        Role.professional => const ProfessionalScreen(),
        Role.admin => const AdminScreen(),
      };
    case '/directory':
      page = const DirectoryScreen();
    case '/service':
      page = ServiceDetailsScreen(service: s.arguments as SupportService);
    case '/request':
      page = RequestFormScreen(service: s.arguments as SupportService);
    case '/referrals':
      page = const MyReferralsScreen();
    case '/chat':
      page = ChatScreen(referral: s.arguments as Referral);
    case '/sos':
      page = const SosScreen();
    case '/contacts':
      page = const ContactsScreen();
    case '/privacy':
      page = const PrivacyScreen();
    case '/org/pros':
      page = const ProfessionalManagementScreen();
    case '/ussd':
      page = const UssdScreen();
    default:
      page = const WelcomeScreen();
  }
  return MaterialPageRoute(builder: (_) => page, settings: s);
}
