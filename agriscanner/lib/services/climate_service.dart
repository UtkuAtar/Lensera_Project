class CityClimateData {
  final String cityName;
  final double avgTemperature;     // Yıllık ortalama sıcaklık (°C)
  final double avgRainfall;        // Yıllık ortalama yağış (mm)
  final double avgHumidity;        // Ortalama nem (%)
  final String climateZone;        // İklim bölgesi
  final int frostFreeDays;         // Don olmayan gün sayısı
  final double minWinterTemp;      // Kış minimum sıcaklık
  final double maxSummerTemp;      // Yaz maksimum sıcaklık

  const CityClimateData({
    required this.cityName,
    required this.avgTemperature,
    required this.avgRainfall,
    required this.avgHumidity,
    required this.climateZone,
    required this.frostFreeDays,
    required this.minWinterTemp,
    required this.maxSummerTemp,
  });
}

class ClimateService {
  static const Map<String, CityClimateData> turkeyClimates = {
    'Adana': CityClimateData(
      cityName: 'Adana', avgTemperature: 19.1, avgRainfall: 647, avgHumidity: 66,
      climateZone: 'Akdeniz', frostFreeDays: 320, minWinterTemp: 5, maxSummerTemp: 35,
    ),
    'Adıyaman': CityClimateData(
      cityName: 'Adıyaman', avgTemperature: 17.5, avgRainfall: 685, avgHumidity: 52,
      climateZone: 'Karasal Akdeniz', frostFreeDays: 280, minWinterTemp: -2, maxSummerTemp: 38,
    ),
    'Afyonkarahisar': CityClimateData(
      cityName: 'Afyonkarahisar', avgTemperature: 11.2, avgRainfall: 421, avgHumidity: 60,
      climateZone: 'Karasal', frostFreeDays: 200, minWinterTemp: -8, maxSummerTemp: 30,
    ),
    'Ağrı': CityClimateData(
      cityName: 'Ağrı', avgTemperature: 5.6, avgRainfall: 453, avgHumidity: 62,
      climateZone: 'Sert Karasal', frostFreeDays: 140, minWinterTemp: -25, maxSummerTemp: 28,
    ),
    'Aksaray': CityClimateData(
      cityName: 'Aksaray', avgTemperature: 11.8, avgRainfall: 341, avgHumidity: 55,
      climateZone: 'Karasal', frostFreeDays: 210, minWinterTemp: -8, maxSummerTemp: 32,
    ),
    'Amasya': CityClimateData(
      cityName: 'Amasya', avgTemperature: 13.1, avgRainfall: 451, avgHumidity: 62,
      climateZone: 'Karasal', frostFreeDays: 220, minWinterTemp: -5, maxSummerTemp: 32,
    ),
    'Ankara': CityClimateData(
      cityName: 'Ankara', avgTemperature: 11.9, avgRainfall: 387, avgHumidity: 58,
      climateZone: 'Karasal', frostFreeDays: 210, minWinterTemp: -10, maxSummerTemp: 32,
    ),
    'Antalya': CityClimateData(
      cityName: 'Antalya', avgTemperature: 18.7, avgRainfall: 1070, avgHumidity: 64,
      climateZone: 'Akdeniz', frostFreeDays: 340, minWinterTemp: 6, maxSummerTemp: 34,
    ),
    'Artvin': CityClimateData(
      cityName: 'Artvin', avgTemperature: 12.3, avgRainfall: 724, avgHumidity: 70,
      climateZone: 'Karadeniz', frostFreeDays: 230, minWinterTemp: -3, maxSummerTemp: 28,
    ),
    'Aydın': CityClimateData(
      cityName: 'Aydın', avgTemperature: 17.8, avgRainfall: 645, avgHumidity: 61,
      climateZone: 'Akdeniz', frostFreeDays: 310, minWinterTemp: 3, maxSummerTemp: 36,
    ),
    'Balıkesir': CityClimateData(
      cityName: 'Balıkesir', avgTemperature: 14.5, avgRainfall: 585, avgHumidity: 63,
      climateZone: 'Marmara', frostFreeDays: 260, minWinterTemp: -3, maxSummerTemp: 32,
    ),
    'Bilecik': CityClimateData(
      cityName: 'Bilecik', avgTemperature: 12.1, avgRainfall: 472, avgHumidity: 64,
      climateZone: 'Marmara-Karasal', frostFreeDays: 220, minWinterTemp: -6, maxSummerTemp: 30,
    ),
    'Bingöl': CityClimateData(
      cityName: 'Bingöl', avgTemperature: 12.0, avgRainfall: 943, avgHumidity: 55,
      climateZone: 'Karasal', frostFreeDays: 180, minWinterTemp: -15, maxSummerTemp: 35,
    ),
    'Bitlis': CityClimateData(
      cityName: 'Bitlis', avgTemperature: 9.5, avgRainfall: 1232, avgHumidity: 58,
      climateZone: 'Sert Karasal', frostFreeDays: 160, minWinterTemp: -18, maxSummerTemp: 30,
    ),
    'Bolu': CityClimateData(
      cityName: 'Bolu', avgTemperature: 10.2, avgRainfall: 534, avgHumidity: 68,
      climateZone: 'Karadeniz-Karasal', frostFreeDays: 190, minWinterTemp: -10, maxSummerTemp: 28,
    ),
    'Burdur': CityClimateData(
      cityName: 'Burdur', avgTemperature: 12.8, avgRainfall: 421, avgHumidity: 55,
      climateZone: 'Akdeniz-Karasal', frostFreeDays: 230, minWinterTemp: -6, maxSummerTemp: 32,
    ),
    'Bursa': CityClimateData(
      cityName: 'Bursa', avgTemperature: 14.4, avgRainfall: 706, avgHumidity: 69,
      climateZone: 'Marmara', frostFreeDays: 270, minWinterTemp: -2, maxSummerTemp: 32,
    ),
    'Çanakkale': CityClimateData(
      cityName: 'Çanakkale', avgTemperature: 15.1, avgRainfall: 598, avgHumidity: 72,
      climateZone: 'Marmara', frostFreeDays: 280, minWinterTemp: 0, maxSummerTemp: 30,
    ),
    'Çankırı': CityClimateData(
      cityName: 'Çankırı', avgTemperature: 10.8, avgRainfall: 413, avgHumidity: 60,
      climateZone: 'Karasal', frostFreeDays: 190, minWinterTemp: -12, maxSummerTemp: 32,
    ),
    'Çorum': CityClimateData(
      cityName: 'Çorum', avgTemperature: 10.6, avgRainfall: 438, avgHumidity: 61,
      climateZone: 'Karasal', frostFreeDays: 195, minWinterTemp: -10, maxSummerTemp: 31,
    ),
    'Denizli': CityClimateData(
      cityName: 'Denizli', avgTemperature: 16.1, avgRainfall: 555, avgHumidity: 56,
      climateZone: 'Akdeniz-Karasal', frostFreeDays: 280, minWinterTemp: -2, maxSummerTemp: 35,
    ),
    'Diyarbakır': CityClimateData(
      cityName: 'Diyarbakır', avgTemperature: 15.8, avgRainfall: 483, avgHumidity: 48,
      climateZone: 'Karasal', frostFreeDays: 250, minWinterTemp: -8, maxSummerTemp: 40,
    ),
    'Edirne': CityClimateData(
      cityName: 'Edirne', avgTemperature: 13.5, avgRainfall: 585, avgHumidity: 71,
      climateZone: 'Marmara', frostFreeDays: 250, minWinterTemp: -5, maxSummerTemp: 33,
    ),
    'Elazığ': CityClimateData(
      cityName: 'Elazığ', avgTemperature: 12.9, avgRainfall: 408, avgHumidity: 53,
      climateZone: 'Karasal', frostFreeDays: 220, minWinterTemp: -10, maxSummerTemp: 36,
    ),
    'Erzincan': CityClimateData(
      cityName: 'Erzincan', avgTemperature: 10.8, avgRainfall: 367, avgHumidity: 56,
      climateZone: 'Karasal', frostFreeDays: 180, minWinterTemp: -15, maxSummerTemp: 34,
    ),
    'Erzurum': CityClimateData(
      cityName: 'Erzurum', avgTemperature: 5.5, avgRainfall: 432, avgHumidity: 63,
      climateZone: 'Sert Karasal', frostFreeDays: 130, minWinterTemp: -25, maxSummerTemp: 28,
    ),
    'Eskişehir': CityClimateData(
      cityName: 'Eskişehir', avgTemperature: 10.8, avgRainfall: 375, avgHumidity: 63,
      climateZone: 'Karasal', frostFreeDays: 200, minWinterTemp: -10, maxSummerTemp: 30,
    ),
    'Gaziantep': CityClimateData(
      cityName: 'Gaziantep', avgTemperature: 14.8, avgRainfall: 558, avgHumidity: 52,
      climateZone: 'Akdeniz-Karasal', frostFreeDays: 270, minWinterTemp: -5, maxSummerTemp: 36,
    ),
    'Giresun': CityClimateData(
      cityName: 'Giresun', avgTemperature: 14.5, avgRainfall: 1287, avgHumidity: 77,
      climateZone: 'Karadeniz', frostFreeDays: 290, minWinterTemp: 3, maxSummerTemp: 27,
    ),
    'Gümüşhane': CityClimateData(
      cityName: 'Gümüşhane', avgTemperature: 9.8, avgRainfall: 461, avgHumidity: 60,
      climateZone: 'Karasal', frostFreeDays: 170, minWinterTemp: -12, maxSummerTemp: 30,
    ),
    'Hakkari': CityClimateData(
      cityName: 'Hakkari', avgTemperature: 9.5, avgRainfall: 786, avgHumidity: 55,
      climateZone: 'Sert Karasal', frostFreeDays: 160, minWinterTemp: -18, maxSummerTemp: 32,
    ),
    'Hatay': CityClimateData(
      cityName: 'Hatay', avgTemperature: 18.1, avgRainfall: 1078, avgHumidity: 66,
      climateZone: 'Akdeniz', frostFreeDays: 320, minWinterTemp: 4, maxSummerTemp: 34,
    ),
    'Iğdır': CityClimateData(
      cityName: 'Iğdır', avgTemperature: 12.2, avgRainfall: 263, avgHumidity: 55,
      climateZone: 'Yarı Kurak', frostFreeDays: 210, minWinterTemp: -15, maxSummerTemp: 38,
    ),
    'Isparta': CityClimateData(
      cityName: 'Isparta', avgTemperature: 12.1, avgRainfall: 517, avgHumidity: 57,
      climateZone: 'Akdeniz-Karasal', frostFreeDays: 220, minWinterTemp: -8, maxSummerTemp: 31,
    ),
    'İstanbul': CityClimateData(
      cityName: 'İstanbul', avgTemperature: 14.7, avgRainfall: 810, avgHumidity: 73,
      climateZone: 'Marmara', frostFreeDays: 290, minWinterTemp: 1, maxSummerTemp: 30,
    ),
    'İzmir': CityClimateData(
      cityName: 'İzmir', avgTemperature: 17.9, avgRainfall: 700, avgHumidity: 60,
      climateZone: 'Akdeniz', frostFreeDays: 320, minWinterTemp: 4, maxSummerTemp: 34,
    ),
    'Kahramanmaraş': CityClimateData(
      cityName: 'Kahramanmaraş', avgTemperature: 16.5, avgRainfall: 718, avgHumidity: 54,
      climateZone: 'Akdeniz-Karasal', frostFreeDays: 280, minWinterTemp: -3, maxSummerTemp: 36,
    ),
    'Karabük': CityClimateData(
      cityName: 'Karabük', avgTemperature: 11.5, avgRainfall: 485, avgHumidity: 65,
      climateZone: 'Karadeniz-Karasal', frostFreeDays: 200, minWinterTemp: -8, maxSummerTemp: 30,
    ),
    'Karaman': CityClimateData(
      cityName: 'Karaman', avgTemperature: 11.5, avgRainfall: 332, avgHumidity: 55,
      climateZone: 'Karasal', frostFreeDays: 210, minWinterTemp: -10, maxSummerTemp: 32,
    ),
    'Kars': CityClimateData(
      cityName: 'Kars', avgTemperature: 4.8, avgRainfall: 505, avgHumidity: 65,
      climateZone: 'Sert Karasal', frostFreeDays: 110, minWinterTemp: -30, maxSummerTemp: 26,
    ),
    'Kastamonu': CityClimateData(
      cityName: 'Kastamonu', avgTemperature: 10.0, avgRainfall: 470, avgHumidity: 66,
      climateZone: 'Karadeniz-Karasal', frostFreeDays: 185, minWinterTemp: -12, maxSummerTemp: 29,
    ),
    'Kayseri': CityClimateData(
      cityName: 'Kayseri', avgTemperature: 10.6, avgRainfall: 380, avgHumidity: 58,
      climateZone: 'Karasal', frostFreeDays: 190, minWinterTemp: -15, maxSummerTemp: 32,
    ),
    'Kırıkkale': CityClimateData(
      cityName: 'Kırıkkale', avgTemperature: 11.5, avgRainfall: 378, avgHumidity: 58,
      climateZone: 'Karasal', frostFreeDays: 200, minWinterTemp: -10, maxSummerTemp: 33,
    ),
    'Kırklareli': CityClimateData(
      cityName: 'Kırklareli', avgTemperature: 12.8, avgRainfall: 567, avgHumidity: 72,
      climateZone: 'Marmara', frostFreeDays: 240, minWinterTemp: -6, maxSummerTemp: 32,
    ),
    'Kırşehir': CityClimateData(
      cityName: 'Kırşehir', avgTemperature: 11.0, avgRainfall: 378, avgHumidity: 57,
      climateZone: 'Karasal', frostFreeDays: 195, minWinterTemp: -12, maxSummerTemp: 33,
    ),
    'Kilis': CityClimateData(
      cityName: 'Kilis', avgTemperature: 16.8, avgRainfall: 485, avgHumidity: 50,
      climateZone: 'Akdeniz-Karasal', frostFreeDays: 290, minWinterTemp: -2, maxSummerTemp: 38,
    ),
    'Kocaeli': CityClimateData(
      cityName: 'Kocaeli', avgTemperature: 14.8, avgRainfall: 815, avgHumidity: 75,
      climateZone: 'Marmara', frostFreeDays: 280, minWinterTemp: 0, maxSummerTemp: 30,
    ),
    'Konya': CityClimateData(
      cityName: 'Konya', avgTemperature: 11.5, avgRainfall: 322, avgHumidity: 56,
      climateZone: 'Karasal', frostFreeDays: 200, minWinterTemp: -12, maxSummerTemp: 32,
    ),
    'Kütahya': CityClimateData(
      cityName: 'Kütahya', avgTemperature: 10.5, avgRainfall: 524, avgHumidity: 62,
      climateZone: 'Karasal', frostFreeDays: 190, minWinterTemp: -10, maxSummerTemp: 30,
    ),
    'Malatya': CityClimateData(
      cityName: 'Malatya', avgTemperature: 13.5, avgRainfall: 382, avgHumidity: 52,
      climateZone: 'Karasal', frostFreeDays: 230, minWinterTemp: -8, maxSummerTemp: 36,
    ),
    'Manisa': CityClimateData(
      cityName: 'Manisa', avgTemperature: 16.8, avgRainfall: 732, avgHumidity: 58,
      climateZone: 'Akdeniz', frostFreeDays: 300, minWinterTemp: 1, maxSummerTemp: 36,
    ),
    'Mardin': CityClimateData(
      cityName: 'Mardin', avgTemperature: 16.2, avgRainfall: 678, avgHumidity: 50,
      climateZone: 'Karasal', frostFreeDays: 270, minWinterTemp: -3, maxSummerTemp: 38,
    ),
    'Mersin': CityClimateData(
      cityName: 'Mersin', avgTemperature: 19.0, avgRainfall: 597, avgHumidity: 68,
      climateZone: 'Akdeniz', frostFreeDays: 340, minWinterTemp: 7, maxSummerTemp: 33,
    ),
    'Muğla': CityClimateData(
      cityName: 'Muğla', avgTemperature: 15.2, avgRainfall: 1178, avgHumidity: 62,
      climateZone: 'Akdeniz', frostFreeDays: 290, minWinterTemp: 0, maxSummerTemp: 35,
    ),
    'Muş': CityClimateData(
      cityName: 'Muş', avgTemperature: 9.0, avgRainfall: 725, avgHumidity: 58,
      climateZone: 'Sert Karasal', frostFreeDays: 150, minWinterTemp: -20, maxSummerTemp: 32,
    ),
    'Nevşehir': CityClimateData(
      cityName: 'Nevşehir', avgTemperature: 10.8, avgRainfall: 385, avgHumidity: 57,
      climateZone: 'Karasal', frostFreeDays: 195, minWinterTemp: -12, maxSummerTemp: 31,
    ),
    'Niğde': CityClimateData(
      cityName: 'Niğde', avgTemperature: 11.0, avgRainfall: 341, avgHumidity: 55,
      climateZone: 'Karasal', frostFreeDays: 200, minWinterTemp: -12, maxSummerTemp: 32,
    ),
    'Ordu': CityClimateData(
      cityName: 'Ordu', avgTemperature: 14.5, avgRainfall: 1032, avgHumidity: 76,
      climateZone: 'Karadeniz', frostFreeDays: 290, minWinterTemp: 3, maxSummerTemp: 27,
    ),
    'Osmaniye': CityClimateData(
      cityName: 'Osmaniye', avgTemperature: 17.8, avgRainfall: 785, avgHumidity: 62,
      climateZone: 'Akdeniz', frostFreeDays: 310, minWinterTemp: 2, maxSummerTemp: 35,
    ),
    'Rize': CityClimateData(
      cityName: 'Rize', avgTemperature: 14.3, avgRainfall: 2245, avgHumidity: 80,
      climateZone: 'Karadeniz', frostFreeDays: 300, minWinterTemp: 4, maxSummerTemp: 26,
    ),
    'Sakarya': CityClimateData(
      cityName: 'Sakarya', avgTemperature: 13.8, avgRainfall: 823, avgHumidity: 74,
      climateZone: 'Marmara', frostFreeDays: 270, minWinterTemp: -2, maxSummerTemp: 30,
    ),
    'Samsun': CityClimateData(
      cityName: 'Samsun', avgTemperature: 14.4, avgRainfall: 764, avgHumidity: 75,
      climateZone: 'Karadeniz', frostFreeDays: 285, minWinterTemp: 2, maxSummerTemp: 27,
    ),
    'Şanlıurfa': CityClimateData(
      cityName: 'Şanlıurfa', avgTemperature: 18.2, avgRainfall: 463, avgHumidity: 45,
      climateZone: 'Yarı Kurak', frostFreeDays: 290, minWinterTemp: -2, maxSummerTemp: 42,
    ),
    'Siirt': CityClimateData(
      cityName: 'Siirt', avgTemperature: 16.0, avgRainfall: 715, avgHumidity: 48,
      climateZone: 'Karasal', frostFreeDays: 260, minWinterTemp: -5, maxSummerTemp: 40,
    ),
    'Sinop': CityClimateData(
      cityName: 'Sinop', avgTemperature: 14.0, avgRainfall: 685, avgHumidity: 76,
      climateZone: 'Karadeniz', frostFreeDays: 285, minWinterTemp: 2, maxSummerTemp: 26,
    ),
    'Sivas': CityClimateData(
      cityName: 'Sivas', avgTemperature: 8.9, avgRainfall: 433, avgHumidity: 62,
      climateZone: 'Sert Karasal', frostFreeDays: 160, minWinterTemp: -18, maxSummerTemp: 30,
    ),
    'Şırnak': CityClimateData(
      cityName: 'Şırnak', avgTemperature: 14.5, avgRainfall: 782, avgHumidity: 52,
      climateZone: 'Karasal', frostFreeDays: 240, minWinterTemp: -8, maxSummerTemp: 38,
    ),
    'Tekirdağ': CityClimateData(
      cityName: 'Tekirdağ', avgTemperature: 14.0, avgRainfall: 582, avgHumidity: 76,
      climateZone: 'Marmara', frostFreeDays: 270, minWinterTemp: -2, maxSummerTemp: 30,
    ),
    'Tokat': CityClimateData(
      cityName: 'Tokat', avgTemperature: 12.5, avgRainfall: 443, avgHumidity: 60,
      climateZone: 'Karasal', frostFreeDays: 210, minWinterTemp: -8, maxSummerTemp: 32,
    ),
    'Trabzon': CityClimateData(
      cityName: 'Trabzon', avgTemperature: 14.6, avgRainfall: 831, avgHumidity: 78,
      climateZone: 'Karadeniz', frostFreeDays: 295, minWinterTemp: 4, maxSummerTemp: 27,
    ),
    'Tunceli': CityClimateData(
      cityName: 'Tunceli', avgTemperature: 12.5, avgRainfall: 858, avgHumidity: 55,
      climateZone: 'Karasal', frostFreeDays: 190, minWinterTemp: -12, maxSummerTemp: 35,
    ),
    'Uşak': CityClimateData(
      cityName: 'Uşak', avgTemperature: 12.5, avgRainfall: 510, avgHumidity: 58,
      climateZone: 'Karasal', frostFreeDays: 210, minWinterTemp: -6, maxSummerTemp: 32,
    ),
    'Van': CityClimateData(
      cityName: 'Van', avgTemperature: 9.2, avgRainfall: 381, avgHumidity: 55,
      climateZone: 'Sert Karasal', frostFreeDays: 160, minWinterTemp: -18, maxSummerTemp: 30,
    ),
    'Yalova': CityClimateData(
      cityName: 'Yalova', avgTemperature: 14.8, avgRainfall: 785, avgHumidity: 74,
      climateZone: 'Marmara', frostFreeDays: 280, minWinterTemp: 1, maxSummerTemp: 30,
    ),
    'Yozgat': CityClimateData(
      cityName: 'Yozgat', avgTemperature: 8.8, avgRainfall: 458, avgHumidity: 62,
      climateZone: 'Karasal', frostFreeDays: 165, minWinterTemp: -15, maxSummerTemp: 29,
    ),
    'Zonguldak': CityClimateData(
      cityName: 'Zonguldak', avgTemperature: 13.5, avgRainfall: 1219, avgHumidity: 78,
      climateZone: 'Karadeniz', frostFreeDays: 280, minWinterTemp: 1, maxSummerTemp: 27,
    ),
    // Diğer iller için varsayılan değerler
    'Ardahan': CityClimateData(
      cityName: 'Ardahan', avgTemperature: 4.5, avgRainfall: 534, avgHumidity: 65,
      climateZone: 'Sert Karasal', frostFreeDays: 100, minWinterTemp: -28, maxSummerTemp: 25,
    ),
    'Bartın': CityClimateData(
      cityName: 'Bartın', avgTemperature: 13.0, avgRainfall: 1050, avgHumidity: 76,
      climateZone: 'Karadeniz', frostFreeDays: 270, minWinterTemp: 0, maxSummerTemp: 28,
    ),
    'Batman': CityClimateData(
      cityName: 'Batman', avgTemperature: 16.5, avgRainfall: 478, avgHumidity: 48,
      climateZone: 'Karasal', frostFreeDays: 270, minWinterTemp: -5, maxSummerTemp: 40,
    ),
    'Bayburt': CityClimateData(
      cityName: 'Bayburt', avgTemperature: 7.5, avgRainfall: 438, avgHumidity: 62,
      climateZone: 'Sert Karasal', frostFreeDays: 140, minWinterTemp: -20, maxSummerTemp: 28,
    ),
    'Düzce': CityClimateData(
      cityName: 'Düzce', avgTemperature: 13.2, avgRainfall: 835, avgHumidity: 72,
      climateZone: 'Karadeniz-Marmara', frostFreeDays: 260, minWinterTemp: -3, maxSummerTemp: 30,
    ),
  };

  static List<String> getCityList() {
    final cities = turkeyClimates.keys.toList();
    cities.sort((a, b) => a.compareTo(b));
    return cities;
  }

  static CityClimateData? getCityClimate(String cityName) {
    return turkeyClimates[cityName];
  }
}
