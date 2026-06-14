import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'user_service.dart';

// ─── Sulama yapılabilecek bitki modeli ───
class WateringPlant {
  final String id;
  final String turkishName;
  final String scientificName;
  final String emoji;
  final int wateringIntervalHours;
  final String wateringDescription;
  final String growingDescription;
  final String sunlight;
  final String temperature;
  final String humidity;
  final String soilType;
  final String fertilization;
  final String pruning;
  final List<String> tips;
  final List<String> commonDiseases;
  final List<Color> gradientColors;

  const WateringPlant({
    required this.id,
    required this.turkishName,
    required this.scientificName,
    required this.emoji,
    required this.wateringIntervalHours,
    required this.wateringDescription,
    required this.growingDescription,
    required this.sunlight,
    required this.temperature,
    required this.humidity,
    required this.soilType,
    required this.fertilization,
    required this.pruning,
    required this.tips,
    required this.commonDiseases,
    required this.gradientColors,
  });
}

// ─── Sulama kaydı modeli ───
class WateringRecord {
  final String plantId;
  final DateTime lastWatered;
  final DateTime nextWateringDue;

  WateringRecord({
    required this.plantId,
    required this.lastWatered,
    required this.nextWateringDue,
  });

  Map<String, dynamic> toJson() => {
        'plantId': plantId,
        'lastWatered': lastWatered.toIso8601String(),
        'nextWateringDue': nextWateringDue.toIso8601String(),
      };

  factory WateringRecord.fromJson(Map<String, dynamic> json) => WateringRecord(
        plantId: json['plantId'],
        lastWatered: DateTime.parse(json['lastWatered']),
        nextWateringDue: DateTime.parse(json['nextWateringDue']),
      );

  /// Sulama zamanı geçti mi?
  bool get isOverdue => DateTime.now().isAfter(nextWateringDue);

  /// Kalan süre
  Duration get timeRemaining {
    final remaining = nextWateringDue.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  /// Geçen süre (overdue ise)
  Duration get timeOverdue {
    if (!isOverdue) return Duration.zero;
    return DateTime.now().difference(nextWateringDue);
  }

  /// İlerleme yüzdesi (0.0 - 1.0)
  double get progress {
    final total = nextWateringDue.difference(lastWatered).inSeconds;
    final elapsed = DateTime.now().difference(lastWatered).inSeconds;
    if (total <= 0) return 1.0;
    return (elapsed / total).clamp(0.0, 1.0);
  }
}

// ─── Sulama Servisi ───
class WateringService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();
  static const String _baseStorageKey = 'watering_records';
  static const String _baseSelectedPlantsKey = 'selected_plants';

  /// Per-user anahtarlar
  static String get _storageKey => UserService.userKey(_baseStorageKey);
  static String get _selectedPlantsKey => UserService.userKey(_baseSelectedPlantsKey);
  static bool _initialized = false;

