import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'core/shortcut_channel.dart';
import 'core/supabase/supabase_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  if (kDebugMode) {
    unawaited(SupabaseService.diagnose()
        .then((msg) => debugPrint('[Supabase] $msg')));
  }
  runApp(const SafeSignalApp());
}

class SafeSignalApp extends StatefulWidget {
  const SafeSignalApp({super.key});
  @override
  State<SafeSignalApp> createState() => _SafeSignalAppState();
}

class _SafeSignalAppState extends State<SafeSignalApp> {
  @override
  void initState() {
    super.initState();
    // Home-screen widget -> open SOS confirmation (hold-to-activate still required).
    ShortcutChannel.listen(_handleAction);
    ShortcutChannel.initialAction().then((a) {
      if (a != null) WidgetsBinding.instance.addPostFrameCallback((_) => _handleAction(a));
    });
  }

  void _handleAction(String action) {
    if (action == 'sos') navigatorKey.currentState?.pushNamed('/sos');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeSignal',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      navigatorKey: navigatorKey,
      initialRoute: '/',
      onGenerateRoute: onGenerateRoute,
    );
  }
}