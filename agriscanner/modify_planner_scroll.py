import re

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/crop_planner_page.dart', 'r') as f:
    content = f.read()

# 1. Add ScrollController
if 'final ScrollController _scrollController = ScrollController();' not in content:
    content = content.replace(
        '  bool _isLoadingRandom = false;',
        '  bool _isLoadingRandom = false;\n  final ScrollController _scrollController = ScrollController();'
    )

# 2. Add controller to CustomScrollView
if 'controller: _scrollController,' not in content:
    content = content.replace(
        'CustomScrollView(\n          slivers:',
        'CustomScrollView(\n          controller: _scrollController,\n          slivers:'
    )

# 3. Replace Soil onTap
soil_ontap_target = '''              // Auto advance
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) {
                  setState(() => _currentStep = 1);
                }
              });'''
soil_ontap_replace = '''              // Aşağıya (Devam Et butonuna doğru) kaydır
              Future.delayed(const Duration(milliseconds: 100), () {
                if (mounted && _scrollController.hasClients) {
                  _scrollController.animateTo(
                    _scrollController.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                  );
                }
              });'''
content = content.replace(soil_ontap_target, soil_ontap_replace)

# 4. Replace Crop onTap
crop_ontap_target = '''                  // Auto advance
                  Future.delayed(const Duration(milliseconds: 300), () {
                    if (mounted) {
                      setState(() => _currentStep = 2);
                    }
                  });'''
crop_ontap_replace = '''                  // Aşağıya (Devam Et butonuna doğru) kaydır
                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (mounted && _scrollController.hasClients) {
                      _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                      );
                    }
                  });'''
content = content.replace(crop_ontap_target, crop_ontap_replace)

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/crop_planner_page.dart', 'w') as f:
    f.write(content)

