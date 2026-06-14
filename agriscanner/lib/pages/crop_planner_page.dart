import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../services/tflite_soil_service.dart';
import '../services/crop_recommendation_service.dart';
import '../services/climate_service.dart';
import '../theme/app_theme.dart';
import 'city_selection_page.dart';

class CropPlannerPage extends StatefulWidget {
  const CropPlannerPage({super.key});

  @override
  State<CropPlannerPage> createState() => _CropPlannerPageState();
}

class _CropPlannerPageState extends State<CropPlannerPage> {
  int _currentStep = 0;
  SoilType? _selectedSoil;
  String? _selectedCity;
  CityClimateData? _selectedClimate;
  CropInfo? _selectedCrop;
  
  // Rastgele öneriler için
  List<CropInfo> _randomRecommendations = [];
  bool _isLoadingRandom = false;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _step3Key = GlobalKey();

  @override
  void initState() {
    super.initState();
    _initLocationAndRecommendations();
  }

  Future<void> _initLocationAndRecommendations() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      
      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        final position = await Geolocator.getCurrentPosition();
        final placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
        if (placemarks.isNotEmpty) {
          final city = placemarks.first.administrativeArea ?? placemarks.first.locality ?? 'Adana';
          final cleanCity = city.replaceAll(' Province', '').replaceAll(' İli', '');
          if (mounted) {
            setState(() {
              _selectedCity = cleanCity;
              _selectedClimate = ClimateService.getCityClimate(cleanCity) ?? ClimateService.getCityClimate('Adana');
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Location error: $e');
    }
    
    // Fallback
    if (_selectedCity == null) {
      if (mounted) {
        setState(() {
          _selectedCity = 'Adana';
          _selectedClimate = ClimateService.getCityClimate('Adana');
        });
      }
    }
    
    _loadRandomRecommendations();
  }

  void _loadRandomRecommendations() {
    if (_selectedCity == null || _selectedClimate == null) return;
    
    setState(() {
      _isLoadingRandom = true;
    });

    // Rastgele bir toprak tipi seçip genel önerileri alalım
    final result = CropRecommendationService.getRecommendations(
      cityName: _selectedCity!,
      soilType: SoilType.alluvialSoil, // Genel bir toprak
      soilProperties: TFLiteSoilService.soilPropertiesMap[SoilType.alluvialSoil]!,
    );

    // Rastgele sırala
    final recs = result.recommendations.toList()..shuffle();

    setState(() {
      _randomRecommendations = recs.take(6).toList();
      _isLoadingRandom = false;
    });
  }

  void _changeCityForRandom() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CitySelectionPage(
          onCitySelected: (city, climate) {
            Navigator.pop(context, {'city': city, 'climate': climate});
          },
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _selectedCity = result['city'];
        _selectedClimate = result['climate'];
      });
      _loadRandomRecommendations();
    }
  }

  void _changeCityForPlanning() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CitySelectionPage(
          onCitySelected: (city, climate) {
            Navigator.pop(context, {'city': city, 'climate': climate});
          },
        ),
      ),
    );

    if (result != null) {
      setState(() {
        _selectedCity = result['city'];
        _selectedClimate = result['climate'];
        // Şehir değiştiği için ürünü sıfırla
        _selectedCrop = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'Ne Ekmek İstersiniz?',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: AppTheme.scaffoldGradientDecoration(isDark),
        child: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _buildTopSearchBar(isDark),
                  const SizedBox(height: 16),
                  _buildRandomRecommendationsSection(isDark),
                  _buildStepper(isDark),
                  const SizedBox(height: 80), // BottomNavigationBar için boşluk
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopSearchBar(bool isDark) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Autocomplete<String>(
        optionsBuilder: (TextEditingValue textEditingValue) {
          return CropRecommendationService.searchCrops(textEditingValue.text);
        },
        onSelected: (String selection) {
          // Kullanıcı doğrudan bir bitki seçtiğinde rehbere atla
          final englishName = CropRecommendationService.turkishToEnglish(selection) ?? selection;
          setState(() {
            _selectedCrop = CropInfo(
              englishName: englishName,
              turkishName: selection,
              score: 1.0,
              reason: 'Doğrudan arama yapıldı',
              tips: [],
            );
            // Tüm aşamaları atla ve doğrudan 3. aşamaya (Yetiştirme Rehberi) git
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
          });
        },
        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
          return TextField(
            controller: controller,
            focusNode: focusNode,
            decoration: InputDecoration(
              hintText: 'Hızlıca bir ürün arayın... (Örn: Domates)',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: isDark ? Colors.grey[850] : Colors.green[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStepper(bool isDark) {
    return Stepper(
      currentStep: _currentStep,
      physics: const ClampingScrollPhysics(),
      onStepContinue: () {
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
      },
      onStepCancel: () {
        if (_currentStep > 0) {
          setState(() => _currentStep--);
        }
      },
      onStepTapped: (step) {
        if (step == 0) {
          setState(() => _currentStep = 0);
        } else if (step == 1 && _selectedSoil != null) {
          setState(() => _currentStep = 1);
        } else if (step == 2 && _selectedSoil != null && _selectedCrop != null) {
          setState(() => _currentStep = 2);
        }
      },
      controlsBuilder: (context, details) {
        // Son aşamada (Rehber) butonları gizle
        if (_currentStep == 2) return const SizedBox.shrink();

        return Padding(
          padding: const EdgeInsets.only(top: 16.0),
          child: Row(
            children: [
              if (_currentStep < 2)
                ElevatedButton(
                  onPressed: () {
                    if (_currentStep == 0 && _selectedSoil == null) {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          icon: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.landscape_rounded, color: Colors.orange, size: 40),
                          ),
                          title: Text('Toprak Türü Seçilmedi', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
                          content: Text(
                            'Devam edebilmek için lütfen listeden bir toprak türü seçin.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600),
                          ),
                          actionsAlignment: MainAxisAlignment.center,
                          actions: [
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                              ),
                              child: Text('Tamam', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      );
                      return;
                    }
                    if (_currentStep == 1 && _selectedCrop == null) {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          icon: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.eco_rounded, color: Colors.orange, size: 40),
                          ),
                          title: Text('Ürün Seçilmedi', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
                          content: Text(
                            'Devam edebilmek için lütfen listeden bir ürün seçin.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey.shade600),
                          ),
                          actionsAlignment: MainAxisAlignment.center,
                          actions: [
                            ElevatedButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryGreen,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                              ),
                              child: Text('Tamam', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      );
                      return;
                    }
                    details.onStepContinue!();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Devam Et'),
                ),
              if (_currentStep > 0) ...[
                const SizedBox(width: 12),
                TextButton(
                  onPressed: details.onStepCancel,
                  child: Text(
                    'Geri',
                    style: TextStyle(color: isDark ? Colors.white70 : Colors.black54),
                  ),
                ),
              ],
            ],
          ),
        );
      },
      steps: [
        Step(
          title: Text(
            'Hangi tür toprağa ekmek istersiniz?',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          content: _buildSoilSelection(isDark),
          isActive: _currentStep >= 0,
          state: _currentStep > 0 ? StepState.complete : StepState.indexed,
        ),
        Step(
          title: Text(
            'Hangi ürünü ekmek istersiniz?',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          content: _buildCropSelection(isDark),
          isActive: _currentStep >= 1,
          state: _currentStep > 1 ? StepState.complete : StepState.indexed,
        ),
        Step(
          title: Text(
            'Yetiştirme Rehberi',
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          content: _buildGuideSection(isDark),
          isActive: _currentStep >= 2,
        ),
      ],
    );
  }

  Widget _buildSoilSelection(bool isDark) {
    return Column(
      children: SoilType.values.where((s) => s != SoilType.notSoil).map((soil) {
        final props = TFLiteSoilService.soilPropertiesMap[soil]!;
        final isSelected = _selectedSoil == soil;
        
        return Card(
          elevation: isSelected ? 4 : 1,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
              width: 2,
            ),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              backgroundColor: _getSoilColor(soil),
              child: const Icon(Icons.grass, color: Colors.white),
            ),
            title: Text(props.turkishName, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(props.description, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: isSelected ? const Icon(Icons.check_circle, color: AppTheme.primaryGreen) : null,
            onTap: () {
              setState(() {
                _selectedSoil = soil;
                _selectedCrop = null; // Toprak değişince ürünü sıfırla
              });
              // Aşağıya (Devam Et butonuna doğru) kaydır
              Future.delayed(const Duration(milliseconds: 100), () {
                if (mounted && _scrollController.hasClients) {
                  _scrollController.animateTo(
                    _scrollController.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOut,
                  );
                }
              });
            },
          ),
        );
      }).toList(),
    );
  }

  Color _getSoilColor(SoilType type) {
    switch (type) {
      case SoilType.alluvialSoil: return Colors.brown.shade400;
      case SoilType.blackSoil: return Colors.black87;
      case SoilType.lateriteSoil: return Colors.brown.shade600;
      case SoilType.redSoil: return Colors.deepOrange.shade700;
      case SoilType.yellowSoil: return Colors.amber.shade700;
      case SoilType.aridSoil: return Colors.brown.shade200;
      case SoilType.mountainSoil: return Colors.blueGrey.shade600;
      case SoilType.notSoil: return Colors.grey.shade500;
    }
  }

  Widget _buildCropSelection(bool isDark) {
    if (_selectedSoil == null) return const Text("Lütfen önce toprak seçimi yapın.");

    // Seçili konuma ve toprağa göre tavsiyeleri al
    final result = CropRecommendationService.getRecommendations(
      cityName: _selectedCity ?? 'Ankara', // Fallback
      soilType: _selectedSoil!,
      soilProperties: TFLiteSoilService.soilPropertiesMap[_selectedSoil!]!,
    );

    // Sadece skoru %50'den büyük veya eşit olanları filtrele
    final filteredRecs = result.recommendations.where((crop) => crop.score >= 0.50).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Konum Seçici Kartı
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[850] : Colors.green[50],
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on, color: AppTheme.primaryGreen),
                  const SizedBox(width: 8),
                  Text(
                    'Konum: ${_selectedCity ?? "Seçilmedi"}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              TextButton(
                onPressed: _changeCityForPlanning,
                child: const Text('Değiştir'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        if (filteredRecs.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Maalesef bu toprak türü ve konuma göre uygun bir ürün önerisi bulunamadı (Tüm skorlar %50\'nin altında).',
              style: TextStyle(color: Colors.red[400]),
            ),
          )
        else
          ...filteredRecs.map((crop) {
            final isSelected = _selectedCrop?.englishName == crop.englishName;
            final scorePercentage = (crop.score * 100).toInt();
            
            Color scoreColor = Colors.green;
            if (scorePercentage < 70) scoreColor = Colors.orange;

            return Card(
              elevation: isSelected ? 4 : 1,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: isSelected ? AppTheme.primaryGreen : Colors.transparent,
                  width: 2,
                ),
              ),
              child: ListTile(
                title: Row(
                  children: [
                    Text(crop.turkishName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: scoreColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '%$scorePercentage Uyumlu',
                        style: TextStyle(
                          color: scoreColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(crop.reason, style: const TextStyle(fontSize: 13)),
                ),
                trailing: isSelected ? const Icon(Icons.check_circle, color: AppTheme.primaryGreen) : null,
                onTap: () {
                  setState(() {
                    _selectedCrop = crop;
                  });
                  // Aşağıya (Devam Et butonuna doğru) kaydır
                  Future.delayed(const Duration(milliseconds: 100), () {
                    if (mounted && _scrollController.hasClients) {
                      _scrollController.animateTo(
                        _scrollController.position.maxScrollExtent,
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOut,
                      );
                    }
                  });
                },
              ),
            );
          }).toList(),
      ],
    );
  }

  Widget _buildGuideSection(bool isDark) {
    if (_selectedCrop == null) return const Text("Lütfen bir ürün seçin.");

    final guide = CropRecommendationService.getGrowingGuide(_selectedCrop!.englishName);
    
    if (guide == null) {
      return const Text("Bu ürün için yetiştirme rehberi bulunamadı.");
    }

    final guideItems = [
      _GuideItem('Ekim Zamanı', guide.plantingTime, Icons.calendar_month_rounded, const Color(0xFF4CAF50), const Color(0xFF2E7D32)),
      _GuideItem('Toprak Hazırlığı', guide.soilPreparation, Icons.landscape_rounded, const Color(0xFF8D6E63), const Color(0xFF5D4037)),
      _GuideItem('Sulama Önerileri', guide.wateringNeeds, Icons.water_drop_rounded, const Color(0xFF42A5F5), const Color(0xFF1565C0)),
      _GuideItem('Gübreleme', guide.fertilization, Icons.eco_rounded, const Color(0xFFFF9800), const Color(0xFFE65100)),
      _GuideItem('Hasat Zamanı & İpuçları', guide.harvestingTips, Icons.agriculture_rounded, const Color(0xFFAB47BC), const Color(0xFF7B1FA2)),
      _GuideItem('Hastalıklar & Zararlılar', guide.pestControl, Icons.bug_report_rounded, const Color(0xFFEF5350), const Color(0xFFC62828)),
    ];

    return Container(
      key: _step3Key,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Premium Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [const Color(0xFF1B3A2A), const Color(0xFF0D1F15)]
                    : [const Color(0xFF43A047), const Color(0xFF2E7D32)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF2E7D32).withOpacity(0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.menu_book_rounded, size: 36, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  _selectedCrop!.turkishName,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Yetiştirme Rehberi',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.75),
                  ),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => setState(() => _currentStep = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.arrow_back_ios_new_rounded, size: 13, color: Colors.white70),
                        const SizedBox(width: 6),
                        Text(
                          'Ürün Seçimine Dön',
                          style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Guide cards as a timeline
          ...List.generate(guideItems.length, (index) {
            final item = guideItems[index];
            return _buildPremiumGuideCard(
              step: index + 1,
              title: item.title,
              content: item.content,
              icon: item.icon,
              color: item.color,
              gradientEnd: item.gradientEnd,
              isDark: isDark,
              isLast: index == guideItems.length - 1,
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGuideQuickInfo(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white70),
          const SizedBox(width: 6),
          Text(
            text.length > 18 ? '${text.substring(0, 18)}...' : text,
            style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumGuideCard({
    required int step,
    required String title,
    required String content,
    required IconData icon,
    required Color color,
    required Color gradientEnd,
    required bool isDark,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline column
        SizedBox(
          width: 40,
          child: Column(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, gradientEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.35),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '$step',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 70,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [color.withOpacity(0.5), color.withOpacity(0.05)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        // Card
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 14),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF25372C).withOpacity(0.6) : Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isDark ? color.withOpacity(0.15) : color.withOpacity(0.12),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.15 : 0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                iconColor: color,
                collapsedIconColor: isDark ? Colors.white38 : Colors.grey.shade400,
                title: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(icon, color: color, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white.withOpacity(0.03) : color.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      content,
                      style: GoogleFonts.poppins(
                        color: isDark ? Colors.white70 : Colors.grey.shade700,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRandomRecommendationsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  '${_selectedCity ?? ""} İçin Rastgele Öneriler',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_location_alt, size: 20),
                color: AppTheme.primaryGreen,
                onPressed: _changeCityForRandom,
                tooltip: 'Konumu Değiştir',
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (_isLoadingRandom)
          const Center(child: CircularProgressIndicator())
        else if (_randomRecommendations.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0),
            child: Text('Öneri bulunamadı.'),
          )
        else
          SizedBox(
            height: 140,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _randomRecommendations.length,
              itemBuilder: (context, index) {
                final crop = _randomRecommendations[index];
                final scorePercentage = (crop.score * 100).toInt();
                
                return Container(
                  width: 140,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[850] : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: AppTheme.primaryGreen.withOpacity(0.1),
                          child: const Icon(Icons.eco, color: AppTheme.primaryGreen),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          crop.turkishName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '%$scorePercentage Uyumlu',
                          style: TextStyle(
                            fontSize: 12,
                            color: scorePercentage >= 70 ? Colors.green : Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _GuideItem {
  final String title;
  final String content;
  final IconData icon;
  final Color color;
  final Color gradientEnd;

  _GuideItem(this.title, this.content, this.icon, this.color, this.gradientEnd);
}
