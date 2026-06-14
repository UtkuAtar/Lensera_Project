import re

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/home_page.dart', 'r') as f:
    content = f.read()

# Add imports if missing
if "import '../services/tflite_soil_service.dart';" not in content:
    content = content.replace("import '../services/watering_service.dart';", "import '../services/watering_service.dart';\nimport '../services/tflite_soil_service.dart';\nimport '../services/crop_recommendation_service.dart';")

# 1. Update _showHistoryDetail mapping
target_map = '''                    if (record.data != null) ...[
                      ...record.data!.entries.map((entry) => 
                        _buildDetailRow(entry.key, entry.value.toString(), headerGradient.first, isDark)
                      ),
                    ],'''
replace_map = '''                    if (record.data != null) ...[
                      ...record.data!.entries.map((entry) => 
                        _buildDetailRow(entry.key, entry.value.toString(), headerGradient.first, isDark, record)
                      ),
                    ],'''
content = content.replace(target_map, replace_map)

# 2. Update _buildDetailRow signature and body
pattern_buildDetailRow = re.compile(r'  Widget _buildDetailRow\(String key, String value, Color themeColor, bool isDark\) {.*?    return Container\(\n      margin: const EdgeInsets\.only\(bottom: 12\),.*?      \),\n    \);\n  }', re.DOTALL)

replacement_buildDetailRow = '''  Widget _buildDetailRow(String key, String value, Color themeColor, bool isDark, [HistoryRecord? record]) {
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
            value,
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
  }'''

content = pattern_buildDetailRow.sub(replacement_buildDetailRow, content)

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/home_page.dart', 'w') as f:
    f.write(content)

