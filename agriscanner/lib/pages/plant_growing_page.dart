import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/watering_service.dart';
import '../theme/app_theme.dart';

class PlantGrowingPage extends StatefulWidget {
  final WateringPlant plant;

  const PlantGrowingPage({super.key, required this.plant});

  @override
  State<PlantGrowingPage> createState() => _PlantGrowingPageState();
}

class _PlantGrowingPageState extends State<PlantGrowingPage>
    with TickerProviderStateMixin {
  WateringRecord? _wateringRecord;
  bool _isLoading = true;
  Timer? _refreshTimer;
  late AnimationController _pulseController;
  late AnimationController _waterAnimController;
  late Animation<double> _waterAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _waterAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _waterAnim = CurvedAnimation(
      parent: _waterAnimController,
      curve: Curves.elasticOut,
    );

    _loadRecord();
    // Her dakika güncelle
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) _loadRecord();
    });
  }

  Future<void> _loadRecord() async {
    final record = await WateringService.getRecord(widget.plant.id);
    if (mounted) {
      setState(() {
        _wateringRecord = record;
        _isLoading = false;
      });
    }
  }

  Future<void> _waterPlant() async {
    _waterAnimController.forward(from: 0);

    await WateringService.waterPlant(widget.plant.id);
    await _loadRecord();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${widget.plant.emoji} ${widget.plant.turkishName} sulandı! '
                  '${widget.plant.wateringIntervalHours} saat sonra hatırlatma alacaksın.',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          backgroundColor: AppTheme.primaryGreen,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          duration: const Duration(seconds: 4),
        ),
      );
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _pulseController.dispose();
    _waterAnimController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: AppTheme.scaffoldGradientDecoration(isDark),
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(isDark),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    _buildWateringStatusCard(isDark),
                    const SizedBox(height: 20),
                    _buildDescriptionCard(isDark),
                    const SizedBox(height: 20),
                    _buildCareInfoCard(isDark),
                    const SizedBox(height: 20),
                    _buildTipsCard(isDark),
                    const SizedBox(height: 20),
                    _buildDiseasesCard(isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Sliver App Bar ───
  Widget _buildSliverAppBar(bool isDark) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: widget.plant.gradientColors[0],
      foregroundColor: Colors.white,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          widget.plant.turkishName,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Colors.white,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
              ),
            ],
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.plant.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // Dekoratif daireler
              Positioned(
                right: -30,
                top: -30,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                left: -20,
                bottom: -20,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              // Emoji
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.plant.emoji,
                        style: const TextStyle(fontSize: 40),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.plant.scientificName,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontStyle: FontStyle.italic,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Sulama Durumu Kartı ───
  Widget _buildWateringStatusCard(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    const Icon(Icons.water_drop, color: Colors.blue, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sulama Durumu',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      'Her ${widget.plant.wateringIntervalHours} saatte bir',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_isLoading)
            const CircularProgressIndicator()
          else if (_wateringRecord == null)
            _buildFirstWateringPrompt(isDark)
          else
            _buildWateringProgress(isDark),
          const SizedBox(height: 20),
          // Suladım butonu
          _buildWaterButton(isDark),
        ],
      ),
    );
  }

  // ─── İlk sulama istemi ───
  Widget _buildFirstWateringPrompt(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.amber.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, color: Colors.amber, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Henüz sulama kaydı yok. Bitkini suladığında aşağıdaki butona bas!',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: isDark ? Colors.amber[200] : Colors.amber[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Sulama ilerleme göstergesi ───
  Widget _buildWateringProgress(bool isDark) {
    final record = _wateringRecord!;
    final progress = record.progress;
    final isOverdue = record.isOverdue;

    return Column(
      children: [
        // Dairesel ilerleme göstergesi
        SizedBox(
          height: 120,
          width: 120,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 120,
                width: 120,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 10,
                  backgroundColor: isDark
                      ? Colors.grey[800]
                      : Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isOverdue
                        ? Colors.red
                        : progress > 0.75
                            ? Colors.orange
                            : AppTheme.primaryGreen,
                  ),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isOverdue
                        ? Icons.warning_rounded
                        : Icons.water_drop,
                    color: isOverdue ? Colors.red : Colors.blue,
                    size: 24,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    isOverdue ? 'Gecikme!' : '${(progress * 100).toInt()}%',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isOverdue
                          ? Colors.red
                          : (isDark ? Colors.white : Colors.black87),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Zaman bilgileri
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildTimeInfo(
              icon: Icons.history,
              label: 'Son Sulama',
              value: WateringService.formatDuration(
                  DateTime.now().difference(record.lastWatered)),
              suffix: 'önce',
              color: Colors.blue,
              isDark: isDark,
            ),
            Container(
              height: 40,
              width: 1,
              color: isDark ? Colors.grey[700] : Colors.grey[300],
            ),
            _buildTimeInfo(
              icon: isOverdue ? Icons.warning : Icons.schedule,
              label: isOverdue ? 'Gecikme' : 'Kalan Süre',
              value: isOverdue
                  ? WateringService.formatDuration(record.timeOverdue)
                  : WateringService.formatDuration(record.timeRemaining),
              suffix: isOverdue ? 'geçti' : 'kaldı',
              color: isOverdue ? Colors.red : AppTheme.primaryGreen,
              isDark: isDark,
            ),
          ],
        ),
        if (isOverdue) ...[
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(
                      0.1 + (_pulseController.value * 0.1)),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.withOpacity(0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.notification_important,
                        color: Colors.red, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Bitkin susuz kaldı! Hemen sula!',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ],
    );
  }

  Widget _buildTimeInfo({
    required IconData icon,
    required String label,
    required String value,
    required String suffix,
    required Color color,
    required bool isDark,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: Colors.grey[500],
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        Text(
          suffix,
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ─── Suladım Butonu ───
  Widget _buildWaterButton(bool isDark) {
    return ScaleTransition(
      scale: Tween<double>(begin: 1.0, end: 1.15).animate(_waterAnim),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton.icon(
          onPressed: _waterPlant,
          icon: const Icon(Icons.water_drop, size: 24),
          label: Text(
            '💧 Suladım!',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            elevation: 4,
            shadowColor: Colors.blue.withOpacity(0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Açıklama Kartı ───
  Widget _buildDescriptionCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          collapsedIconColor: isDark ? Colors.white : Colors.black87,
          iconColor: AppTheme.primaryGreen,
          tilePadding: const EdgeInsets.all(20),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryGreen.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.menu_book_rounded,
                    color: AppTheme.primaryGreen, size: 24),
              ),
              const SizedBox(width: 14),
              Text(
                'Nasıl Yetiştirilir?',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.plant.growingDescription,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      height: 1.6,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.water_drop, color: Colors.blue, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.plant.wateringDescription,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: isDark ? Colors.blue[200] : Colors.blue[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildCareInfoCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          collapsedIconColor: isDark ? Colors.white : Colors.black87,
          iconColor: Colors.teal,
          tilePadding: const EdgeInsets.all(20),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.teal.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child:
                    const Icon(Icons.spa_rounded, color: Colors.teal, size: 24),
              ),
              const SizedBox(width: 14),
              Text(
                'Bakım Bilgileri',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCareRow(Icons.wb_sunny_rounded, 'Güneş',
                      widget.plant.sunlight, Colors.amber, isDark),
                  _buildCareRow(Icons.thermostat, 'Sıcaklık',
                      widget.plant.temperature, Colors.red, isDark),
                  _buildCareRow(Icons.water, 'Nem', widget.plant.humidity,
                      Colors.blue, isDark),
                  _buildCareRow(Icons.grass, 'Toprak', widget.plant.soilType,
                      Colors.brown, isDark),
                  _buildCareRow(Icons.science_rounded, 'Gübreleme',
                      widget.plant.fertilization, Colors.purple, isDark),
                  _buildCareRow(Icons.content_cut, 'Budama',
                      widget.plant.pruning, Colors.teal, isDark),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildCareRow(
      IconData icon, String label, String value, Color color, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── İpuçları Kartı ───
  Widget _buildTipsCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.green[900]?.withOpacity(0.3)
            : Colors.green[50],
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.green.withOpacity(0.2)
              : Colors.green.withOpacity(0.15),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          collapsedIconColor: isDark ? Colors.white : Colors.black87,
          iconColor: Colors.amber[700],
          tilePadding: const EdgeInsets.all(20),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.lightbulb, color: Colors.amber[700], size: 24),
              ),
              const SizedBox(width: 14),
              Text(
                'Yetiştirme İpuçları',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: widget.plant.tips.asMap().entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${entry.key + 1}',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            entry.value,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: isDark ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildDiseasesCard(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? Colors.red[900]?.withOpacity(0.2)
            : Colors.red[50],
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.red.withOpacity(0.2)
              : Colors.red.withOpacity(0.15),
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          collapsedIconColor: isDark ? Colors.white : Colors.black87,
          iconColor: Colors.red[600],
          tilePadding: const EdgeInsets.all(20),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.bug_report, color: Colors.red[600], size: 24),
              ),
              const SizedBox(width: 14),
              Text(
                'Sık Görülen Hastalıklar',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bu bitkide sık görülen hastalıklara karşı dikkatli olun:',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.plant.commonDiseases.map((disease) {
                      return InkWell(
                        onTap: () => _showDiseaseDetailDialog(context, disease),
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.red.withOpacity(0.15)
                                : Colors.red.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.red.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.warning_amber,
                                  size: 14, color: Colors.red[400]),
                              const SizedBox(width: 6),
                              Text(
                                disease,
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isDark ? Colors.red[200] : Colors.red[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showDiseaseDetailDialog(BuildContext context, String diseaseName) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final detail = _diseaseDatabase[diseaseName] ?? const _DiseaseDetail(
      description: 'Bu hastalık hakkında detaylı bilgi bulunmamaktadır.',
      symptoms: 'Spesifik belirtiler kayıtlı değil.',
      treatment: 'Spesifik tedavi yöntemi kayıtlı değil. Yerel tarım danışmanlarına başvurun.',
    );

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF25372C), const Color(0xFF1B2A21)]
                    : [const Color(0xFFFFFDF9), const Color(0xFFF0F7F2)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.5 : 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(
                color: isDark ? Colors.white.withOpacity(0.08) : AppTheme.primaryGreen.withOpacity(0.12),
                width: 1.5,
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.red.withOpacity(0.15) : Colors.red.withOpacity(0.06),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(28),
                          topRight: Radius.circular(28),
                        ),
                        border: Border(
                          bottom: BorderSide(
                            color: isDark ? Colors.red.withOpacity(0.2) : Colors.red.withOpacity(0.1),
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.bug_report_rounded,
                              color: Colors.red[400],
                              size: 36,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            diseaseName,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.red[900],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionHeader(
                            icon: Icons.info_outline_rounded,
                            title: 'Nedir?',
                            color: Colors.blue,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            detail.description,
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              height: 1.5,
                              color: isDark ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildSectionHeader(
                            icon: Icons.warning_amber_rounded,
                            title: 'Belirtiler',
                            color: Colors.orange,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.orange.withOpacity(0.08) : Colors.orange.shade50.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark ? Colors.orange.withOpacity(0.2) : Colors.orange.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              detail.symptoms,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                height: 1.5,
                                color: isDark ? Colors.grey[300] : Colors.grey[700],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildSectionHeader(
                            icon: Icons.check_circle_outline_rounded,
                            title: 'Çözüm & Tedavi',
                            color: AppTheme.primaryGreen,
                            isDark: isDark,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? AppTheme.primaryGreen.withOpacity(0.08) : AppTheme.lightGreen.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isDark ? AppTheme.primaryGreen.withOpacity(0.2) : AppTheme.primaryGreen.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              detail.treatment,
                              style: GoogleFonts.poppins(
                                fontSize: 13,
                                height: 1.5,
                                color: isDark ? Colors.grey[300] : Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryGreen,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'Kapat',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
      ],
    );
  }
}

class _DiseaseDetail {
  final String description;
  final String symptoms;
  final String treatment;

  const _DiseaseDetail({
    required this.description,
    required this.symptoms,
    required this.treatment,
  });
}

const Map<String, _DiseaseDetail> _diseaseDatabase = {
  'Elma Karalekesi': _DiseaseDetail(
    description: 'Venturia inaequalis mantarının neden olduğu, elma ağaçlarında en yaygın ve en çok ekonomik zarar veren mantar hastalığıdır.',
    symptoms: 'Yapraklarda ve meyvelerde önce zeytin yeşili, daha sonra koyulaşan kahverengi-siyah kadifemsi lekeler oluşur. Yaprakların erken dökülmesine ve meyvelerin şeklinin bozulup çatlamasına yol açar.',
    treatment: 'Sonbaharda dökülen yapraklar toplanıp yakılmalı veya gömülmelidir. İlkbaharda tomurcuklar patlamadan önce ve çiçek taç yaprakları döküldükten sonra uygun fungusitlerle (bakırlı ilaçlar vb.) ilaçlama yapılmalıdır.',
  ),
  'Siyah Çürüklük': _DiseaseDetail(
    description: 'Physalospora obtusa mantarının neden olduğu, elmanın yaprak, meyve ve dallarında çürümelere yol açan bir hastalıktır.',
    symptoms: 'Meyvelerde halka şeklinde genişleyen kahverengi-siyah lekeler ve çürümeler oluşur. Dallar üzerinde kanser benzeri yaralar gelişebilir. Yapraklarda ise "kurşun deliği" şeklinde lekeler görülür.',
    treatment: 'Bulaşık dallar sağlıklı dokudan itibaren budanmalı ve imha edilmelidir. Yara yerleri aşı macunu ile kapatılmalıdır. Kimyasal ilaçlama programına uyulmalıdır.',
  ),
  'Sedir-Elma Pası': _DiseaseDetail(
    description: 'Gymnosporangium juniperi-virginianae mantarının neden olduğu, gelişimi için ardıç/sedir ağaçları ile elma ağaçlarına ihtiyaç duyan iki konukçulu bir pas hastalığıdır.',
    symptoms: 'Yapraklarda parlak turuncu, sarımsı lekeler oluşur. Bu lekelerin alt kısmında daha sonra fincan şeklinde uzantılar meydana gelir. Meyvelerde de şekil bozukluğu yapabilir.',
    treatment: 'Elma bahçelerinin yakınında ardıç/sedir ağaçları bulundurulmamalıdır. Erken ilkbaharda koruyucu pas ilaçları ile ilaçlama yapılmalıdır.',
  ),
  'Külleme': _DiseaseDetail(
    description: 'Yapraklar, çiçekler ve genç sürgünler üzerinde gelişen, bitkinin fotosentez gücünü azaltan yaygın bir mantar (fungus) hastalığıdır.',
    symptoms: 'Yaprakların ve sürgünlerin üst yüzeyinde beyaz, unsu, pudra benzeri lekeler ve tabakalar oluşur. Enfekte olan yapraklar kıvrılır, kurur ve vaktinden önce dökülür.',
    treatment: 'Hastalıklı bitki kısımları budanarak imha edilmelidir. Bitkiler arasında hava akımı sağlanmalı ve aşırı nem önlenmelidir. Belirtiler görüldüğünde kükürt bazlı veya uygun sistemik külleme ilaçları uygulanmalıdır.',
  ),
  'Botrytis': _DiseaseDetail(
    description: 'Botrytis cinerea fungusunun neden olduğu, yüksek nemde hızla yayılan gri küf hastalığıdır.',
    symptoms: 'Çiçeklerde, meyvelerde ve genç sürgünlerde gri renkli, pamuksu mantar tabakası (küf) oluşur. Meyveler yumuşar ve çürür.',
    treatment: 'Bitkiler arasında iyi hava sirkülasyonu sağlanmalı, aşırı azottan kaçınılmalıdır. Sulama sabah saatlerinde damlama yöntemiyle yapılmalıdır. Gerekirse çiçeklenme döneminde ilaçlama yapılmalıdır.',
  ),
  'Antraknozu': _DiseaseDetail(
    description: 'Colletotrichum funguslarının neden olduğu, meyvelerde çökmelere ve hasat sonrası çürümeye yol açan mantar hastalığıdır.',
    symptoms: 'Olgun meyvelerde yumuşama, çökme ve turuncu/pembe spor kitleleri oluşur. Sürgünlerde kahverengi lekeler ve kurumalar görülebilir.',
    treatment: 'Dayanıklı çeşitler seçilmeli, hastalıklı sürgünler budanıp imha edilmelidir. Hasat sonrası hızlı soğutma yapılmalıdır. Yağmurlu dönemlerde koruyucu ilaçlama önerilir.',
  ),
  'Kök Çürüklüğü': _DiseaseDetail(
    description: 'Phytophthora cinnamomi oomisetinin (su küfü) neden olduğu, aşırı ıslak topraklarda kökleri çürüten tehlikeli bir hastalıktır.',
    symptoms: 'Yapraklar sararır, kızarır ve solar. Kökler kahverengileşir, çürür ve lif lif ayrılır. Bitki gelişimi tamamen durur ve kurur.',
    treatment: 'Toprak drenajı mükemmel olmalıdır. Süzek ve yüksek sırtlara dikim yapılmalıdır. Aşırı sulamadan kesinlikle kaçınılmalıdır. Fungusit uygulamaları yapılabilir.',
  ),
  'Yaprak Delici': _DiseaseDetail(
    description: 'Wilsonomyces carpophilus fungusunun neden olduğu, yapraklarda delikler açan bir mantar hastalığıdır.',
    symptoms: 'Yapraklarda önce kırmızımsı-kahverengi lekeler oluşur, daha sonra bu lekeli kısımlar dökülerek yaprakta delikler ("saçma deliği") bırakır.',
    treatment: 'Sonbaharda yaprak dökümünden sonra ve ilkbaharda tomurcuklar patlamadan önce bakırlı ilaçlarla (Bordo bulamacı) ilaçlama yapılmalıdır.',
  ),
  'Kiraz Sineği': _DiseaseDetail(
    description: 'Rhagoletis cerasi adlı sineğin meyvelere yumurta bırakarak kurtlanmaya yol açtığı en önemli kiraz zararlısıdır.',
    symptoms: 'Meyveler üzerinde sineğin iğne soktuğu küçük delikler görülür. Meyve içinde beyaz renkli larvalar (kurtlar) beslenerek meyveyi yumuşatır ve çürütür.',
    treatment: 'Sarı yapışkan tuzaklar asılarak sinek uçuşu takip edilmelidir. İlk sinek uçuşundan sonra uygun insektisitlerle ilaçlama yapılmalıdır. Hasat sonrası dökülen meyveler toplanıp yok edilmelidir.',
  ),
  'Monilya': _DiseaseDetail(
    description: 'Monilinia laxa mantarının çiçek, sürgün ve meyveleri kuruttuğu yaygın bir taş çekirdekli meyve hastalığıdır.',
    symptoms: 'Çiçekler aniden solar ve kurur. Meyveler kahverengileşerek çürür ve ağaç üzerinde kuruyarak büzüşmüş "mumya" meyvelere dönüşür.',
    treatment: 'Ağaç üzerindeki mumyalaşmış meyveler ve kuruyan dallar budanıp yakılmalıdır. Çiçeklenme başlangıcında ve tam çiçeklenmede monilya ilaçlaması yapılmalıdır.',
  ),
  'Cercospora Yaprak Lekesi': _DiseaseDetail(
    description: 'Cercospora zeae-maydis fungusunun neden olduğu, yapraklarda yaygın lekelere yol açan bir mantar hastalığıdır.',
    symptoms: 'Yaprak damarları arasında dikdörtgen şeklinde, grimsi-kahverengi lekeler oluşur. İleri aşamada tüm yaprak kuruyabilir.',
    treatment: 'Dayanıklı çeşitler tercih edilmeli, münavebe (ürün rotasyonu) uygulanmalı ve hasat sonrası tarladaki bitki artıkları derin sürümle toprağa gömülmelidir. Gerekirse fungusit kullanılır.',
  ),
  'Pas Hastalığı': _DiseaseDetail(
    description: 'Puccinia sorghi fungusunun neden olduğu, yapraklarda pas rengi püstüller oluşturan mantar hastalığıdır.',
    symptoms: 'Yaprakların her iki yüzeyinde de küçük, tarçın kahverengisi renginde, tozlu püstüller (spor yığınları) oluşur. Yapraklar erken kurur.',
    treatment: 'Dayanıklı hibrit tohumlar kullanılmalıdır. Aşırı nemli ve sıcak dönemlerde koruyucu veya sistemik pas ilaçları tercih edilebilir.',
  ),
  'Kuzey Yaprak Yanıklığı': _DiseaseDetail(
    description: 'Exserohilum turcicum fungusunun neden olduğu, yapraklarda geniş yanık lekeleri oluşturan mantar hastalığıdır.',
    symptoms: 'Yapraklarda büyük, puro veya mekik şeklinde, grimsi-yeşil veya kahverengi lekeler belirir. Nemli havalarda lekelerin üzerinde koyu renkli küf tabakası oluşur.',
    treatment: 'Dayanıklı çeşit seçimi en etkili yöntemdir. Hasat artıkları temizlenmeli ve münavebe yapılmalıdır. Ciddi enfeksiyonlarda ilaçlama yapılır.',
  ),
  'Koçan Kurdu': _DiseaseDetail(
    description: 'Helicoverpa armigera veya Sesamia nonagrioides larvalarının mısır sapı ve koçanına girerek zarar verdiği önemli bir haşeredir.',
    symptoms: 'Saplarda delikler ve talaş benzeri dışkılar görülür. Koçan püsküllerinde ve tanelerinde kemirme izleri ve kurtlar bulunur. Sap kırılmaları yaşanır.',
    treatment: 'Erken ekim yapılmalı, tarla derin sürülmelidir. Zararlı yoğunluğu takip edilerek koçan püskülü döneminde uygun insektisitlerle mücadele edilmelidir.',
  ),
  'Erken Yaprak Yanıklığı': _DiseaseDetail(
    description: 'Alternaria solani fungusunun neden olduğu, yaprak ve meyvelerde halkalı lekeler yapan yaygın bir hastalıktır.',
    symptoms: 'Alt yapraklarda hedef tahtasına benzeyen, iç içe geçmiş halkalar içeren kahverengi-siyah lekeler oluşur. İlerledikçe yaprak sararır ve dökülür.',
    treatment: 'Bitkilerin alt yaprakları budanmalı ve toprağa değmesi engellenmelidir. Damlama sulama kullanılmalıdır. Bakırlı ilaçlar veya sistemik fungusitlerle ilaçlama yapılmalıdır.',
  ),
  'Mildiyö (Geç Yanıklık)': _DiseaseDetail(
    description: 'Phytophthora infestans oomisetinin serin ve nemli havalarda hızla yaydığı, tüm bitkiyi çökertebilen tehlikeli bir hastalıktır.',
    symptoms: 'Yapraklarda geniş, düzensiz sulu lekeler oluşur. Yaprağın alt yüzünde beyaz küf tabakası görülür. Meyveler büyük, sert, kahverengi lekeler oluşur.',
    treatment: 'Nem kontrol altında tutulmalı, sık dikimden kaçınılmalıdır. Hastalık belirtileri görülmeden önce veya ilk belirtilerle birlikte sistemik mildiyö ilaçları uygulanmalıdır.',
  ),
  'Yaprak Küfü': _DiseaseDetail(
    description: 'Fulvia fulva fungusunun özellikle seralarda yüksek nemde yol açtığı bir hastalıktır.',
    symptoms: 'Yaşlı yaprakların üst yüzeyinde sarımtırak lekeler, alt yüzeyinde ise zeytin yeşili/kahverengi kadifemsi küf tabakası oluşur.',
    treatment: 'Sera nemini %70\'in altında tutmak için havalandırma yapılmalıdır. Sık dikimden kaçınılmalı ve koruyucu fungusit uygulanmalıdır.',
  ),
  'Zeytin Halkalı Leke Hastalığı': _DiseaseDetail(
    description: 'Spilocaea oleagina fungusunun neden olduğu, zeytin yapraklarında halka şeklinde lekeler oluşturan ve yaprak dökümüne yol açan en önemli hastalıktır.',
    symptoms: 'Yaprakların üst yüzeyinde koyu gri-siyah renkte, etrafı sarı halkayla çevrili dairesel lekeler ("kuş gözü") oluşur. Enfekte olan yapraklar dökülür ve ağaç zayıflar.',
    treatment: 'Ağaçlar hava alacak şekilde budanmalıdır. İlkbahar ve sonbahar yağışlarından önce (özellikle sürgün verilerken) bakırlı ilaçlarla (Bordo bulamacı) ilaçlama yapılmalıdır.',
  ),
  'Zeytin Dal Kanseri': _DiseaseDetail(
    description: 'Pseudomonas savastanoi bakterisinin neden olduğu, ağaç gövde ve dallarında urlar oluşturan bulaşıcı bir hastalıktır.',
    symptoms: 'Dal ve gövdelerde küçük, pürüzlü, kahverengi urlar (kanserler) oluşur. Dallarda kuruma ve verim kaybına neden olur. Genellikle don ve dolu yaralarından bulaşır.',
    treatment: 'Don ve dolu hasarlarından sonra hemen bakırlı ilaçlama yapılmalıdır. Budama aletleri dezenfekte edilmeli, urlu dallar kesilip yakılmalı ve yara yerlerine aşı macunu sürülmelidir.',
  ),
  'Zeytin Sineği': _DiseaseDetail(
    description: 'Bactrocera oleae sineğinin meyvelere yumurta bırakarak kurtlanmaya ve asit oranının yükselmesine neden olduğu en büyük zeytin zararlısıdır.',
    symptoms: 'Meyveler üzerinde sineğin vurduğu küçük üçgen şeklinde delikler görülür. Larvalar meyve etinde beslenerek meyvenin çürümesine ve dökülmesine yol açar.',
    treatment: 'Tuzaklar asılarak sinek popülasyonu izlenmelidir. Kimyasal mücadele, meyvelerin zeytin sineği vuruşuna hassas hale geldiği yaz sonu - sonbahar döneminde yapılır.',
  ),
  'Biber Küllemesi': _DiseaseDetail(
    description: 'Leveillula taurica fungusunun sıcak ve kuru havalarda biber yapraklarında kuruma yapan mantar hastalığıdır.',
    symptoms: 'Yaprakların üstünde sarı lekeler, alt yüzeyinde unsu beyaz tabakalar belirir. Yapraklar zamanla kurur ve dökülür, bu da meyvelerin güneş yanıklığına maruz kalmasına yol açar.',
    treatment: 'Seralar iyi havalandırılmalı, damlama sulama tercih edilmelidir. Hastalığın ilk belirtilerinde sistemik veya kükürtlü ilaçlar uygulanmalıdır.',
  ),
  'Kök Boğazı Çürüklüğü': _DiseaseDetail(
    description: 'Phytophthora capsici oomisetinin toprak seviyesindeki kök boğazını çürüterek ani solmalara yol açtığı tehlikeli bir hastalıktır.',
    symptoms: 'Kök boğazında koyu kahverengi/siyah ıslak lekeler oluşur. Bitki aniden solar, yaprakları kurumadan yeşil halde solar ve çöker.',
    treatment: 'Karık usulü sulamadan kaçınılmalı, damlama sulama ve sırta dikim yapılmalıdır. Toprak aşırı ıslak tutulmamalıdır. Toprak ilaçlaması yapılabilir.',
  ),
  'Biber Mozaik Virüsü': _DiseaseDetail(
    description: 'Tütün Mozaik Virüsü veya Hıyar Mozaik Virüsü gibi virüslerin yapraklarda lekelenme ve şekil bozukluğu yaptığı sistemik bir hastalıktır.',
    symptoms: 'Yapraklarda açık-koyu yeşil mozaik lekeleri, büzüşmeler, kabarcıklar ve şekil bozuklukları görülür. Bitki bodur kalır, meyveler küçük ve alacalı olur.',
    treatment: 'Virüsün kimyasal tedavisi yoktur. Vektör böceklerle (yaprak bitleri vb.) mücadele edilmeli, hastalıklı bitkiler sökülüp yakılmalı ve dayanıklı çeşit ekilmelidir.',
  ),
  'Buğday Rastığı': _DiseaseDetail(
    description: 'Ustilago tritici fungusunun başakları kömür gibi siyah spor kitlesine dönüştürdüğü tohum kaynaklı bir hastalıktır.',
    symptoms: 'Başaklar normal tane yerine tamamen siyah, tozlu spor kütleleriyle kaplanır. Hasat döneminde başaklar bomboş kalır ve rüzgarla dağılır.',
    treatment: 'En etkili yöntem sertifikalı ve ilaçlanmış tohum kullanmaktır. Ekim öncesi tohumlar uygun sistemik fungusitlerle ilaçlanmalıdır.',
  ),
  'Sarı Pas': _DiseaseDetail(
    description: 'Serin ve nemli ilkbahar aylarında buğday yapraklarında çizgisel sarı lekeler oluşturan ve verimi yüksek oranda düşüren pas hastalığıdır.',
    symptoms: 'Yapraklarda damarlara paralel olarak uzanan, makine dikişi şeklinde dizilmiş limon sarısı veya turuncu renkli püstüller (noktalar) oluşur.',
    treatment: 'Dayanıklı çeşitler tercih edilmeli, sık ekimden ve aşırı azotlu gübrelemeden kaçınılmalıdır. Hastalık belirtileri görüldüğünde sistemik pas ilaçları uygulanmalıdır.',
  ),
  'Septoria Yaprak Lekesi': _DiseaseDetail(
    description: 'Septoria tritici fungusunun yaprakları kurutarak fotosentez alanını azaltan önemli bir mantar hastalığıdır.',
    symptoms: 'Alt yapraklardan başlayarak yukarı doğru yayılan, kenarları koyu, ortası saman sarısı renginde eliptik lekeler oluşur. Lekelerin üzerinde siyah küçük noktacıklar (piknidler) görülür.',
    treatment: 'Dayanıklı çeşitlerin ekilmesi, münavebe yapılması ve aşırı azotlu gübrelemeden kaçınılması gerekir. Erken ilkbaharda veya yağışlı dönemlerde ilaçlama yapılmalıdır.',
  ),
  'Kök ve Kökboğazı Çürüklüğü': _DiseaseDetail(
    description: 'Fusarium, Bipolaris veya Rhizoctonia türü mantarların kök ve kök boğazı boğumlarında çürümeler yaparak başakların boş kalmasına yol açtığı hastalıktır.',
    symptoms: 'Köklerde ve kök boğazı boğumlarında kahverengi-siyah lekeler ve çürümeler oluşur. Bitki boyu kısalır, başaklar erken sararır ve taneler buruşuk veya boş kalır.',
    treatment: 'Münavebe (rotasyon) uygulanmalı, anızlar iyi yönetilmeli, tohum ilaçlaması kesinlikle yapılmalı ve drenaj iyi olmalıdır.',
  ),
};

