import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:ui';
import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../services/history_service.dart';
import '../services/watering_service.dart';
import '../services/tflite_soil_service.dart';
import '../services/tflite_plant_service.dart';
import '../services/crop_recommendation_service.dart';
import 'scan_page.dart';
import 'chatbot_page.dart';
import 'login_page.dart';
import 'plant_growing_page.dart';
import 'crop_planner_page.dart';

class HomePage extends StatefulWidget {
  final String username;

  const HomePage({super.key, required this.username});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  List<HistoryRecord> _history = [];
  bool _isLoadingHistory = true;
  Map<String, WateringRecord> _wateringRecords = {};
  String _historyFilter = 'all';
  String? _profileImagePath;
  int _historyVisibleCount = 10;
  bool _isScrolling = false;
  late PageController _pageController;
  bool _weeklyReportExpanded = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _fadeController.forward();
    _pageController = PageController(initialPage: 0);
    _loadHistory();
    _loadWateringRecords();
    _loadProfileImage();
  }

  Future<void> _loadProfileImage() async {
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser != null) {
        final prefs = await SharedPreferences.getInstance();
        final path = prefs.getString('profile_image_${currentUser.id}');
        if (path != null && File(path).existsSync()) {
          if (mounted) {
            setState(() {
              _profileImagePath = path;
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error loading profile image: $e');
    }
  }

  Future<void> _pickProfileImage() async {
    try {
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser == null) return;
      
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      
      if (pickedFile != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('profile_image_${currentUser.id}', pickedFile.path);
        
        if (mounted) {
          setState(() {
            _profileImagePath = pickedFile.path;
          });
        }
      }
    } catch (e) {
      debugPrint('Error picking profile image: $e');
    }
  }

  Widget _buildAvatar({
    required double size,
    required double fontSize,
    required bool isDark,
    required String username,
    VoidCallback? onTap,
  }) {
    final hasImage = _profileImagePath != null && File(_profileImagePath!).existsSync();
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2.5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFFFF8E53), Color(0xFFFE5196), Color(0xFF2196F3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFE5196).withOpacity(0.18),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1B2A21) : Colors.white,
            shape: BoxShape.circle,
            image: hasImage 
                ? DecorationImage(
                    image: FileImage(File(_profileImagePath!)),
                    fit: BoxFit.cover,
                  )
                : null,
          ),
          child: hasImage 
              ? null 
              : Center(
                  child: Text(
                    username.isNotEmpty ? username[0].toUpperCase() : 'U',
                    style: GoogleFonts.poppins(
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.primaryGreen,
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _loadHistory() async {
    final history = await HistoryService.getHistory();
    if (mounted) {
      setState(() {
        _history = history;
        _isLoadingHistory = false;
      });
    }
  }

  Future<void> _loadWateringRecords() async {
    final records = await WateringService.getRecords();
    if (mounted) {
      setState(() {
        _wateringRecords = records;
      });
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onTabChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
    if (index == 2) {
      _loadHistory();
    }
    if (index == 0) {
      _loadWateringRecords();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollStartNotification) {
            if (!_isScrolling) {
              setState(() => _isScrolling = true);
            }
          } else if (notification is ScrollEndNotification) {
            if (_isScrolling) {
              setState(() => _isScrolling = false);
            }
          }
          return false;
        },
        child: Container(
          decoration: AppTheme.scaffoldGradientDecoration(isDark),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
                if (index == 2) _loadHistory();
                if (index == 0) _loadWateringRecords();
              },
              children: [
                _buildHomeTab(),
                const CropPlannerPage(),
                _buildHistoryTab(),
                _buildSettingsTab(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: AnimatedOpacity(
        opacity: _isScrolling ? 0.4 : 1.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        child: _buildModernNavBar(),
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return const CropPlannerPage();
      case 2:
        return _buildHistoryTab();
      case 3:
        return _buildSettingsTab();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildModernNavBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: (isDark ? const Color(0xFF1B2E24) : Colors.white).withOpacity(0.85),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(0, Icons.home_rounded, 'Ana Sayfa'),
                  _buildNavItem(1, Icons.search_rounded, 'Planlama'),
                  _buildNavItem(2, Icons.history_rounded, 'Geçmiş'),
                  _buildNavItem(3, Icons.settings_rounded, 'Ayarlar'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () => _onTabChanged(index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(
          horizontal: isSelected ? 16 : 12,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected 
              ? (isDark ? AppTheme.primaryGreen.withOpacity(0.2) : AppTheme.primaryGreen.withOpacity(0.15)) 
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryGreen : (isDark ? Colors.grey.shade500 : Colors.grey.shade400),
              size: isSelected ? 26 : 24,
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) {
      return 'Günaydın';
    } else if (hour >= 12 && hour < 18) {
      return 'İyi günler';
    } else if (hour >= 18 && hour < 22) {
      return 'İyi akşamlar';
    } else {
      return 'İyi geceler';
    }
  }

  String _getGreetingEmoji() {
    final hour = DateTime.now().hour;
    if (hour >= 6 && hour < 12) {
      return '☀️';
    } else if (hour >= 12 && hour < 18) {
      return '🌤️';
    } else if (hour >= 18 && hour < 22) {
      return '🌅';
    } else {
      return '🌙';
    }
  }

  Widget _buildHomeTab() {
    final username = widget.username.isEmpty ? 'Kullanıcı' : widget.username;
    final greeting = _getGreeting();
    final emoji = _getGreetingEmoji();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final String firstName = username.split(' ').first;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Soft Greeting Box
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.black.withOpacity(0.2) : Colors.white.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.4),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.08 : 0.03),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greeting, $firstName $emoji',
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : AppTheme.darkGreen,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Bugün ne tarayacağız?',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                color: isDark ? Colors.white.withOpacity(0.75) : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      _buildAvatar(
                        size: 54,
                        fontSize: 22,
                        isDark: isDark,
                        username: username,
                        onTap: () {
                          _onTabChanged(2); // Take to settings tab
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Top Agricultural Weather/Status Card
                _buildAgriculturalStatusCard(isDark),
                const SizedBox(height: 24),

                // Quick Actions Banners
                Text(
                  'Tarama Modları',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white.withOpacity(0.92) : Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 12),
                
                _buildModernActionBanner(
                  title: 'Bitki Teşhisi',
                  subtitle: 'Yaprak ve gövde fotoğraflarından hastalık, böcek ve besin eksikliklerini anında tespit edin.',
                  icon: Icons.camera_alt_rounded,
                  badge: '',
                  gradient: [AppTheme.primaryGreen, const Color(0xFF439A5D)],
                  badgeColor: AppTheme.accentTeal,
                  bgIcon: Icons.eco_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScanPage(mode: ScanMode.plant),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                
                _buildModernActionBanner(
                  title: 'Toprak Analizi',
                  subtitle: 'Toprak türünü ve yapısını belirleyerek nem ve ideal pH yorumlamasını anında görüntüleyin.',
                  icon: Icons.camera_alt_rounded,
                  badge: '',
                  gradient: [const Color(0xFF8C6239), const Color(0xFFD4A373)],
                  badgeColor: const Color(0xFFD4A373),
                  bgIcon: Icons.landscape_rounded,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ScanPage(mode: ScanMode.soil),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 24),
                
                // Asistana Sor
                _buildAssistantCard(),
                
                const SizedBox(height: 28),
                
                // Ne Ekmek İstersiniz?
                _buildPlantSelectionSection(isDark),
                
                const SizedBox(height: 28),
                
                // Son Analizler (Expandable Card)
                Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppTheme.cardDark : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.withOpacity(0.2),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      collapsedIconColor: isDark ? Colors.white : Colors.black87,
                      iconColor: AppTheme.primaryGreen,
                      tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      title: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.history, color: Colors.blue, size: 20),
                          ),
                          const SizedBox(width: 14),
                          Text(
                            'Son Analizler',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                          child: Column(
                            children: [
                              if (_isLoadingHistory)
                                const Center(child: CircularProgressIndicator())
                              else if (_history.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Henüz analiz yapmadınız',
                                    style: GoogleFonts.poppins(color: Colors.grey[600]),
                                  ),
                                )
                              else
                                ..._history.take(3).map((record) => _buildHomeHistoryCard(record)),
                              
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: TextButton(
                                  onPressed: () => _onTabChanged(2),
                                  style: TextButton.styleFrom(
                                    backgroundColor: isDark ? Colors.white.withOpacity(0.05) : Colors.grey.withOpacity(0.1),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  child: Text(
                                    'Tümünü Gör',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryGreen,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Haftalık Rapor (Expandable Card)
                _buildWeeklyReportCard(isDark),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyReportCard(bool isDark) {
    // Bu haftanın analizlerini filtrele
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final weekStart = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
    
    final weeklyRecords = _history.where((r) => r.date.isAfter(weekStart)).toList();
    final soilCount = weeklyRecords.where((r) => r.type == 'soil').length;
    final plantCount = weeklyRecords.where((r) => r.type == 'plant').length;
    final totalCount = weeklyRecords.length;

    // Hastalık tespiti sayısı
    int diseaseCount = 0;
    for (final r in weeklyRecords) {
      if (r.type == 'plant' && r.data != null) {
        final result = r.data!['result'] ?? r.title;
        if (result != null && !result.toString().toLowerCase().contains('sağlıklı')) {
          diseaseCount++;
        }
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : Colors.grey.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: _weeklyReportExpanded,
          onExpansionChanged: (val) => setState(() => _weeklyReportExpanded = val),
          collapsedIconColor: isDark ? Colors.white : Colors.black87,
          iconColor: const Color(0xFFFF8533),
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF8533), Color(0xFFFD2D55)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.assessment_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Haftalık Rapor',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      '$totalCount analiz bu hafta',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: isDark ? Colors.white38 : Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                children: [
                  // İstatistik satırları
                  _buildWeeklyStatRow(
                    icon: Icons.analytics_rounded,
                    color: Colors.blue,
                    label: 'Toplam Analiz',
                    value: '$totalCount tarama',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),
                  _buildWeeklyStatRow(
                    icon: Icons.grass_rounded,
                    color: Colors.green,
                    label: 'Bitki Taraması',
                    value: '$plantCount tarama',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),
                  _buildWeeklyStatRow(
                    icon: Icons.landscape_rounded,
                    color: Colors.brown,
                    label: 'Toprak Analizi',
                    value: '$soilCount tarama',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 10),
                  _buildWeeklyStatRow(
                    icon: Icons.bug_report_rounded,
                    color: Colors.red,
                    label: 'Hastalık Tespiti',
                    value: diseaseCount > 0 ? '$diseaseCount tespit' : 'Yok 🎉',
                    isDark: isDark,
                  ),
                  if (totalCount == 0) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.04) : Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Bu hafta henüz analiz yapmadınız.\nBitki veya toprak taraması yaparak haftalık raporunuzu oluşturun! 🌱',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: isDark ? Colors.white54 : Colors.grey.shade600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyStatRow({
    required IconData icon,
    required Color color,
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.04) : color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeHistoryCard(HistoryRecord record) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    IconData icon;
    Color color;
    
    switch (record.type) {
      case 'soil':
        icon = Icons.landscape_rounded;
        color = Colors.brown;
        break;
      case 'plant':
        icon = Icons.grass_rounded;
        color = Colors.green;
        break;
      default:
        icon = Icons.analytics;
        color = Colors.blue;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        title: Text(
          _getTranslatedTitle(record),
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Text(
          record.subtitle,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        trailing: Text(
          _formatDate(record.date),
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.grey[500],
          ),
        ),
        onTap: () => _showHistoryDetail(record),
      ),
    );
  }

  Widget _buildAssistantCard() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const ChatbotPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutCubic,
                )),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : AppTheme.lightGreen,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppTheme.primaryGreen.withOpacity(isDark ? 0.15 : 0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: AppTheme.primaryGreen,
                size: 26,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lensera Yapay Zeka Asistanı',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isDark ? Colors.white : AppTheme.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bitkileriniz hakkında sorular sorun ve anında uzman tavsiyesi alın.',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppTheme.primaryGreen,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTab() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final filteredHistory = _history.where((record) {
      if (_historyFilter == 'all') return true;
      return record.type == _historyFilter;
    }).toList();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 100,
          floating: false,
          pinned: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          flexibleSpace: ClipRRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Container(
                color: isDark 
                    ? const Color(0xFF1B2A21).withOpacity(0.3) 
                    : const Color(0xFFFFFDF9).withOpacity(0.4),
                padding: const EdgeInsets.fromLTRB(20, 50, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Analiz Geçmişi',
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1B2E24),
                      ),
                    ),
                    if (_history.isNotEmpty)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.red.shade500.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.delete_sweep_rounded, color: Colors.red[400]),
                          onPressed: _clearHistory,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Row(
              children: [
                _buildFilterChip(
                  label: 'Tümü',
                  type: 'all',
                  icon: Icons.grid_view_rounded,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Toprak',
                  type: 'soil',
                  icon: Icons.landscape_rounded,
                  isDark: isDark,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: 'Bitki',
                  type: 'plant',
                  icon: Icons.grass_rounded,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        ),
        if (_isLoadingHistory)
          const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          )
        else if (filteredHistory.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _historyFilter == 'soil' 
                          ? Icons.landscape_rounded 
                          : _historyFilter == 'plant' 
                              ? Icons.grass_rounded 
                              : Icons.history_rounded, 
                      size: 40, 
                      color: isDark ? Colors.white38 : Colors.black38,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Kayıt bulunamadı',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _historyFilter == 'all'
                        ? 'Henüz analiz geçmişi yok'
                        : 'Bu kategoriye ait analiz bulunmamaktadır',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: isDark ? Colors.white38 : Colors.black45,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 130),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final visibleCount = _historyVisibleCount.clamp(0, filteredHistory.length);
                  // Son eleman: "Daha Fazla Göster" butonu
                  if (index == visibleCount && filteredHistory.length > visibleCount) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _historyVisibleCount = (_historyVisibleCount + 5).clamp(0, 30);
                          });
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withOpacity(0.06) : AppTheme.primaryGreen.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark ? Colors.white.withOpacity(0.08) : AppTheme.primaryGreen.withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.expand_more_rounded,
                                color: AppTheme.primaryGreen,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Daha Fazla Göster (${filteredHistory.length - visibleCount} kalan)',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.primaryGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                  if (index >= visibleCount) return null;
                  return _buildHistoryCard(filteredHistory[index]);
                },
                childCount: filteredHistory.length > _historyVisibleCount
                    ? _historyVisibleCount + 1  // +1 for the button
                    : filteredHistory.length,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String type,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = _historyFilter == type;
    
    final selectedBgColor = isDark ? Colors.white : AppTheme.primaryGreen;
    final selectedTextColor = isDark ? Colors.black87 : Colors.white;
    final unselectedBgColor = isDark 
        ? Colors.white.withOpacity(0.05) 
        : Colors.black.withOpacity(0.04);
    final unselectedTextColor = isDark 
        ? Colors.white.withOpacity(0.6) 
        : Colors.black.withOpacity(0.6);
        
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _historyFilter = type;
            _historyVisibleCount = 10;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? selectedBgColor : unselectedBgColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: isSelected 
                ? [
                    BoxShadow(
                      color: (isDark ? Colors.white : AppTheme.primaryGreen).withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    )
                  ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon, 
                size: 15, 
                color: isSelected ? selectedTextColor : unselectedTextColor,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? selectedTextColor : unselectedTextColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _clearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Geçmişi Temizle'),
        content: const Text('Tüm analiz geçmişini silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Sil', style: TextStyle(color: Colors.red[400])),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await HistoryService.clearHistory();
      _loadHistory();
    }
  }

  Widget _buildHistoryCard(HistoryRecord record) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Modern neon gradients & icon config
    List<Color> iconGradient;
    IconData icon;
    Color glowColor;
    
    switch (record.type) {
      case 'soil':
        icon = Icons.landscape_rounded;
        iconGradient = [const Color(0xFF00C6FF), const Color(0xFF0072FF)]; // Futuristic Neon Blue
        glowColor = const Color(0xFF0072FF);
        break;
      case 'plant':
        icon = Icons.grass_rounded;
        iconGradient = [const Color(0xFFFF416C), const Color(0xFFFF4B2B)]; // Futuristic Neon Rose/Orange
        glowColor = const Color(0xFFFF416C);
        break;
      default:
        icon = Icons.analytics_rounded;
        iconGradient = [const Color(0xFF8A2387), const Color(0xFFE94057)]; // Purple/Magenta
        glowColor = const Color(0xFF8A2387);
    }

    return Dismissible(
      key: Key(record.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.red.shade400, Colors.red.shade600],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
      ),
      direction: DismissDirection.endToStart,
      onDismissed: (direction) async {
        await HistoryService.deleteRecord(record.id);
        _loadHistory();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: isDark 
              ? const Color(0xFF25372C).withOpacity(0.55) 
              : Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          onTap: () => _showHistoryDetail(record),
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icon Squircle with Neon Gradient & Glow
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: iconGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: glowColor.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 16),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getTranslatedTitle(record),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: isDark ? Colors.white : const Color(0xFF1B2E24),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        record.subtitle,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white.withOpacity(0.6) : Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded, 
                            size: 13, 
                            color: isDark ? Colors.white30 : Colors.grey.shade400,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDate(record.date),
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white38 : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Action Arrow Button
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.03),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: isDark ? Colors.white54 : Colors.grey.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    
    if (diff.inMinutes < 1) return 'Az önce';
    if (diff.inHours < 1) return '${diff.inMinutes} dakika önce';
    if (diff.inDays < 1) return '${diff.inHours} saat önce';
    if (diff.inDays < 7) return '${diff.inDays} gün önce';
    
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showHistoryDetail(HistoryRecord record) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Theme gradients
    List<Color> headerGradient;
    IconData headerIcon;
    String typeLabel;
    
    switch (record.type) {
      case 'soil':
        headerGradient = [const Color(0xFF00C6FF), const Color(0xFF0072FF)]; // Neon Blue
        headerIcon = Icons.landscape_rounded;
        typeLabel = 'Toprak Analizi';
        break;
      case 'plant':
        headerGradient = [const Color(0xFFFF416C), const Color(0xFFFF4B2B)]; // Neon Rose
        headerIcon = Icons.grass_rounded;
        typeLabel = 'Bitki Analizi';
        break;
      default:
        headerGradient = [const Color(0xFF8A2387), const Color(0xFFE94057)]; // Purple/Magenta
        headerIcon = Icons.analytics_rounded;
        typeLabel = 'Genel Analiz';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.72,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B2A21) : const Color(0xFFFAF8F2),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 30,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Column(
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.15) : Colors.black.withOpacity(0.12),
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
            // Header
            Container(
              margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: headerGradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: headerGradient.first.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
                    ),
                    child: Icon(headerIcon, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          typeLabel.toUpperCase(),
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.75),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _getTranslatedTitle(record),
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded, 
                            size: 20, 
                            color: isDark ? Colors.white60 : Colors.grey.shade600,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              record.subtitle,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white.withOpacity(0.8) : Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Analiz Detayları',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1B2E24),
                          ),
                        ),
                        // Date badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: headerGradient.first.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.schedule_rounded, size: 14, color: headerGradient.first),
                              const SizedBox(width: 6),
                              Text(
                                '${record.date.day}/${record.date.month}/${record.date.year}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: headerGradient.first,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (record.data != null) ...[
                      ...record.data!.entries.map((entry) => 
                        _buildDetailRow(entry.key, entry.value.toString(), headerGradient.first, isDark, record)
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String key, String value, Color themeColor, bool isDark, [HistoryRecord? record]) {
    IconData entryIcon = Icons.circle;
    Color entryColor = themeColor;
    
    final lowerKey = key.toLowerCase();
    if (lowerKey.contains('toprak') || lowerKey.contains('soil')) {
      entryIcon = Icons.landscape_rounded;
      entryColor = const Color(0xFF0072FF);
    } else if (lowerKey.contains('güven') || lowerKey.contains('confidence') || lowerKey.contains('oran')) {
      entryIcon = Icons.verified_rounded;
      entryColor = const Color(0xFF00C6FF);
    } else if (lowerKey.contains('ph')) {
      entryIcon = Icons.science_rounded;
      entryColor = Colors.purpleAccent;
    } else if (lowerKey.contains('şehir') || lowerKey.contains('konum') || lowerKey.contains('il ')) {
      entryIcon = Icons.location_on_rounded;
      entryColor = Colors.tealAccent.shade700;
    } else if (lowerKey.contains('öner') || lowerKey.contains('sayı') || lowerKey.contains('tavsiye')) {
      entryIcon = Icons.eco_rounded;
      entryColor = Colors.greenAccent.shade700;
    } else if (lowerKey.contains('bitki') || lowerKey.contains('plant') || lowerKey.contains('hastalık') || lowerKey.contains('tespit')) {
      entryIcon = Icons.grass_rounded;
      entryColor = const Color(0xFFFF416C);
    } else if (lowerKey.contains('durum') || lowerKey.contains('status') || lowerKey.contains('sağlık')) {
      entryIcon = Icons.health_and_safety_rounded;
      entryColor = Colors.orangeAccent;
    }

    final isProgress = lowerKey.contains('güven') || lowerKey.contains('confidence') || lowerKey.contains('oran');
    double? progressPercent;
    if (isProgress) {
      final cleanVal = value.replaceAll('%', '').replaceAll(',', '.').trim();
      final parsed = double.tryParse(cleanVal);
      if (parsed != null) {
        progressPercent = parsed > 1.0 ? parsed / 100.0 : parsed;
      }
    }

    final isPH = lowerKey.contains('ph');
    double? phValue;
    if (isPH) {
      final cleanVal = value.replaceAll('pH', '').replaceAll('ph', '').replaceAll(',', '.').trim();
      phValue = double.tryParse(cleanVal);
    }

    final isRecommended = (lowerKey.contains('öner') && lowerKey.contains('sayı'));
    List<String> recommendedCrops = [];
    if (isRecommended && record != null && record.data != null) {
      final city = record.data!['Şehir'];
      final soilTypeName = record.data!['Toprak Türü'];
      
      SoilType? foundType;
      for (var entry in TFLiteSoilService.soilPropertiesMap.entries) {
        if (entry.value.turkishName == soilTypeName) {
          foundType = entry.key;
          break;
        }
      }
      
      if (foundType != null && city != null) {
        final result = CropRecommendationService.getRecommendations(
          cityName: city.toString(),
          soilType: foundType,
          soilProperties: TFLiteSoilService.soilPropertiesMap[foundType]!,
        );
        recommendedCrops = result.recommendations.map((e) => e.turkishName).toList();
      }
    }

    String displayVal = value;
    if (record?.type == 'plant') {
      if (lowerKey.contains('bitki') || lowerKey.contains('plant')) {
        displayVal = _translatePlantName(value);
      } else if (lowerKey.contains('durum') || lowerKey.contains('status') || lowerKey.contains('hastalık')) {
        displayVal = _translateDiseaseName(value);
      }
    }

    final rowContent = Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: entryColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(entryIcon, size: 20, color: entryColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            key,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white54 : Colors.grey.shade600,
            ),
          ),
        ),
        if (!isProgress && !isPH && !isRecommended)
          Text(
            displayVal,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1B2E24),
            ),
          ),
      ],
    );

    if (isRecommended) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
            width: 1,
          ),
        ),
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
            title: rowContent,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B2E24),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.expand_more, color: isDark ? Colors.white54 : Colors.black54),
              ],
            ),
            children: [
              if (recommendedCrops.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: recommendedCrops.map((c) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: entryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: entryColor.withOpacity(0.3)),
                        ),
                        child: Text(
                          c,
                          style: GoogleFonts.poppins(fontSize: 12, color: isDark ? Colors.white : Colors.black87),
                        ),
                      )).toList(),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Önerilen ürün bulunamadı.'),
                ),
            ],
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          rowContent,
          if (progressPercent != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: progressPercent,
                      backgroundColor: isDark ? Colors.white10 : Colors.black12,
                      valueColor: AlwaysStoppedAnimation<Color>(entryColor),
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B2E24),
                  ),
                ),
              ],
            ),
          ],
          if (isPH && phValue != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final double indicatorPosition = (phValue!.clamp(0.0, 14.0) / 14.0) * (constraints.maxWidth - 12);
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            height: 8,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              gradient: const LinearGradient(
                                colors: [
                                  Colors.red,
                                  Colors.orange,
                                  Colors.yellow,
                                  Colors.green,
                                  Colors.blue,
                                  Colors.indigo,
                                  Colors.purple,
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: indicatorPosition,
                            top: -2,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.black87, width: 1.5),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 3,
                                    spreadRadius: 0.5,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    }
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B2E24),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    final username = widget.username.isEmpty ? 'Kullanıcı' : widget.username.trim();
    final currentUser = Supabase.instance.client.auth.currentUser;
    final email = currentUser?.email ?? '${username.toLowerCase().replaceAll(" ", "_")}@lensera.app';
    final themeController = ThemeControllerProvider.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mode = themeController.themeMode;

    Widget buildThemeSelector() {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF25372C).withOpacity(0.55) : Colors.white.withOpacity(0.6),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.6),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.palette_outlined, 
                  size: 20, 
                  color: isDark ? Colors.white70 : Colors.grey.shade700,
                ),
                const SizedBox(width: 8),
                Text(
                  'Görünüm',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B2E24),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              height: 48,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isDark ? Colors.black.withOpacity(0.25) : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => themeController.setLight(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: mode == ThemeMode.light 
                              ? (isDark ? Colors.white : AppTheme.primaryGreen)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: mode == ThemeMode.light
                              ? [
                                  BoxShadow(
                                    color: (isDark ? Colors.white : AppTheme.primaryGreen).withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : [],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.light_mode_rounded,
                              size: 16,
                              color: mode == ThemeMode.light
                                  ? (isDark ? Colors.black87 : Colors.white)
                                  : (isDark ? Colors.white54 : Colors.grey.shade600),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Açık Mod',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: mode == ThemeMode.light
                                    ? (isDark ? Colors.black87 : Colors.white)
                                    : (isDark ? Colors.white54 : Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => themeController.setDark(),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: mode == ThemeMode.dark 
                              ? (isDark ? Colors.white : AppTheme.primaryGreen)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: mode == ThemeMode.dark
                              ? [
                                  BoxShadow(
                                    color: (isDark ? Colors.white : AppTheme.primaryGreen).withOpacity(0.2),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  )
                                ]
                              : [],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.dark_mode_rounded,
                              size: 16,
                              color: mode == ThemeMode.dark
                                  ? (isDark ? Colors.black87 : Colors.white)
                                  : (isDark ? Colors.white54 : Colors.grey.shade600),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Koyu Mod',
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: mode == ThemeMode.dark
                                    ? (isDark ? Colors.black87 : Colors.white)
                                    : (isDark ? Colors.white54 : Colors.grey.shade600),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 130),
            child: Column(
              children: [
                // Profile ID Card
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark 
                              ? [const Color(0xFF25372C).withOpacity(0.8), const Color(0xFF1B2A21).withOpacity(0.9)] 
                              : [Colors.white.withOpacity(0.85), const Color(0xFFEADFC9).withOpacity(0.5)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.8),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.25 : 0.05),
                            blurRadius: 24,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _buildAvatar(
                            size: 76,
                            fontSize: 32,
                            isDark: isDark,
                            username: username,
                            onTap: _pickProfileImage,
                          ),
                          const SizedBox(width: 18),
                          // Text Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [

                                Text(
                                  username,
                                  style: GoogleFonts.poppins(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white : const Color(0xFF1B2E24),
                                  ),
                                ),
                                Text(
                                  email,
                                  style: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: isDark ? Colors.white54 : Colors.grey.shade600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 14,
                      right: 16,
                      child: TextButton.icon(
                        onPressed: _pickProfileImage,
                        icon: Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: isDark ? Colors.white.withOpacity(0.7) : AppTheme.primaryGreen,
                        ),
                        label: Text(
                          'Fotoğrafı Düzenle',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white.withOpacity(0.7) : AppTheme.primaryGreen,
                          ),
                        ),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Theme selector
                buildThemeSelector(),
                const SizedBox(height: 24),

                // Group 1: Hesap & Tercihler
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 8),
                    child: Text(
                      'UYGULAMA TERCİHLERİ',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white38 : Colors.grey.shade500,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                _buildProfileMenuItem(
                  icon: Icons.notifications_outlined,
                  iconGradient: [const Color(0xFFFF8533), const Color(0xFFFD2D55)], // Orange-Red
                  title: 'Bildirim Ayarları',
                  statusText: 'Etkin',
                  onTap: () async {
                    final prefs = await SharedPreferences.getInstance();
                    bool appNotifs = prefs.getBool('notif_app') ?? true;
                    bool waterNotifs = prefs.getBool('notif_water') ?? true;
                    bool weeklyNotifs = prefs.getBool('notif_weekly') ?? false;

                    if (!mounted) return;

                    showDialog(
                      context: context,
                      builder: (context) => StatefulBuilder(
                        builder: (context, setStateDialog) => AlertDialog(
                          title: Text('Bildirimler', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SwitchListTile(
                                title: Text('Uygulama Bildirimleri', style: GoogleFonts.poppins()),
                                value: appNotifs,
                                onChanged: (val) {
                                  setStateDialog(() => appNotifs = val);
                                  prefs.setBool('notif_app', val);
                                },
                                activeColor: AppTheme.primaryGreen,
                              ),
                              SwitchListTile(
                                title: Text('Sulama Hatırlatıcıları', style: GoogleFonts.poppins()),
                                value: waterNotifs,
                                onChanged: (val) {
                                  setStateDialog(() => waterNotifs = val);
                                  prefs.setBool('notif_water', val);
                                },
                                activeColor: AppTheme.primaryGreen,
                              ),
                              SwitchListTile(
                                title: Text('Haftalık Raporlar', style: GoogleFonts.poppins()),
                                value: weeklyNotifs,
                                onChanged: (val) {
                                  setStateDialog(() => weeklyNotifs = val);
                                  prefs.setBool('notif_weekly', val);
                                },
                                activeColor: AppTheme.primaryGreen,
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Kapat', style: GoogleFonts.poppins(color: AppTheme.primaryGreen)),
                            ),
                          ],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    );
                  },
                ),
                _buildProfileMenuItem(
                  icon: Icons.security_outlined,
                  iconGradient: [const Color(0xFF00C6FF), const Color(0xFF0072FF)], // Sky Blue
                  title: 'Gizlilik & Güvenlik',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Gizlilik & Güvenlik', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        content: Text(
                          'Verileriniz güvenli altyapılar ile korunmaktadır. '
                          'Hiçbir kişisel veriniz üçüncü şahıslarla izinsiz paylaşılmaz.\n\n'
                          'Daha fazla bilgi veya hesap silme işlemi için destek ile iletişime geçebilirsiniz.',
                          style: GoogleFonts.poppins(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Kapat', style: GoogleFonts.poppins(color: AppTheme.primaryGreen)),
                          ),
                        ],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Group 2: Destek & Hakkında
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 8),
                    child: Text(
                      'DESTEK & HAKKINDA',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white38 : Colors.grey.shade500,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ),
                _buildProfileMenuItem(
                  icon: Icons.help_outline_rounded,
                  iconGradient: [const Color(0xFFAB47BC), const Color(0xFF7B1FA2)], // Purple
                  title: 'Yardım & Destek',
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Yardım & Destek', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                        content: Text(
                          'Uygulama kullanımı veya karşılaştığınız sorunlar için '
                          'destek@agriscanner.app adresine e-posta gönderebilirsiniz.\n\n'
                          'Ayrıca "Asistana Sor" bölümünden yapay zeka destekli yardım alabilirsiniz.',
                          style: GoogleFonts.poppins(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text('Kapat', style: GoogleFonts.poppins(color: AppTheme.primaryGreen)),
                          ),
                        ],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                    );
                  },
                ),
                _buildProfileMenuItem(
                  icon: Icons.info_outline_rounded,
                  iconGradient: [const Color(0xFF26A69A), const Color(0xFF00796B)], // Teal
                  title: 'Hakkında',
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'AgriScanner',
                      applicationVersion: '1.0.0',
                      applicationLegalese: '© 2026 AgriScanner Ekibi',
                      children: [
                        const SizedBox(height: 16),
                        Text(
                          'AgriScanner, bitki hastalık '
                          'tespiti, toprak analizi ve sulama takibi yapabilmeniz '
                          'amacıyla geliştirilmiştir.',
                          style: GoogleFonts.poppins(),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 32),

                // Logout button
                Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.red.shade400.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: TextButton.icon(
                    onPressed: () async {
                      await Supabase.instance.client.auth.signOut();
                      if (mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const LoginPage()),
                          (route) => false,
                        );
                      }
                    },
                    icon: Icon(Icons.logout_rounded, color: Colors.red.shade400, size: 20),
                    label: Text(
                      'Çıkış Yap',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade400,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      backgroundColor: Colors.red.shade500.withOpacity(0.06),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileMenuItem({
    required IconData icon,
    required List<Color> iconGradient,
    required String title,
    String? statusText,
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF25372C).withOpacity(0.55) : Colors.white.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.6),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                // Squircle Icon container with custom gradient
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: iconGradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1B2E24),
                    ),
                  ),
                ),
                if (statusText != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      statusText,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white60 : Colors.grey.shade700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Icon(
                  Icons.chevron_right_rounded,
                  color: isDark ? Colors.white.withOpacity(0.4) : Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Bitki Seçim Bölümü ───
  Widget _buildPlantSelectionSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Ne Ekmek İstersiniz? 🌱',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white.withOpacity(0.92) : Colors.grey.shade800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Bir bitki seçin, nasıl yetiştirileceğini öğrenin ve sulama takibi yapın',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: isDark ? Colors.grey[500] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: WateringService.availablePlants.length,
            itemBuilder: (context, index) {
              final plant = WateringService.availablePlants[index];
              final record = _wateringRecords[plant.id];
              return _buildPlantCard(plant, record, isDark);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPlantCard(WateringPlant plant, WateringRecord? record, bool isDark) {
    final isOverdue = record?.isOverdue ?? false;
    final hasRecord = record != null;

    return GestureDetector(
      onTap: () async {
        await Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                PlantGrowingPage(plant: plant),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.05, 0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  )),
                  child: child,
                ),
              );
            },
            transitionDuration: const Duration(milliseconds: 400),
          ),
        );
        _loadWateringRecords();
      },
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.cardDark : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: hasRecord
                ? (isOverdue ? Colors.red.withOpacity(0.3) : AppTheme.primaryGreen.withOpacity(0.2))
                : Colors.grey.withOpacity(isDark ? 0.1 : 0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 6,
                  color: plant.gradientColors[0],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          plant.emoji,
                          style: const TextStyle(fontSize: 32),
                        ),
                        if (hasRecord)
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: isOverdue ? Colors.red.withOpacity(0.1) : AppTheme.primaryGreen.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isOverdue ? Icons.warning_rounded : Icons.water_drop,
                              color: isOverdue ? Colors.red : AppTheme.primaryGreen,
                              size: 14,
                            ),
                          ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      plant.turkishName,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? Colors.white : AppTheme.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      plant.scientificName,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                        color: isDark ? Colors.grey[500] : Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    if (hasRecord)
                      Text(
                        isOverdue
                            ? 'Susuz kaldı!'
                            : '${WateringService.formatDuration(record.timeRemaining)} kaldı',
                        style: GoogleFonts.poppins(
                          color: isOverdue ? Colors.red : AppTheme.primaryGreen,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else
                      Text(
                        'Takip edilmiyor',
                        style: GoogleFonts.poppins(
                          color: Colors.grey.shade500,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const SizedBox(height: 6),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAgriculturalStatusCard(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : const Color(0xFFFDF6E2), // Warm light honey cream
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? AppTheme.primaryGreen.withOpacity(0.2) : const Color(0xFFEAD5B3),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.wb_sunny_rounded,
                      color: Color(0xFFDE9E4E),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Bugünün Tavsiyesi',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppTheme.primaryGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Sabah saatlerinde sulama yapmak, buharlaşmayı azaltır ve bitkilerinizin gün boyu zinde kalmasını sağlar. 🌿',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark ? Colors.grey[300] : AppTheme.textPrimary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernActionBanner({
    required String title,
    required String subtitle,
    required IconData icon,
    required String badge,
    required List<Color> gradient,
    required Color badgeColor,
    required VoidCallback onTap,
    IconData? bgIcon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 125,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: gradient[0].withOpacity(0.3),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              if (bgIcon != null)
                Positioned(
                  right: -20,
                  bottom: -20,
                  child: Icon(
                    bgIcon,
                    size: 150,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (badge.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                badge,
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                          const Spacer(),
                          Text(
                            title,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: GoogleFonts.poppins(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 11,
                              height: 1.3,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(
                        icon,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getTranslatedTitle(HistoryRecord record) {
    String title = record.title;
    if (record.type == 'plant' && title.startsWith('Bitki Analizi - ')) {
      final plantEng = title.substring('Bitki Analizi - '.length);
      title = 'Bitki Analizi - ${_translatePlantName(plantEng)}';
    }
    return title;
  }

  String _translatePlantName(String name) {
    final lower = name.toLowerCase().trim();
    for (var entry in TFLitePlantService.plantCareMap.entries) {
      if (entry.key.toLowerCase() == lower ||
          lower.contains(entry.key.toLowerCase()) ||
          entry.key.toLowerCase().contains(lower)) {
        return entry.value.turkishName;
      }
    }
    return name;
  }

  String _translateDiseaseName(String disease) {
    final lower = disease.toLowerCase().replaceAll('_', ' ').replaceAll('  ', ' ').trim();
    if (lower.contains('healthy') || lower == 'sağlıklı' || lower == 'saglikli') {
      return 'Sağlıklı';
    }
    for (var entry in TFLitePlantService.diseaseInfoMap.entries) {
      final keyLower = entry.key.toLowerCase().replaceAll('_', ' ').replaceAll('  ', ' ');
      final parts = keyLower.split('___');
      final entryDiseaseName = parts.length > 1 ? parts.last : keyLower;
      
      if (entryDiseaseName == lower || 
          lower.contains(entryDiseaseName) || 
          entryDiseaseName.contains(lower)) {
        return entry.value.turkishName;
      }
    }
    return disease;
  }
}

