import re

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/plant_growing_page.dart', 'r') as f:
    content = f.read()

# 1. Reduce expandedHeight
content = content.replace('expandedHeight: 220,', 'expandedHeight: 120,')

# 2. Make the header contents smaller to fit 120 height
header_target = '''              // Emoji
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Text(
                      widget.plant.emoji,
                      style: const TextStyle(fontSize: 64),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.plant.scientificName,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),'''

header_replacement = '''              // Emoji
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
              ),'''

content = content.replace(header_target, header_replacement)

# Helper function to convert a standard card to ExpansionTile
def replace_card(method_name, original_body, new_body):
    pattern = rf"(Widget {method_name}\(bool isDark\) {{)(.*?)(}})"
    # We will just replace the whole method body
    pass

# We can replace with regex since we know the method names
def replace_method(name, replacement):
    global content
    pattern = rf"Widget {name}\(bool isDark\) {{(.*?)(?=\n  Widget _build|\n  void _showDisease)"
    content = re.sub(pattern, replacement, content, flags=re.DOTALL)

desc_replacement = '''Widget _buildDescriptionCard(bool isDark) {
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
  }'''

care_replacement = '''Widget _buildCareInfoCard(bool isDark) {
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
  }'''

tips_replacement = '''Widget _buildTipsCard(bool isDark) {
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
  }'''

disease_replacement = '''Widget _buildDiseasesCard(bool isDark) {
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
  }'''

replace_method('_buildDescriptionCard', desc_replacement)
replace_method('_buildCareInfoCard', care_replacement)
replace_method('_buildTipsCard', tips_replacement)
replace_method('_buildDiseasesCard', disease_replacement)

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/plant_growing_page.dart', 'w') as f:
    f.write(content)

