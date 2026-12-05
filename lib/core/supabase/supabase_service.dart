import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';

enum BackendStatus { notConfigured, ready, failed }

/// The only place that initializes and exposes the Supabase client.
/// Repositories use [client]; widgets must never touch it directly.
class SupabaseService {
  SupabaseService._();

  static BackendStatus status = BackendStatus.notConfigured;
  static String? lastError;

  static bool get isReady => status == BackendStatus.ready;

  static SupabaseClient get client {
    if (!isReady) {
      throw StateError('Supabase not initialized: ${lastError ?? status.name}');
    }
    return Supabase.instance.client;
  }

  /// Never throws. The app must still open (browsing, demo data)
  /// even when the backend is missing or misconfigured.
  static Future<void> initialize() async {
    if (!Env.isConfigured) {
      status = BackendStatus.notConfigured;
      lastError = 'SUPABASE_URL / SUPABASE_PUBLISHABLE_KEY not provided.';
      debugPrint('[Supabase] $lastError Running in local demo mode.');
      return;
    }
    try {
      await Supabase.initialize(
        url: Env.supabaseUrl,
        anonKey: Env.supabasePublishableKey, // publishable key goes here
      );
      status = BackendStatus.ready;
      lastError = null;
    } catch (e) {
      status = BackendStatus.failed;
      lastError = e.toString();
      debugPrint('[Supabase] Initialization failed: $e');
    }
  }

  /// Debug-only connectivity check. Supabase.initialize() does not touch the
  /// network, so "ready" alone does not prove the URL and key are correct.
  /// We query a table that does not exist: a "table not found" error proves the
  /// server was reached and the key accepted; an auth error means a bad key.
  static Future<String> diagnose() async {
    if (!isReady) return 'Backend not ready: ${lastError ?? status.name}';
    try {
      await client
          .from('_connection_check')
          .select()
          .limit(1)
          .timeout(const Duration(seconds: 8));
      return 'Reachable.';
    } on PostgrestException catch (e) {
      final m = e.message.toLowerCase();
      if (m.contains('api key') || m.contains('jwt')) {
        return 'Server reached, but the key was rejected: ${e.message}';
      }
      return 'Reachable and key accepted (a "table not found" error is expected before Phase 3).';
    } catch (e) {
      return 'Cannot reach Supabase: $e';
    }
  }
}