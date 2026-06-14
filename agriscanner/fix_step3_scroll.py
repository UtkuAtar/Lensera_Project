import re

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/crop_planner_page.dart', 'r') as f:
    content = f.read()

# 1. Add GlobalKey
if 'final GlobalKey _step3Key = GlobalKey();' not in content:
    content = content.replace(
        'final ScrollController _scrollController = ScrollController();',
        'final ScrollController _scrollController = ScrollController();\n  final GlobalKey _step3Key = GlobalKey();'
    )

# 2. Add Key to Step 3 content and fix text alignment
target_guide_section = '''    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.menu_book_rounded, size: 48, color: AppTheme.primaryGreen),
          ),
        ),
        const SizedBox(height: 16),
        Row(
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

replace_guide_section = '''    return Container(
      key: _step3Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryGreen.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.menu_book_rounded, size: 48, color: AppTheme.primaryGreen),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                onPressed: () {
                  setState(() => _currentStep = 1);
                },
              ),
              Expanded(
                child: Text(
                  '${_selectedCrop!.turkishName} Yetiştirme Rehberi',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 48), // Balance for centering
            ],
          ),'''

content = content.replace(target_guide_section, replace_guide_section)

# Match the end of Column to close Container
target_guide_end = '''        _buildGuideCard('Sık Görülen Hastalıklar ve Zararlılar', guide.pestControl, Icons.bug_report, isDark),
      ],
    );'''

replace_guide_end = '''        _buildGuideCard('Sık Görülen Hastalıklar ve Zararlılar', guide.pestControl, Icons.bug_report, isDark),
        ],
      ),
    );'''

content = content.replace(target_guide_end, replace_guide_end)

# 3. Handle onStepContinue
target_step_continue = '''      onStepContinue: () {
        if (_currentStep == 0 && _selectedSoil != null) {
          setState(() => _currentStep++);
        } else if (_currentStep == 1 && _selectedCrop != null) {
          setState(() => _currentStep++);
        }
      },'''

replace_step_continue = '''      onStepContinue: () {
        if (_currentStep == 0 && _selectedSoil != null) {
          setState(() => _currentStep++);
        } else if (_currentStep == 1 && _selectedCrop != null) {
          setState(() => _currentStep++);
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted && _step3Key.currentContext != null) {
              Scrollable.ensureVisible(
                _step3Key.currentContext!,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                alignment: 0.1, // Ekranda üst kısma yakın hizalar
              );
            }
          });
        }
      },'''

content = content.replace(target_step_continue, replace_step_continue)

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/crop_planner_page.dart', 'w') as f:
    f.write(content)

