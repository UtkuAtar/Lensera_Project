import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase veritabanında kullanıcı profili ve verileri yöneten servis
/// (Eski FirestoreService'in Supabase karşılığı)
class SupabaseDbService {
  static SupabaseClient get _db => Supabase.instance.client;

  static String? get _uid => _db.auth.currentUser?.id;

  // ─── Kullanıcı Profili ───

  /// Yeni kullanıcı profili oluştur (kayıt sonrası çağrılır)
  static Future<void> createUserProfile({
    required String uid,
    required String email,
    String? displayName,
    String? username,
    String? phone,
  }) async {
    try {
      await _db.from('user_profiles').upsert({
        'id': uid,
        'email': email,
        'display_name': displayName ?? '',
        'username': username ?? '',
        'phone': phone ?? '',
        'role': 'user',
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'last_login': DateTime.now().toUtc().toIso8601String(),
      });
      debugPrint('User profile created for: $uid');
    } catch (e) {
      debugPrint('Error creating user profile: $e');
    }
  }

  /// Giriş zamanını güncelle
  static Future<void> updateLastLogin() async {
    try {
      final uid = _uid;
      if (uid == null) return;
      await _db.from('user_profiles').update({
        'last_login': DateTime.now().toUtc().toIso8601String(),
      }).eq('id', uid);
    } catch (e) {
      debugPrint('Error updating last login: $e');
    }
  }

  /// Kullanıcı profilini getir
  static Future<Map<String, dynamic>?> getUserProfile() async {
    try {
      final uid = _uid;
      if (uid == null) return null;
      final data = await _db
          .from('user_profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();
      return data;
    } catch (e) {
      debugPrint('Error getting user profile: $e');
      return null;
    }
  }

  /// Kullanıcı profilini güncelle
  static Future<void> updateUserProfile(Map<String, dynamic> data) async {
    try {
      final uid = _uid;
      if (uid == null) return;
      await _db.from('user_profiles').update(data).eq('id', uid);
    } catch (e) {
      debugPrint('Error updating user profile: $e');
    }
  }

  // ─── Sulama Kayıtları ───

  /// Sulama kaydını Supabase'e kaydet
  static Future<void> saveWateringRecord({
    required String plantId,
    required DateTime lastWatered,
    required DateTime nextWateringDue,
  }) async {
    try {
      final uid = _uid;
      if (uid == null) return;
      await _db.from('watering_records').upsert({
        'user_id': uid,
        'plant_id': plantId,
        'last_watered': lastWatered.toUtc().toIso8601String(),
        'next_watering_due': nextWateringDue.toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error saving watering record: $e');
    }
  }

  // ─── İşlem Logları ───

  /// Kullanıcı işlem logu kaydet
  static Future<void> logActivity({
    required String action,
    Map<String, dynamic>? details,
  }) async {
    try {
      final uid = _uid;
      if (uid == null) return;
      await _db.from('activity_logs').insert({
        'user_id': uid,
        'action': action,
        'details': details ?? {},
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error logging activity: $e');
    }
  }
}
