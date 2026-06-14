import 'package:flutter/material.dart';
import '../services/climate_service.dart';
import '../theme/app_theme.dart';

// Helper function to check dark mode
bool _isDarkMode(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark;
}

class CitySelectionPage extends StatefulWidget {
  final Function(String cityName, CityClimateData climate) onCitySelected;

  const CitySelectionPage({
    super.key,
    required this.onCitySelected,
  });

  @override
  State<CitySelectionPage> createState() => _CitySelectionPageState();
}

class _CitySelectionPageState extends State<CitySelectionPage> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _filteredCities = [];
  String? _selectedCity;

  @override
  void initState() {
    super.initState();
    _filteredCities = ClimateService.getCityList();
  }

  void _filterCities(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredCities = ClimateService.getCityList();
      } else {
        _filteredCities = ClimateService.getCityList()
            .where((city) => city.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = _isDarkMode(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Şehir Seçin'),
        backgroundColor: isDark ? AppTheme.cardDark : AppTheme.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Arama çubuğu
          Container(
            padding: const EdgeInsets.all(16),
            color: isDark ? AppTheme.surfaceDark : AppTheme.lightGreen,
            child: TextField(
              controller: _searchController,
              onChanged: _filterCities,
              decoration: InputDecoration(
                hintText: 'Şehir ara...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),

          // Seçili şehir bilgisi
          if (_selectedCity != null)
            _buildSelectedCityCard(),

          // Şehir listesi
          Expanded(
            child: ListView.builder(
              itemCount: _filteredCities.length,
              itemBuilder: (context, index) {
                final city = _filteredCities[index];
                final climate = ClimateService.getCityClimate(city);
                final isSelected = city == _selectedCity;

                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  color: isSelected 
                      ? (isDark ? AppTheme.darkGreen : AppTheme.lightGreen)
                      : null,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isDark ? AppTheme.darkGreen : AppTheme.primaryGreen,
                      child: Text(
                        city[0],
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                      city,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    subtitle: climate != null
                        ? Text(
                            '${climate.climateZone} • ${climate.avgTemperature.toStringAsFixed(1)}°C • ${climate.avgRainfall.toStringAsFixed(0)} mm/yıl',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          )
                        : null,
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: AppTheme.primaryGreen)
                        : const Icon(Icons.chevron_right),
                    onTap: () {
                      setState(() {
                        _selectedCity = city;
                      });
                    },
                  ),
                );
              },
            ),
          ),

          // Devam butonu
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _selectedCity != null
                      ? () {
                          final climate = ClimateService.getCityClimate(_selectedCity!);
                          if (climate != null) {
                            widget.onCitySelected(_selectedCity!, climate);
                          }
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    disabledBackgroundColor: Colors.grey[400],
                  ),
                  child: const Text(
                    'Devam Et',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedCityCard() {
    final climate = ClimateService.getCityClimate(_selectedCity!);
    if (climate == null) return const SizedBox.shrink();
    
    final isDark = _isDarkMode(context);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkGreen.withOpacity(0.3) : AppTheme.lightGreen,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.primaryGreen : const Color(0xFFC2E2CE),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_city, color: AppTheme.primaryGreen, size: 28),
              const SizedBox(width: 8),
              Text(
                _selectedCity!,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppTheme.darkGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildClimateRow(Icons.thermostat, 'Ortalama Sıcaklık', '${climate.avgTemperature.toStringAsFixed(1)}°C'),
          _buildClimateRow(Icons.water_drop, 'Yıllık Yağış', '${climate.avgRainfall.toStringAsFixed(0)} mm'),
          _buildClimateRow(Icons.cloud, 'Nem Oranı', '%${climate.avgHumidity.toStringAsFixed(0)}'),
          _buildClimateRow(Icons.landscape, 'İklim Bölgesi', climate.climateZone),
          _buildClimateRow(Icons.wb_sunny, 'Don Olmayan Gün', '${climate.frostFreeDays} gün'),
        ],
      ),
    );
  }

  Widget _buildClimateRow(IconData icon, String label, String value) {
    final isDark = _isDarkMode(context);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: isDark ? const Color(0xFF66BB6A) : AppTheme.primaryGreen),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: TextStyle(
              color: isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
