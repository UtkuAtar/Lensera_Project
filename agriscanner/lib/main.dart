import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_options.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import 'services/watering_service.dart';
import 'services/user_service.dart';

String? _startupError;

void main() async {
  // ensureInitialized MUST be outside runZonedGuarded to avoid Zone mismatch
  WidgetsFlutterBinding.ensureInitialized();

  // Google Fonts'un internetten font indirmeye çalışmasını kapat
  // Bu sayede ağ hatası olduğunda uygulama çökmez, sistem fontları kullanılır
  GoogleFonts.config.allowRuntimeFetching = false;

  // Flutter framework hatalarını yakala
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter error: ${details.exceptionAsString()}');
  };

  // Status bar stilini ayarla
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  try {
    await Supabase.initialize(
      url: SupabaseOptions.url,
      anonKey: SupabaseOptions.anonKey,
    );
  } catch (e, stack) {
    debugPrint('Supabase initialization error: $e');
    debugPrint('Stack: $stack');
    _startupError = 'Supabase başlatılamadı: $e';
  }

  // Sulama bildirim servisini başlat
  try {
    await WateringService.initialize();
  } catch (e) {
    debugPrint('WateringService initialization error: $e');
  }

  // Kaydedilmiş tema tercihini yükle
  final savedThemeMode = await ThemeController.loadSavedTheme();

  runApp(LenseraApp(themeController: ThemeController(initialMode: savedThemeMode), startupError: _startupError));
}

class LenseraApp extends StatelessWidget {
  final ThemeController themeController;
  final String? startupError;

  const LenseraApp({super.key, required this.themeController, this.startupError});

  @override
  Widget build(BuildContext context) {
    // Başlangıç hatası varsa göster
    if (startupError != null) {
      return MaterialApp(
        home: ErrorScreen(error: startupError!),
        debugShowCheckedModeBanner: false,
      );
    }
    
    return ThemeControllerProvider(
      controller: themeController,
      child: AnimatedBuilder(
        animation: themeController,
        builder: (context, _) {
          return MaterialApp(
            title: 'Lensera',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeController.themeMode,
            home: UserService.isLoggedIn()
                ? HomePage(username: UserService.getDisplayName())
                : const LoginPage(),
          );
        },
      ),
    );
  }
}

// Hata ekranı - uygulama crash olursa burada gösterilir
class ErrorScreen extends StatelessWidget {
  final String error;
  const ErrorScreen({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red.shade50,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: Colors.red.shade700),
              const SizedBox(height: 24),
              Text(
                'Uygulama Hatası',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: SelectableText(
                  error,
                  style: const TextStyle(fontSize: 14, fontFamily: 'monospace'),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Lütfen bu hatayı geliştiriciye bildirin.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Global hata durumunda gösterilecek app
class ErrorApp extends StatelessWidget {
  final String error;
  const ErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ErrorScreen(error: error),
      debugShowCheckedModeBanner: false,
    );
  }
}
