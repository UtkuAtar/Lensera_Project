import 'package:flutter/material.dart';
import '../services/tflite_soil_service.dart';
import '../services/tflite_plant_service.dart';
import '../theme/app_theme.dart';
import '../services/climate_service.dart';
import '../services/crop_recommendation_service.dart';
import '../services/history_service.dart';
import 'plant_result_page.dart';

// Helper function to check dark mode
bool _isDarkMode(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark;
}

class AnalysisResultPage extends StatefulWidget {
  // Toprak analizi sonuçları (opsiyonel)
  final SoilClassificationResult? soilResult;
  final CropRecommendationResult? cropResult;
  
  // Bitki analizi sonuçları (opsiyonel)
  final PlantClassificationResult? plantResult;
  final String? cityName;
  final CityClimateData? climateData;

  const AnalysisResultPage({
    super.key,
    this.soilResult,
    this.cropResult,
    this.plantResult,
    this.cityName,
    this.climateData,
  });

  @override
  State<AnalysisResultPage> createState() => _AnalysisResultPageState();
}

class _AnalysisResultPageState extends State<AnalysisResultPage> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _suggestions = [];
  bool _showSuggestions = false;
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  void _onSearchChanged(String query) {
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }
    
    final results = CropRecommendationService.searchCrops(query);
    setState(() {
      _suggestions = results;
      _showSuggestions = results.isNotEmpty;
    });
  }
  
  void _selectCrop(String cropName) {
    _searchController.text = cropName;
    setState(() {
      _showSuggestions = false;
    });
    _queryCrop(context, cropName);
  }

  @override
  Widget build(BuildContext context) {
    // Bitki analiz sonucu varsa PlantResultPage'e yönlendir
    if (widget.plantResult != null) {
      return PlantResultPage(
        plantResult: widget.plantResult!,
        cityName: widget.cityName ?? '',
        climateData: widget.climateData,
      );
    }

    // Toprak analiz sonuçları yoksa hata göster
    if (widget.soilResult == null || widget.cropResult == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hata')),
        body: const Center(child: Text('Analiz sonuçları bulunamadı.')),
      );
    }

    final isDark = _isDarkMode(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz Sonuçları'),
        backgroundColor: isDark ? AppTheme.cardDark : AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // TODO: Paylaşım fonksiyonu
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Paylaşım özelliği yakında eklenecek')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toprak Analizi Kartı
            _buildSoilAnalysisCard(context),
            const SizedBox(height: 16),
            
            // Bitki Sorgusu Kartı
            _buildQueryCropCard(context),
            const SizedBox(height: 16),
            
            // Önerilen Ürünler
            _buildClimateCard(context),
            const SizedBox(height: 16),
            
            // Toprak Özellikleri Kartı
            _buildSoilPropertiesCard(context),
            const SizedBox(height: 16),
            
            // Önerilen Ürünler
            _buildRecommendationsSection(context),
            const SizedBox(height: 16),
            
            // Önerilmeyen Ürünler
            if (widget.cropResult!.notRecommended.isNotEmpty)
              _buildNotRecommendedSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSoilAnalysisCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final props = widget.soilResult!.properties;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? Colors.grey[850] : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _getSoilColor(widget.soilResult!.soilType).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.grass,
                    color: _getSoilColor(widget.soilResult!.soilType),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Toprak Türü',
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      Text(
                        props.turkishName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildConfidenceBadge(context),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              props.description,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: props.characteristics.map((c) => Chip(
                label: Text(c, style: const TextStyle(fontSize: 12)),
                backgroundColor: isDark ? Colors.grey[700] : Colors.green[50],
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfidenceBadge(BuildContext context) {
    final confidence = (widget.soilResult!.confidence * 100).toStringAsFixed(0);
    final color = widget.soilResult!.confidence > 0.7 
        ? Colors.green 
        : widget.soilResult!.confidence > 0.5 
            ? Colors.orange 
            : Colors.red;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            '%$confidence',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQueryCropCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? Colors.grey[850] : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.search, color: Colors.blue[600], size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Bu bitkiyi yetiştirebilir miyim?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'Bitki adını yazın (ör: Domates, Buğday)',
                hintStyle: TextStyle(
                  color: isDark ? Colors.grey[500] : Colors.grey[400],
                ),
                prefixIcon: Icon(Icons.search, color: Colors.blue[600]),
                suffixIcon: _searchController.text.isNotEmpty 
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: isDark ? Colors.grey[700] : Colors.blue[50],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onChanged: _onSearchChanged,
              onSubmitted: (value) {
                if (value.isNotEmpty) {
                  _queryCrop(context, value);
                }
              },
            ),
            // Autocomplete önerileri
            if (_showSuggestions && _suggestions.isNotEmpty)
              Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey[800] : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark ? Colors.grey[700]! : Colors.grey[300]!,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: _suggestions.length,
                  itemBuilder: (context, index) {
                    final crop = _suggestions[index];
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        Icons.eco,
                        color: Colors.green[600],
                        size: 20,
                      ),
                      title: Text(
                        crop,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      onTap: () => _selectCrop(crop),
                    );
                  },
                ),
              ),
            const SizedBox(height: 12),
            // Hızlı seçim butonları
            Text(
              'Hızlı seçim:',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ['Domates', 'Buğday', 'Mısır', 'Patates', 'Biber', 'Üzüm'].map((crop) {
                return ActionChip(
                  avatar: const Icon(Icons.eco, size: 16),
                  label: Text(crop, style: const TextStyle(fontSize: 12)),
                  backgroundColor: isDark ? Colors.grey[700] : Colors.blue[50],
                  onPressed: () => _selectCrop(crop),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _queryCrop(BuildContext context, String cropName) {
    final isDark = _isDarkMode(context);
    final service = CropRecommendationService();
    
    final result = service.querySingleCrop(
      cropName: cropName,
      soilType: widget.cropResult!.soilType,
      soilProperties: widget.cropResult!.soilProperties,
      climate: widget.cropResult!.climate,
    );
    
    // Yetiştirme rehberini al
    final guide = CropRecommendationService.getGrowingGuide(cropName);
    
    // Sorguyu geçmişe kaydet
    _saveQueryToHistory(result, cropName);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? Colors.grey[900] : Colors.white,
        title: Row(
          children: [
            Icon(Icons.eco, color: Colors.green[600]),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                result.turkishName,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Uygunluk skoru
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _getScoreColor(result.score).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _getScoreColor(result.score).withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Uygunluk Oranı',
                            style: TextStyle(
                              color: isDark ? Colors.grey[300] : Colors.grey[700],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '%${(result.score * 100).toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: _getScoreColor(result.score),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: result.score,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getScoreColor(result.score),
                        ),
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Değerlendirme
                _buildQuerySection(
                  isDark: isDark,
                  icon: Icons.assessment,
                  title: 'Değerlendirme',
                  content: result.reason,
                ),
                
                // Yetiştirme ipuçları
                if (result.tips.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildQuerySection(
                    isDark: isDark,
                    icon: Icons.lightbulb,
                    title: 'Kısa İpuçları',
                    child: Column(
                      children: result.tips.map((tip) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.check, size: 16, color: Colors.green[400]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                tip,
                                style: TextStyle(
                                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                  ),
                ],
                
                // Detaylı yetiştirme rehberi
                if (guide != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? AppTheme.primaryGreen.withOpacity(0.15) : AppTheme.lightGreen,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? AppTheme.primaryGreen : const Color(0xFFC2E2CE),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.menu_book, color: AppTheme.primaryGreen),
                            const SizedBox(width: 8),
                            Text(
                              '📖 Yetiştirme Rehberi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.green[800],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        _buildGuideRow(isDark, '🌱 Ekim Zamanı', guide.plantingTime),
                        _buildGuideRow(isDark, '🌾 Hasat Zamanı', guide.harvestTime),
                        _buildGuideRow(isDark, '🏗️ Toprak Hazırlığı', guide.soilPreparation),
                        _buildGuideRow(isDark, '💧 Sulama', guide.wateringNeeds),
                        _buildGuideRow(isDark, '🧪 Gübreleme', guide.fertilization),
                        _buildGuideRow(isDark, '🐛 Zararlı Kontrolü', guide.pestControl),
                        _buildGuideRow(isDark, '✂️ Hasat İpuçları', guide.harvestingTips),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Kapat'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildQuerySection({
    required bool isDark,
    required IconData icon,
    required String title,
    String? content,
    Widget? child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: Colors.blue[600]),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (content != null)
          Text(
            content,
            style: TextStyle(
              color: isDark ? Colors.grey[300] : Colors.grey[700],
              fontSize: 14,
            ),
          ),
        if (child != null) child,
      ],
    );
  }
  
  Widget _buildGuideRow(bool isDark, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: isDark ? const Color(0xFF66BB6A) : AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              color: isDark ? Colors.grey[300] : Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }
  
  Future<void> _saveQueryToHistory(CropInfo result, String queriedCrop) async {
    final record = HistoryRecord(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '${result.turkishName} Sorgusu',
      subtitle: 'Uygunluk: %${(result.score * 100).toStringAsFixed(0)} - ${widget.cropResult!.cityName}',
      type: 'crop_query',
      date: DateTime.now(),
      data: {
        'crop_name': result.turkishName,
        'english_name': result.englishName,
        'score': result.score,
        'reason': result.reason,
        'city': widget.cropResult!.cityName,
        'soil_type': widget.soilResult!.soilType.name,
        'queried_text': queriedCrop,
      },
    );
    await HistoryService.addRecord(record);
  }

  Widget _buildClimateCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final climate = widget.cropResult!.climate;
    final seasonTr = CropRecommendationService.getSeasonTurkish(widget.cropResult!.season);
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? Colors.blue[900]?.withOpacity(0.3) : Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.blue[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  widget.cropResult!.cityName,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.blue[900],
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[600],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    seasonTr,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildClimateItem(Icons.thermostat, '${climate.avgTemperature.toStringAsFixed(1)}°C', 'Sıcaklık'),
                _buildClimateItem(Icons.water_drop, '${climate.avgRainfall.toStringAsFixed(0)} mm', 'Yağış'),
                _buildClimateItem(Icons.cloud, '%${climate.avgHumidity.toStringAsFixed(0)}', 'Nem'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClimateItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue[400], size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSoilPropertiesCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final props = widget.soilResult!.properties;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? Colors.grey[850] : Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.science, color: Colors.purple[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  'Tahmini Toprak Değerleri',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Bu değerler toprak türüne göre tahmini ortalama değerlerdir.',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 16),
            _buildPropertyRow('pH Değeri', props.ph.toStringAsFixed(1), _getPhColor(props.ph)),
            _buildPropertyRow('Azot (N)', '${props.nitrogen.toStringAsFixed(0)} mg/kg', Colors.green),
            _buildPropertyRow('Fosfor (P)', '${props.phosphorus.toStringAsFixed(0)} mg/kg', Colors.orange),
            _buildPropertyRow('Potasyum (K)', '${props.potassium.toStringAsFixed(0)} mg/kg', Colors.purple),
            _buildPropertyRow('Nem Kapasitesi', '%${(props.moisture * 100).toStringAsFixed(0)}', Colors.blue),
            _buildPropertyRow('Drenaj', '%${(props.drainage * 100).toStringAsFixed(0)}', Colors.teal),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationsSection(BuildContext context) {
    final isDark = _isDarkMode(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.recommend, color: Colors.green[600], size: 24),
            const SizedBox(width: 8),
            Text(
              'Önerilen Ürünler',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...widget.cropResult!.recommendations.asMap().entries.map((entry) {
          final index = entry.key;
          final crop = entry.value;
          return _buildCropCard(context, crop, index + 1, true);
        }),
      ],
    );
  }

  Widget _buildNotRecommendedSection(BuildContext context) {
    final isDark = _isDarkMode(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.not_interested, color: Colors.red[400], size: 24),
            const SizedBox(width: 8),
            Text(
              'Önerilmeyen Ürünler',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.grey[400] : Colors.grey[700],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...widget.cropResult!.notRecommended.map((crop) {
          return _buildCropCard(context, crop, null, false);
        }),
      ],
    );
  }

  Widget _buildCropCard(BuildContext context, CropInfo crop, int? rank, bool recommended) {
    final isDark = _isDarkMode(context);
    final scorePercent = (crop.score * 100).toStringAsFixed(0);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: recommended ? 3 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isDark 
          ? (recommended ? Colors.green[900]?.withOpacity(0.3) : Colors.grey[800])
          : (recommended ? Colors.green[50] : Colors.grey[100]),
      child: ExpansionTile(
        leading: rank != null
            ? CircleAvatar(
                backgroundColor: Colors.green[600],
                child: Text(
                  '$rank',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              )
            : CircleAvatar(
                backgroundColor: Colors.grey[400],
                child: const Icon(Icons.close, color: Colors.white, size: 20),
              ),
        title: Text(
          crop.turkishName,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        subtitle: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _getScoreColor(crop.score).withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '%$scorePercent uygunluk',
                style: TextStyle(
                  fontSize: 12,
                  color: _getScoreColor(crop.score),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (crop.reason.isNotEmpty) ...[
                  Text(
                    'Değerlendirme:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    crop.reason,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (crop.tips.isNotEmpty) ...[
                  Text(
                    'Yetiştirme İpuçları:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...crop.tips.map((tip) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.check_circle, size: 16, color: Colors.green[400]),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tip,
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getSoilColor(SoilType type) {
    switch (type) {
      case SoilType.alluvialSoil:
        return Colors.brown[400]!;
      case SoilType.blackSoil:
        return Colors.grey[800]!;
      case SoilType.lateriteSoil:
        return Colors.orange[700]!;
      case SoilType.redSoil:
        return Colors.red[700]!;
      case SoilType.yellowSoil:
        return Colors.amber[700]!;
      case SoilType.aridSoil:
        return Colors.brown[200]!;
      case SoilType.mountainSoil:
        return Colors.blueGrey[600]!;
      case SoilType.notSoil:
        return Colors.grey[500]!;
    }
  }

  Color _getPhColor(double ph) {
    if (ph < 5.5) return Colors.red;
    if (ph < 6.5) return Colors.orange;
    if (ph < 7.5) return Colors.green;
    if (ph < 8.5) return Colors.blue;
    return Colors.purple;
  }

  Color _getScoreColor(double score) {
    if (score >= 0.7) return Colors.green;
    if (score >= 0.5) return Colors.orange;
    return Colors.red;
  }
}
