import re

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/crop_planner_page.dart', 'r') as f:
    content = f.read()

target_search_select = '''            // Tüm aşamaları atla ve doğrudan 3. aşamaya (Yetiştirme Rehberi) git
            _currentStep = 2;
          });
          
          // Ekranda klavye açık kalmasın
          FocusScope.of(context).unfocus();'''

replace_search_select = '''            // Tüm aşamaları atla ve doğrudan 3. aşamaya (Yetiştirme Rehberi) git
            _currentStep = 2;
          });
          
          // Ekranda klavye açık kalmasın
          FocusScope.of(context).unfocus();
          
          Future.delayed(const Duration(milliseconds: 300), () {
            if (mounted && _step3Key.currentContext != null) {
              Scrollable.ensureVisible(
                _step3Key.currentContext!,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOut,
                alignment: 0.1,
              );
            }
          });'''

content = content.replace(target_search_select, replace_search_select)

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/crop_planner_page.dart', 'w') as f:
    f.write(content)