  // ─── Modeldeki datasetteki bitkiler ───
  static final List<WateringPlant> availablePlants = [
    WateringPlant(
      id: 'apple',
      turkishName: 'Elma',
      scientificName: 'Malus domestica',
      emoji: '🍎',
      wateringIntervalHours: 48,
      wateringDescription:
          'Yaz aylarında haftada 2-3 kez, kış aylarında haftada 1 kez sulama yapılmalıdır.',
      growingDescription:
          'Elma, ılıman iklimlerde yetişen en yaygın meyve ağaçlarından biridir. '
          'Derin köklü bir ağaç olduğu için derin ve iyi drene olan toprakları tercih eder. '
          'Tozlaşma için en az iki farklı çeşit bir arada dikilmelidir. '
          'İlkbahar geç donlarına karşı koruma sağlanmalıdır.',
      sunlight: 'Tam güneş (günde en az 6-8 saat)',
      temperature: '15-25°C arası ideal, -30°C\'ye kadar soğuğa dayanabilir',
      humidity: '%50-70 arası ideal nem',
      soilType: 'İyi drene olan, hafif asidik toprak (pH 6.0-7.0)',
      fertilization:
          'İlkbaharda azotlu gübre, sonbaharda potasyum ve fosfor takviyesi',
      pruning: 'Kış dormansında budama yapılmalı. Ölü ve hasta dallar çıkarılmalı.',
      tips: [
        'Ağaçlar arası mesafe en az 4-5 metre olmalı',
        'Tozlaşma için en az 2 farklı çeşit dikilmeli',
        'Meyve seyreltme yapılarak kalite artırılabilir',
        'Kış ilaçlaması ihmal edilmemeli',
        'Toprak nemli tutulmalı ancak su baskınından kaçınılmalı',
      ],
      commonDiseases: [
        'Elma Karalekesi',
        'Siyah Çürüklük',
        'Sedir-Elma Pası',
        'Külleme',
      ],
      gradientColors: const [Color(0xFFEF5350), Color(0xFFFF8A80)],
    ),
    WateringPlant(
      id: 'blueberry',
      turkishName: 'Yaban Mersini',
      scientificName: 'Vaccinium corymbosum',
      emoji: '🫐',
      wateringIntervalHours: 24,
      wateringDescription:
          'Haftada 3-4 kez sulanmalı, sıcak havalarda günlük sulama gerekebilir.',
      growingDescription:
          'Yaban mersini, asidik topraklarda yetişen antioksidan açısından zengin bir meyvedir. '
          'Kök bölgesi sürekli nemli tutulmalıdır ancak su baskınından kaçınılmalıdır. '
          'Malçlama ile kök bölgesi korunmalı ve toprak pH\'ı 4.5-5.5 arasında tutulmalıdır.',
      sunlight: 'Tam güneş veya yarı gölge (günde 6-8 saat)',
      temperature: '16-25°C arası ideal, soğuklama ihtiyacı var',
      humidity: '%60-80 arası yüksek nem sever',
      soilType: 'Çok asidik toprak (pH 4.5-5.5), organik maddece zengin',
      fertilization:
          'Asidik gübre (sülfür bazlı) kullanılmalı, aşırı azottan kaçınılmalı',
      pruning: 'Kış sonunda eski dallar çıkarılmalı, 5 yaş üstü dallar budanmalı',
      tips: [
        'pH 4.5-5.5 arasında tutulmalı, kükürt ile düşürülebilir',
        'Malçlama ile kök bölgesi korunmalı',
        'Kuş ağı ile meyveler korunmalı',
        'Tozlaşma için birden fazla çeşit dikilmeli',
        'Düzenli ve bol sulama hayati önem taşır',
      ],
      commonDiseases: ['Botrytis', 'Antraknozu', 'Kök Çürüklüğü'],
      gradientColors: const [Color(0xFF5C6BC0), Color(0xFF7986CB)],
    ),
    WateringPlant(
      id: 'cherry',
      turkishName: 'Kiraz / Vişne',
      scientificName: 'Prunus avium / Prunus cerasus',
      emoji: '🍒',
      wateringIntervalHours: 48,
      wateringDescription:
          'Haftada 2-3 kez derin sulama yapılmalıdır. Meyve döneminde sulama artırılmalı.',
      growingDescription:
          'Kiraz ve vişne, ılıman iklimde yetişen, çiçekleriyle de güzel meyve ağaçlarıdır. '
          'Rüzgara karşı korunaklı alan seçilmeli ve geç donlara karşı önlem alınmalıdır. '
          'Düzenli budama ile havalandırma sağlanmalıdır.',
      sunlight: 'Tam güneş (günde en az 6 saat)',
      temperature: '15-25°C arası ideal, soğuklama ihtiyacı yüksek',
      humidity: '%50-70 arası nem',
      soilType: 'İyi drene olan, hafif asidik-nötr toprak (pH 6.0-7.5)',
      fertilization:
          'İlkbaharda dengeli NPK gübresi, aşırı azottan kaçınılmalı',
      pruning: 'Yaz budaması tercih edilir, gümüş yaprak hastalığından korunmak için',
      tips: [
        'Rüzgara karşı korunaklı alan seçilmeli',
        'Geç donlara karşı önlem alınmalı',
        'Hasat zamanı dikkatli olunmalı, çatlama riski var',
        'Düzenli budama ile havalandırma sağlanmalı',
        'Aşırı sulama meyve çatlamasına neden olabilir',
      ],
      commonDiseases: ['Külleme', 'Yaprak Delici', 'Kiraz Sineği', 'Monilya'],
      gradientColors: const [Color(0xFFE91E63), Color(0xFFF48FB1)],
    ),
    WateringPlant(
      id: 'corn',
      turkishName: 'Mısır',
      scientificName: 'Zea mays',
      emoji: '🌽',
      wateringIntervalHours: 36,
      wateringDescription:
          'Haftada 2-3 kez derin sulama, sıcak dönemde daha sık sulama yapılmalıdır.',
      growingDescription:
          'Mısır, dünyada en yaygın yetiştirilen tahıl bitkilerinden biridir. '
          'Sıcak iklim sever ve dona dayanıksızdır. Püskül ve koçan döneminde '
          'sulama kritik öneme sahiptir. Rüzgar tozlaşması için blok halinde ekilmelidir.',
      sunlight: 'Tam güneş (günde en az 8 saat)',
      temperature: '20-30°C arası ideal, dona dayanıksız',
      humidity: '%50-80 arası nem',
      soilType: 'Derin, verimli, iyi drene olan toprak (pH 5.8-7.0)',
      fertilization:
          'Ekimde taban gübresi, diz boyu ve püskülde azotlu üst gübre',
      pruning: 'Budama gerekmez, yan sürgünler çıkarılabilir',
      tips: [
        'Rüzgar tozlaşması için blok halinde ekilmeli',
        'Sıra arası 70 cm, sıra üzeri 20-25 cm',
        'Su stresi koçan dolumunu ciddi etkiler',
        'Hasat, tane nemi %14 altına düşünce yapılmalı',
        'Azotlu gübre verimde büyük fark yaratır',
      ],
      commonDiseases: [
        'Cercospora Yaprak Lekesi',
        'Pas Hastalığı',
        'Kuzey Yaprak Yanıklığı',
        'Koçan Kurdu',
      ],
      gradientColors: const [Color(0xFFFFA726), Color(0xFFFFCC02)],
    ),
    WateringPlant(
      id: 'tomato',
      turkishName: 'Domates',
      scientificName: 'Solanum lycopersicum',
      emoji: '🍅',
      wateringIntervalHours: 24,
      wateringDescription:
          'Çiçeklenme döneminde haftada 2-3 kez, meyve olgunlaşırken daha bol sulanmalıdır.',
      growingDescription:
          'Türkiye\'de seralarda ve açık tarlalarda yaygın yetiştirilir. Sıcak iklim sever, zengin organik madde içeren topraklarda iyi gelişir.',
      sunlight: 'Tam güneş (en az 6-8 saat)',
      temperature: '18-28°C arası ideal büyüme sıcaklığıdır.',
      humidity: '%60-70 ideal nem oranı',
      soilType: 'Tınlı, tınlı-kumlu, organik maddece zengin iyi drene olan toprak',
      fertilization:
          'Çiçeklenmeden önce fosfor, meyve bağladıktan sonra potasyum ağırlıklı gübreleme',
      pruning: 'Koltuk alma (yan sürgünlerin budanması) yapılarak meyve kalitesi artırılır.',
      tips: [
        'Sırık domatesler için destek çubuğu kullanın',
        'Alt yaprakları budayarak hava sirkülasyonu sağlayın',
        'Yapraklara su değdirmemeye özen gösterin',
        'Meyve çatlamasını önlemek için düzenli sulayın',
      ],
      commonDiseases: [
        'Erken Yaprak Yanıklığı',
        'Mildiyö (Geç Yanıklık)',
        'Külleme',
        'Yaprak Küfü',
      ],
      gradientColors: const [Color(0xFFFF5252), Color(0xFFFF8A80)],
    ),
    WateringPlant(
      id: 'olive',
      turkishName: 'Zeytin',
      scientificName: 'Olea europaea',
      emoji: '🫒',
      wateringIntervalHours: 96,
      wateringDescription:
          'Yetişkin ağaçlar kuraklığa dayanıklıdır, ancak verim için yaz aylarında 10-15 günde bir sulanmalıdır.',
      growingDescription:
          'Ege, Akdeniz ve Marmara bölgelerinde yaygın olarak yetişen uzun ömürlü bir ağaçtır. Kışları yumuşak, yazları sıcak iklimleri sever.',
      sunlight: 'Bol güneşli ve açık alanlar sever',
      temperature: '15-35°C idealdir, -10°C altındaki donlardan zarar görür.',
      humidity: '%40-60 nem oranları uygundur',
      soilType: 'Kireçli, çakıllı ve süzek toprakları sever, taban suyu yüksek topraklardan kaçınılmalıdır.',
      fertilization:
          'İlkbahar başında azotlu gübre, sonbaharda organik çiftlik gübresi',
      pruning: 'Budama yapılması, kuru ve yaşlı dalların çıkarılması gerekir.',
      tips: [
        'Ağaç diplerinde su birikmemesine özen gösterin',
        'Periyodizisite (var yılı-yok yılı) etkisini azaltmak için düzenli bakım yapın',
        'Hasat sırasında dallara zarar vermemeye çalışın',
      ],
      commonDiseases: [
        'Zeytin Halkalı Leke Hastalığı',
        'Zeytin Dal Kanseri',
        'Zeytin Sineği',
      ],
      gradientColors: const [Color(0xFF556B2F), Color(0xFF8FBC8F)],
    ),
    WateringPlant(
      id: 'pepper',
      turkishName: 'Biber',
      scientificName: 'Capsicum annuum',
      emoji: '🫑',
      wateringIntervalHours: 30,
      wateringDescription:
          'Toprağı nemli tutulmalıdır. Çiçeklenme döneminde aşırı sulamadan kaçınılmalıdır.',
      growingDescription:
          'Sıcak mevsim sebzesidir. Türkiye\'de Urfa, Maraş ve tüm Ege/Akdeniz genelinde yoğun şekilde üretilir.',
      sunlight: 'Günde en az 6 saat doğrudan güneş ışığı',
      temperature: '20-30°C arası sıcaklıklar idealdir.',
      humidity: '%60-70 orta seviye nem',
      soilType: 'Tınlı, geçirgen, besin maddelerince zengin süzek topraklar',
      fertilization:
          'Büyüme döneminde azot, çiçeklenme sonrasında dengeli kompoze gübreler',
      pruning: 'İlk çiçek tomurcuğunun altındaki sürgünlerin temizlenmesi verimi artırır.',
      tips: [
        'Yabancı ot kontrolünü çapalama ile yapın',
        'Aşırı sulama çiçek dökümüne neden olur',
        'Meyveleri sapıyla birlikte kopararak hasat edin',
      ],
      commonDiseases: [
        'Biber Küllemesi',
        'Kök Boğazı Çürüklüğü',
        'Biber Mozaik Virüsü',
      ],
      gradientColors: const [Color(0xFF4CAF50), Color(0xFF81C784)],
    ),
    WateringPlant(
      id: 'wheat',
      turkishName: 'Buğday',
      scientificName: 'Triticum aestivum',
      emoji: '🌾',
      wateringIntervalHours: 72,
      wateringDescription:
          'Çimlenme, sapa kalkma ve başaklanma dönemlerinde kritik suya ihtiyaç duyar. Yağış yetersizse sulanmalıdır.',
      growingDescription:
          'Türkiye tarımının omurgasıdır. Özellikle İç Anadolu, Güneydoğu Anadolu ve Trakya bölgelerinde kuru ve sulu tarım olarak yetiştirilir.',
      sunlight: 'Tam güneşli geniş araziler',
      temperature: '10-25°C arası büyüme döneminde, olgunlaşmada ise sıcak ve kurak hava idealdir.',
      humidity: '%50-60 nem',
      soilType: 'Derin, killi-tınlı veya tınlı, su tutma kapasitesi yüksek verimli topraklar',
      fertilization:
          'Ekimde fosforlu taban gübresi, ilkbahar başında azotlu üst gübreleme',
      pruning: 'Budama gerektirmez.',
      tips: [
        'Ekim derinliği 4-5 cm civarında olmalıdır',
        'Kardeşlenme döneminde azot takviyesi kritik rol oynar',
        'Hasat zamanı tane neminin %12-14 olması istenir',
      ],
      commonDiseases: [
        'Buğday Rastığı',
        'Sarı Pas',
        'Septoria Yaprak Lekesi',
        'Kök ve Kökboğazı Çürüklüğü',
      ],
      gradientColors: const [Color(0xFFFFB74D), Color(0xFFFFD54F)],
    ),
    WateringPlant(
      id: 'strawberry',
      turkishName: 'Çilek',
      scientificName: 'Fragaria x ananassa',
      emoji: '🍓',
      wateringIntervalHours: 24,
      wateringDescription:
          'Toprağı sürekli nemli tutulmalıdır. Sıcak günlerde günde bir kez, diğer zamanlarda 1-2 günde bir damlama sulama yapılmalıdır.',
      growingDescription:
          'Organik maddece zengin, iyi süzek toprakları sever. Meyvelerin toprağa değerek çürümesini önlemek için malçlama yapılması önerilir.',
      sunlight: 'Tam güneş alan rüzgarsız yerleri tercih eder.',
      temperature: '15-25°C ideal büyüme sıcaklığıdır. Donlardan korunmalıdır.',
      humidity: '%60-70 orta-yüksek nem',
      soilType: 'Geçirgen, kumlu-tınlı ve hafif asidik toprak (pH 5.5-6.5)',
      fertilization:
          'İlkbahar başında organik gübre, meyve tutumunda potasyum takviyesi',
      pruning: 'Kuruyan yaşlı yapraklar ve aşırı yayılan sürgün kolları (stolonlar) budanmalıdır.',
      tips: [
        'Toprağı nemli tutun ama çamurlaştırmayın',
        'Meyveleri korumak için saman veya plastik malç kullanın',
        'Fazla sürgünleri keserek gücün meyveye gitmesini sağlayın',
      ],
      commonDiseases: [
        'Külleme',
        'Botrytis',
        'Kök Çürüklüğü',
      ],
      gradientColors: const [Color(0xFFE57373), Color(0xFFFF8A80)],
    ),
    WateringPlant(
      id: 'plum',
      turkishName: 'Erik',
      scientificName: 'Prunus domestica',
      emoji: '🍏',
      wateringIntervalHours: 48,
      wateringDescription:
          'Meyve döneminde haftada 2 kez derin sulama yapılmalıdır. Kış döneminde sulamaya gerek yoktur.',
      growingDescription:
          'Ilıman iklim meyvesidir. Türkiye genelinde yaygın olarak yetiştirilir. Özellikle ilkbaharda yeşil erik olarak taze tüketimi çok popülerdir.',
      sunlight: 'Tam güneş alan rüzgardan korunaklı yerler',
      temperature: '10-25°C ideal, kış soğuklarına son derece dayanıklıdır.',
      humidity: '%50-70 nem',
      soilType: 'Nemli, humuslu, derin ve iyi drene olan verimli topraklar',
      fertilization:
          'Sonbaharda çiftlik gübresi, ilkbahar başında kompoze NPK gübreler',
      pruning: 'Kış sonunda şekil budaması yapılmalı, iç dallar havalandırılmalıdır.',
      tips: [
        'İlkbahar geç donlarına karşı çiçeklenme döneminde önlem alın',
        'Meyve iriliği için aşırı meyve yükü varsa seyreltme yapın',
        'Dökülen çürük meyveleri ağaç altında bırakmayın',
      ],
      commonDiseases: [
        'Monilya',
        'Yaprak Delici',
        'Külleme',
      ],
      gradientColors: const [Color(0xFF81C784), Color(0xFF4CAF50)],
    ),
    WateringPlant(
      id: 'cucumber',
      turkishName: 'Salatalık',
      scientificName: 'Cucumis sativus',
      emoji: '🥒',
      wateringIntervalHours: 24,
      wateringDescription:
          'Toprağın nemli kalması önemlidir. Her gün veya gün aşırı damlama sulama yapılmalıdır.',
      growingDescription:
          'Sıcak mevsim sebzesidir. Hızlı büyür ve tırmanıcıdır. Askıya alınarak dikey büyütülmesi verimi artırır.',
      sunlight: 'Doğrudan güneş alan açık alanlar',
      temperature: '18-30°C arası sıcaklıklar idealdir, dona hassastır.',
      humidity: '%65-80 yüksek nem sever',
      soilType: 'Geçirgen, besin maddelerince zengin, tınlı topraklar',
      fertilization:
          'Büyüme döneminde azotlu gübre, çiçeklenme sonrası potasyum takviyesi',
      pruning: 'Koltuk altı sürgünlerinin budanması (koltuk alma) verimi artırır.',
      tips: [
        'Meyvelerin düzgün büyümesi için askı veya sırık sistemi kullanın',
        'Düzensiz sulama salatalıkların acılaşmasına sebep olur',
        'Meyveleri sabah erken saatlerde makasla kesin',
      ],
      commonDiseases: [
        'Mildiyö (Geç Yanıklık)',
        'Külleme',
      ],
      gradientColors: const [Color(0xFF66BB6A), Color(0xFFA5D6A7)],
    ),
    WateringPlant(
      id: 'lemon',
      turkishName: 'Limon',
      scientificName: 'Citrus limon',
      emoji: '🍋',
      wateringIntervalHours: 72,
      wateringDescription:
          'Yaz aylarında haftada 1-2 kez derin sulama yapılmalıdır. Saksıda yetiştiriliyorsa daha sık sulanmalıdır.',
      growingDescription:
          'Akdeniz ve Ege kıyı şeridinde iyi gelişir. Don olaylarına karşı son derece hassastır. Kışın koruma sağlanmalıdır.',
      sunlight: 'Bol güneş alan, rüzgardan korunaklı güney cepheler',
      temperature: '15-30°C arası ideal büyüme sıcaklığıdır.',
      humidity: '%50-70 orta nem',
      soilType: 'Süzek, humuslu, kireç oranı düşük hafif asidik topraklar',
      fertilization:
          'Yılda 3 kez narenciye özel gübresi ve yapraktan demir/çinko takviyesi',
      pruning: 'Ağacın iç kısmındaki obur ve kuru dallar her yıl temizlenmelidir.',
      tips: [
        'Soğuk kış günlerinde ağacınızı elyaf örtü ile dondan koruyun',
        'Sararmış yapraklar için demir takviyesi (şelatlı demir) yapın',
        'Aşırı sulamadan kaçının, kök çürümesine yol açabilir',
      ],
      commonDiseases: [
        'Kök Çürüklüğü',
        'Külleme',
      ],
      gradientColors: const [Color(0xFFFFEE58), Color(0xFFFFF59D)],
    ),
  ];

