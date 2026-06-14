import 'package:flutter/material.dart';
import '../services/tflite_plant_service.dart';
import '../services/climate_service.dart';
import '../theme/app_theme.dart';

bool _isDarkMode(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark;
}

class PlantResultPage extends StatelessWidget {
  final PlantClassificationResult plantResult;
  final String cityName;
  final CityClimateData? climateData;

  const PlantResultPage({
    super.key,
    required this.plantResult,
    required this.cityName,
    this.climateData,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = _isDarkMode(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bitki Analiz Sonuçları'),
        backgroundColor: isDark ? AppTheme.cardDark : AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPlantIdentityCard(context),
            const SizedBox(height: 16),
            if (!plantResult.isHealthy && plantResult.diseaseInfo != null)
              ...[_buildDiseaseCard(context), const SizedBox(height: 16)],
            if (plantResult.isHealthy)
              ...[_buildHealthyCard(context), const SizedBox(height: 16)],
            if (climateData != null)
              ...[_buildClimateCard(context), const SizedBox(height: 16)],
            if (plantResult.careInfo != null)
              ...[_buildCareCard(context), const SizedBox(height: 16)],
            if (climateData != null && plantResult.careInfo != null)
              ...[_buildWateringCard(context), const SizedBox(height: 16)],
            if (plantResult.careInfo != null)
              ...[_buildTipsCard(context), const SizedBox(height: 16)],
          ],
        ),
      ),
    );
  }

  // ─── Bitki Kimlik Kartı ───
  Widget _buildPlantIdentityCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final care = plantResult.careInfo;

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
                    color: (plantResult.isHealthy ? Colors.green : Colors.red)
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    plantResult.isHealthy ? Icons.eco : Icons.bug_report,
                    color: plantResult.isHealthy ? Colors.green : Colors.red[700],
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        care?.turkishName ?? plantResult.plantName,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                      if (care != null)
                        Text(
                          care.scientificName,
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                _buildConfidenceBadge(),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: plantResult.isHealthy
                    ? Colors.green.withOpacity(0.1)
                    : Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: plantResult.isHealthy ? Colors.green : Colors.red,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    plantResult.isHealthy
                        ? Icons.check_circle
                        : Icons.warning_rounded,
                    size: 16,
                    color: plantResult.isHealthy ? Colors.green : Colors.red,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    plantResult.isHealthy
                        ? 'Sağlıklı'
                        : (plantResult.diseaseInfo?.turkishName ?? plantResult.diseaseName),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: plantResult.isHealthy ? Colors.green[800] : Colors.red[800],
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            if (care != null) ...[
              const SizedBox(height: 12),
              Text(
                care.description,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildConfidenceBadge() {
    final confidence = (plantResult.confidence * 100).toStringAsFixed(0);
    final color = plantResult.confidence > 0.8
        ? Colors.green
        : plantResult.confidence > 0.6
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

  // ─── Sağlıklı Bitki Kartı ───
  Widget _buildHealthyCard(BuildContext context) {
    final isDark = _isDarkMode(context);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? Colors.green[900]?.withOpacity(0.3) : Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.verified, color: Colors.green[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  'Bitkiniz Sağlıklı!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.green[300] : Colors.green[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Taranan bitkide herhangi bir hastalık belirtisi tespit edilmedi. '
              'Bitkinin sağlıklı kalması için aşağıdaki bakım önerilerine dikkat edin.',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Hastalık Kartı ───
  Widget _buildDiseaseCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final disease = plantResult.diseaseInfo!;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? Colors.red[900]?.withOpacity(0.3) : Colors.red[50],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bug_report, color: Colors.red[600], size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    disease.turkishName,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.red[300] : Colors.red[800],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getSeverityColor(disease.severity).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getSeverityColor(disease.severity)),
                  ),
                  child: Text(
                    disease.severity,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _getSeverityColor(disease.severity),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              disease.description,
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.grey[300] : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            _buildDiseaseSection(context, Icons.sick, 'Belirtiler', disease.symptoms, Colors.red),
            const SizedBox(height: 12),
            _buildDiseaseSection(context, Icons.science, 'Nedenler', disease.causes, Colors.orange),
            const SizedBox(height: 12),
            _buildDiseaseSection(context, Icons.healing, 'Tedavi', disease.treatments, Colors.blue),
            const SizedBox(height: 12),
            _buildDiseaseSection(context, Icons.shield, 'Önleme', disease.preventions, Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildDiseaseSection(
    BuildContext context,
    IconData icon,
    String title,
    List<String> items,
    MaterialColor color,
  ) {
    final isDark = _isDarkMode(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color[600]),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...items.map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 4, left: 24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.arrow_right, size: 16, color: color[400]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item,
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
    );
  }

  // ─── İklim Kartı ───
  Widget _buildClimateCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final climate = climateData!;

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
                  cityName,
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
                    climate.climateZone,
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
        Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  // ─── Sulama Öneri Kartı ───
  Widget _buildWateringCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final climate = climateData!;
    final watering = TFLitePlantService.getWateringRecommendation(
      plantName: plantResult.plantName,
      avgTemp: climate.avgTemperature,
      avgRainfall: climate.avgRainfall,
      avgHumidity: climate.avgHumidity,
      climateZone: climate.climateZone,
    );

    if (watering.isEmpty) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? Colors.cyan[900]?.withOpacity(0.3) : Colors.cyan[50],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.water_drop, color: Colors.cyan[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  'Sulama Önerileri — $cityName',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.cyan[900],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Konumunuzun iklim verilerine göre özelleştirilmiş sulama önerileri',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            _buildWateringRow(isDark, '💧 Genel Bilgi', watering['baseInfo'] ?? ''),
            _buildWateringRow(isDark, '⏱️ Temel Sıklık', watering['baseFrequency'] ?? ''),
            const Divider(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? Colors.cyan[800]?.withOpacity(0.3) : Colors.cyan[100]?.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark ? Colors.cyan[600]! : Colors.cyan[200]!,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📍 $cityName İçin Özel Öneriler',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.cyan[200] : Colors.cyan[800],
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildWateringRow(isDark, '🔄 Sıklık', watering['frequency'] ?? ''),
                  _buildWateringRow(isDark, '📏 Miktar', watering['amount'] ?? ''),
                  _buildWateringRow(isDark, '🚿 Yöntem', watering['method'] ?? ''),
                  _buildWateringRow(isDark, '🌦️ Mevsimsel Not', watering['seasonalNote'] ?? ''),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWateringRow(bool isDark, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: isDark ? Colors.cyan[300] : Colors.cyan[700],
            ),
          ),
          const SizedBox(height: 3),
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

  // ─── Bakım Bilgileri Kartı ───
  Widget _buildCareCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final care = plantResult.careInfo!;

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
                Icon(Icons.spa, color: Colors.green[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  'Bakım Bilgileri',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildCareRow(Icons.wb_sunny, 'Güneş', care.sunlight, Colors.amber),
            _buildCareRow(Icons.thermostat, 'Sıcaklık', care.temperature, Colors.red),
            _buildCareRow(Icons.water, 'Nem', care.humidity, Colors.blue),
            _buildCareRow(Icons.grass, 'Toprak', care.soilType, Colors.brown),
            _buildCareRow(Icons.science, 'Gübreleme', care.fertilization, Colors.purple),
            _buildCareRow(Icons.content_cut, 'Budama', care.pruning, Colors.teal),
          ],
        ),
      ),
    );
  }

  Widget _buildCareRow(IconData icon, String label, String value, MaterialColor color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: color[600]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: color[700])),
                const SizedBox(height: 2),
                Text(value, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── İpuçları Kartı ───
  Widget _buildTipsCard(BuildContext context) {
    final isDark = _isDarkMode(context);
    final care = plantResult.careInfo!;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isDark ? Colors.green[900]?.withOpacity(0.3) : Colors.green[50],
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.lightbulb, color: Colors.amber[600], size: 24),
                const SizedBox(width: 8),
                Text(
                  'Yetiştirme İpuçları',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...care.tips.map((tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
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
            if (care.commonDiseases.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                'Sık Görülen Hastalıklar:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: care.commonDiseases.map((d) => Chip(
                      avatar: Icon(Icons.bug_report, size: 14, color: Colors.red[400]),
                      label: Text(d, style: const TextStyle(fontSize: 12)),
                      backgroundColor: isDark ? Colors.grey[700] : Colors.red[50],
                    )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'düşük':
        return Colors.green;
      case 'orta':
        return Colors.orange;
      case 'orta-yüksek':
        return Colors.deepOrange;
      case 'yüksek':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }
}
