import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserService {
  static const String _rememberMeKey = 'remember_me';
  static const String _savedEmailKey = 'saved_email';
  // ŞİFRE ARTIK SAKLANMIYOR - Supabase Auth oturum yönetimini kendisi yapıyor

  /// Giriş bilgilerini kaydet - sadece e-posta (şifre ASLA saklanmaz)
  static Future<void> saveLoginCredentials(String email, String password, bool rememberMe) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, rememberMe);
    if (rememberMe) {
      // Sadece e-posta saklanır, şifre ASLA saklanmaz
      await prefs.setString(_savedEmailKey, email);
    } else {
      await prefs.remove(_savedEmailKey);
    }
    // Eski sürümlerden kalan şifre verisini temizle
    await prefs.remove('saved_password');
  }

  /// Kaydedilmiş giriş bilgilerini getir (sadece e-posta)
  static Future<Map<String, dynamic>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool(_rememberMeKey) ?? false;
    if (rememberMe) {
      return {
        'rememberMe': true,
        'email': prefs.getString(_savedEmailKey) ?? '',
        'password': '', // Şifre artık saklanmıyor
      };
    }
    return {'rememberMe': false, 'email': '', 'password': ''};
  }

  /// Kaydedilmiş bilgileri temizle
  static Future<void> clearCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_rememberMeKey);
    await prefs.remove(_savedEmailKey);
    await prefs.remove('saved_password'); // Eski veriyi de temizle
  }

  /// Kullanıcı adını getir
  static String getDisplayName() {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      final displayName = user.userMetadata?['display_name'] as String?;
      if (displayName != null && displayName.isNotEmpty) {
        return displayName;
      }
      if (user.email != null) {
        return user.email!.split('@')[0];
      }
    }
    return 'Kullanıcı';
  }

  /// Mevcut kullanıcı oturum açmış mı?
  static bool isLoggedIn() {
    return Supabase.instance.client.auth.currentUser != null;
  }

  /// Mevcut kullanıcının UID'si (per-user veri anahtarları için)
  static String? getCurrentUserId() {
    return Supabase.instance.client.auth.currentUser?.id;
  }

  /// Per-user SharedPreferences anahtarı oluştur
  static String userKey(String baseKey) {
    final uid = getCurrentUserId();
    if (uid != null) {
      return '${uid}_$baseKey';
    }
    return baseKey;
  }
}
