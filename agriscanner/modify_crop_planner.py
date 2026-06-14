import re

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/crop_planner_page.dart', 'r') as f:
    content = f.read()

# 1. Update Soil Selection onTap
soil_ontap_target = '''            onTap: () {
              setState(() {
                _selectedSoil = soil;
                _selectedCrop = null; // Toprak değişince ürünü sıfırla
              });
            },'''
soil_ontap_replace = '''            onTap: () {
              setState(() {
                _selectedSoil = soil;
                _selectedCrop = null; // Toprak değişince ürünü sıfırla
              });
              // Auto advance
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  setState(() => _currentStep = 1);
                }
              });
            },'''
content = content.replace(soil_ontap_target, soil_ontap_replace)

# 2. Update Crop Selection onTap
crop_ontap_target = '''                onTap: () {
                  setState(() {
                    _selectedCrop = crop;
                  });
                },'''
crop_ontap_replace = '''                onTap: () {
                  setState(() {
                    _selectedCrop = crop;
                  });
                  // Auto advance
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (mounted) {
                      setState(() => _currentStep = 2);
                    }
                  });
                },'''
content = content.replace(crop_ontap_target, crop_ontap_replace)

# 3. Update Guide Section Header to include a Back Button
guide_section_target = '''        Center(
          child: Text(
            '${_selectedCrop!.turkishName} Yetiştirme Rehberi',
            style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),'''
guide_section_replace = '''        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              onPressed: () {
                setState(() => _currentStep = 1);
              },
            ),
            Expanded(
              child: Center(
                child: Text(
                  '${_selectedCrop!.turkishName} Yetiştirme Rehberi',
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 48), // Balance for centering
          ],
        ),'''
content = content.replace(guide_section_target, guide_section_replace)

# 4. Update Guide Card to ExpansionTile
guide_card_target = '''  Widget _buildGuideCard(String title, String content, IconData icon, bool isDark) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.primaryGreen, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(content, style: TextStyle(color: isDark ? Colors.grey[300] : Colors.grey[700])),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }'''
guide_card_replace = '''  Widget _buildGuideCard(String title, String content, IconData icon, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          iconColor: AppTheme.primaryGreen,
          collapsedIconColor: isDark ? Colors.white54 : Colors.black54,
          title: Row(
            children: [
              Icon(icon, color: AppTheme.primaryGreen, size: 24),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(56, 0, 16, 16), // align with text
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  content,
                  style: TextStyle(
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }'''
content = content.replace(guide_card_target, guide_card_replace)

# Ensure "Zararlı Kontrolü" is changed to "Sık Görülen Hastalıklar ve Zararlılar"
content = content.replace("'Zararlı Kontrolü'", "'Sık Görülen Hastalıklar ve Zararlılar'")

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/crop_planner_page.dart', 'w') as f:
    f.write(content)