  // ─── Başlatma ───
  static Future<void> initialize() async {
    if (_initialized) return;

    tzdata.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);

    // Android 13+ bildirim izni iste
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
    debugPrint('WateringService initialized successfully');
  }

  // ─── Bitkiyi sula ve bildirim planla ───
  static Future<void> waterPlant(String plantId) async {
    final plant = getPlant(plantId);
    if (plant == null) return;

    final now = DateTime.now();
    final nextDue = now.add(Duration(hours: plant.wateringIntervalHours));

    final record = WateringRecord(
      plantId: plantId,
      lastWatered: now,
      nextWateringDue: nextDue,
    );

    // Kaydı kaydet
    await _saveRecord(record);

    // Mevcut bildirimleri iptal et
    await _notifications.cancel(_notifId(plantId));
    await _notifications.cancel(_overdueNotifId(plantId));

    // "Sulama zamanı geldi!" bildirimi planla
    await _scheduleNotification(
      id: _notifId(plantId),
      title: '💧 Sulama Zamanı Geldi!',
      body:
          '${plant.emoji} ${plant.turkishName} bitkini sulama zamanı geldi! Hemen sulamayı unutma.',
      scheduledDate: nextDue,
    );

    // "Sulama saatin geçti!" bildirimi planla (2 saat sonra)
    await _scheduleNotification(
      id: _overdueNotifId(plantId),
      title: '🚨 Sulama Saatin Geçti, Koş ve Sula!',
      body:
          '${plant.emoji} ${plant.turkishName} sulama saatinin üzerinden 2 saat geçti! Acele et, bitkin susuz kaldı!',
      scheduledDate: nextDue.add(const Duration(hours: 2)),
    );

    debugPrint(
        'Plant watered: ${plant.turkishName}, next due: $nextDue');
  }

  // ─── Bildirim planla ───
  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    try {
      final tzScheduledDate = tz.TZDateTime.from(scheduledDate, tz.local);

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tzScheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'watering_channel',
            'Sulama Bildirimleri',
            channelDescription: 'Bitki sulama hatırlatma bildirimleri',
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
            styleInformation: BigTextStyleInformation(''),
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      debugPrint('Notification scheduled: id=$id, date=$scheduledDate');
    } catch (e) {
      debugPrint('Failed to schedule notification: $e');
    }
  }

  // ─── Bildirim ID'leri ───
  static int _notifId(String plantId) => plantId.hashCode.abs() % 100000;
  static int _overdueNotifId(String plantId) =>
      (plantId.hashCode.abs() % 100000) + 100000;

  // ─── Kayıt işlemleri ───
  static Future<void> _saveRecord(WateringRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final records = await getRecords();
    records[record.plantId] = record;

    final jsonMap = records.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_storageKey, jsonEncode(jsonMap));
  }

  static Future<Map<String, WateringRecord>> getRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_storageKey);
    if (jsonStr == null) return {};

    try {
      final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
      return jsonMap.map(
          (k, v) => MapEntry(k, WateringRecord.fromJson(v as Map<String, dynamic>)));
    } catch (e) {
      debugPrint('Error loading watering records: $e');
      return {};
    }
  }

  static Future<WateringRecord?> getRecord(String plantId) async {
    final records = await getRecords();
    return records[plantId];
  }

  // ─── Seçili bitkiler ───
  static Future<void> selectPlant(String plantId) async {
    final prefs = await SharedPreferences.getInstance();
    final selected = await getSelectedPlantIds();
    if (!selected.contains(plantId)) {
      selected.add(plantId);
      await prefs.setStringList(_selectedPlantsKey, selected);
    }
  }

  static Future<void> deselectPlant(String plantId) async {
    final prefs = await SharedPreferences.getInstance();
    final selected = await getSelectedPlantIds();
    selected.remove(plantId);
    await prefs.setStringList(_selectedPlantsKey, selected);

    // Bildirimleri iptal et
    await _notifications.cancel(_notifId(plantId));
    await _notifications.cancel(_overdueNotifId(plantId));

    // Kaydı sil
    final records = await getRecords();
    records.remove(plantId);
    final jsonMap = records.map((k, v) => MapEntry(k, v.toJson()));
    await prefs.setString(_storageKey, jsonEncode(jsonMap));
  }

  static Future<List<String>> getSelectedPlantIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_selectedPlantsKey) ?? [];
  }

  static WateringPlant? getPlant(String plantId) {
    try {
      return availablePlants.firstWhere((p) => p.id == plantId);
    } catch (_) {
      return null;
    }
  }

  /// Kalan süreyi okunabilir formatta döndürür
  static String formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      final hours = duration.inHours % 24;
      return '${duration.inDays} gün ${hours > 0 ? '$hours saat' : ''}';
    } else if (duration.inHours > 0) {
      final minutes = duration.inMinutes % 60;
      return '${duration.inHours} saat ${minutes > 0 ? '$minutes dk' : ''}';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} dakika';
    } else {
      return 'Az önce';
    }
  }
}
