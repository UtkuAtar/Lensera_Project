import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'user_service.dart';

class HistoryRecord {
  final String id;
  final String title;
  final String subtitle;
  final String type;
  final DateTime date;
  final Map<String, dynamic>? data;

  HistoryRecord({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.date,
    this.data,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'type': type,
      'date': date.toIso8601String(),
      'data': data,
    };
  }

  factory HistoryRecord.fromJson(Map<String, dynamic> json) {
    return HistoryRecord(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      type: json['type'] ?? '',
      date: DateTime.parse(json['date']),
      data: json['data'],
    );
  }
}

class HistoryService {
  static const String _baseHistoryKey = 'analysis_history';
  static const int _maxRecords = 50;

  /// Per-user anahtar
  static String get _historyKey => UserService.userKey(_baseHistoryKey);

  // ─── Yerel (SharedPreferences) İşlemleri ───

  static Future<List<HistoryRecord>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList(_historyKey) ?? [];
    
    return historyJson
        .map((json) => HistoryRecord.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static Future<void> addRecord(HistoryRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList(_historyKey) ?? [];
    
    historyJson.insert(0, jsonEncode(record.toJson()));
    
    if (historyJson.length > _maxRecords) {
      historyJson.removeRange(_maxRecords, historyJson.length);
    }
    
    await prefs.setStringList(_historyKey, historyJson);

    // Supabase'e de kaydet (arka planda)
    _syncToSupabase(record);
  }

  static Future<void> deleteRecord(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final historyJson = prefs.getStringList(_historyKey) ?? [];
    
    historyJson.removeWhere((json) {
      final record = HistoryRecord.fromJson(jsonDecode(json));
      return record.id == id;
    });
    
    await prefs.setStringList(_historyKey, historyJson);

    // Supabase'den de sil
    _deleteFromSupabase(id);
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);

    // Supabase'den de temizle
    _clearSupabase();
  }

  static Future<HistoryRecord?> getRecordById(String id) async {
    final history = await getHistory();
    try {
      return history.firstWhere((record) => record.id == id);
    } catch (e) {
      return null;
    }
  }

  // ─── Supabase Senkronizasyonu ───

  static SupabaseClient get _db => Supabase.instance.client;

  static Future<void> _syncToSupabase(HistoryRecord record) async {
    try {
      final uid = UserService.getCurrentUserId();
      if (uid == null) return;
      await _db.from('analysis_history').upsert({
        'id': record.id,
        'user_id': uid,
        'title': record.title,
        'subtitle': record.subtitle,
        'type': record.type,
        'date': record.date.toUtc().toIso8601String(),
        'data': record.data,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Supabase sync error: $e');
    }
  }

  static Future<void> _deleteFromSupabase(String id) async {
    try {
      final uid = UserService.getCurrentUserId();
      if (uid == null) return;
      await _db
          .from('analysis_history')
          .delete()
          .eq('id', id)
          .eq('user_id', uid);
    } catch (e) {
      debugPrint('Supabase delete error: $e');
    }
  }

  static Future<void> _clearSupabase() async {
    try {
      final uid = UserService.getCurrentUserId();
      if (uid == null) return;
      await _db.from('analysis_history').delete().eq('user_id', uid);
    } catch (e) {
      debugPrint('Supabase clear error: $e');
    }
  }
}
