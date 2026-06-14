import 'dart:math';
import 'climate_service.dart';
import 'tflite_soil_service.dart';

class CropGrowingGuide {
  final String plantingTime;
  final String harvestTime;
  final String soilPreparation;
  final String wateringNeeds;
  final String fertilization;
  final String pestControl;
  final String harvestingTips;

  const CropGrowingGuide({
    required this.plantingTime,
    required this.harvestTime,
    required this.soilPreparation,
    required this.wateringNeeds,
    required this.fertilization,
    required this.pestControl,
    required this.harvestingTips,
  });
}

class CropInfo {
  final String englishName;
  final String turkishName;
  final double score;
  final String reason;
  final List<String> tips;

  CropInfo({
    required this.englishName,
    required this.turkishName,
    required this.score,
    required this.reason,
    required this.tips,
  });
}

class CropRecommendationResult {
  final String cityName;
  final String season;
  final SoilType soilType;
  final CityClimateData climate;
  final SoilProperties soilProperties;
  final List<CropInfo> recommendations;
  final List<CropInfo> notRecommended;

  CropRecommendationResult({
    required this.cityName,
    required this.season,
    required this.soilType,
    required this.climate,
    required this.soilProperties,
    required this.recommendations,
    required this.notRecommended,
  });
}

class CropRecommendationService {
  
  static const Set<String> trAllowlist = {
    'wheat', 'barley', 'maize', 'rice',
    'lentil', 'chickpea', 'kidneybeans',
    'sunflower', 'cotton', 'soybean', 'groundnut',
    'grapes', 'watermelon', 'pomegranate', 'orange',
    'potato', 'tomato', 'onion', 'pepper',
    'strawberry', 'plum', 'cucumber', 'lemon',
  };

  static const Map<String, String> cropNamesTr = {
    'wheat': 'Buğday',
    'barley': 'Arpa',
    'maize': 'Mısır',
    'rice': 'Pirinç',
    'lentil': 'Mercimek',
    'chickpea': 'Nohut',
    'kidneybeans': 'Kuru Fasulye',
    'sunflower': 'Ayçiçeği',
    'cotton': 'Pamuk',
    'soybean': 'Soya Fasulyesi',
    'groundnut': 'Yer Fıstığı',
    'grapes': 'Üzüm',
    'watermelon': 'Karpuz',
    'pomegranate': 'Nar',
    'orange': 'Portakal',
    'potato': 'Patates',
    'tomato': 'Domates',
    'onion': 'Soğan',
    'pepper': 'Biber',
    'strawberry': 'Çilek',
    'plum': 'Erik',
    'cucumber': 'Salatalık',
    'lemon': 'Limon',
  };

  static const Map<String, CropRules> cropRules = {
    'rice': CropRules(tempMin: 18, rainMin: 700, phMin: 5.5, phMax: 7.5),
    'maize': CropRules(tempMin: 14, rainMin: 300, phMin: 5.5, phMax: 7.5),
    'cotton': CropRules(tempMin: 18, rainMin: 250, phMin: 6.0, phMax: 8.0),
    'soybean': CropRules(tempMin: 16, rainMin: 400, phMin: 6.0, phMax: 7.5),
    'groundnut': CropRules(tempMin: 18, rainMin: 400, phMin: 5.5, phMax: 7.0),
    'orange': CropRules(tempMin: 17, rainMin: 400, phMin: 5.5, phMax: 7.5),
    'pomegranate': CropRules(tempMin: 14, rainMin: 250, phMin: 5.5, phMax: 7.5),
    'watermelon': CropRules(tempMin: 16, rainMin: 200, phMin: 6.0, phMax: 7.0),
    'grapes': CropRules(tempMin: 12, rainMin: 250, phMin: 5.5, phMax: 8.0),
    'wheat': CropRules(tempMax: 24, rainMin: 200, phMin: 6.0, phMax: 8.0),
    'barley': CropRules(tempMax: 22, rainMin: 150, phMin: 6.0, phMax: 8.0),
    'lentil': CropRules(tempMax: 26, rainMin: 150, phMin: 6.0, phMax: 8.0),
    'chickpea': CropRules(tempMax: 28, rainMin: 150, phMin: 6.0, phMax: 8.5),
    'kidneybeans': CropRules(tempMin: 14, rainMin: 300, phMin: 6.0, phMax: 7.5),
    'sunflower': CropRules(tempMin: 12, rainMin: 250, phMin: 6.0, phMax: 7.5),
    'potato': CropRules(tempMin: 10, tempMax: 25, rainMin: 300, phMin: 4.8, phMax: 6.5),
    'tomato': CropRules(tempMin: 15, tempMax: 30, rainMin: 400, phMin: 6.0, phMax: 7.0),
    'onion': CropRules(tempMin: 10, tempMax: 25, rainMin: 350, phMin: 6.0, phMax: 7.0),
    'pepper': CropRules(tempMin: 16, tempMax: 32, rainMin: 400, phMin: 6.0, phMax: 7.0),
    'strawberry': CropRules(tempMin: 15, tempMax: 25, rainMin: 500, phMin: 5.5, phMax: 6.5),
    'plum': CropRules(tempMin: 10, tempMax: 28, rainMin: 400, phMin: 6.0, phMax: 7.5),
    'cucumber': CropRules(tempMin: 16, tempMax: 32, rainMin: 350, phMin: 6.0, phMax: 7.0),
    'lemon': CropRules(tempMin: 12, tempMax: 35, rainMin: 500, phMin: 5.5, phMax: 6.5),
  };

  static const Map<SoilType, List<String>> soilSuitableCrops = {
    SoilType.alluvialSoil: ['wheat', 'rice', 'maize', 'potato', 'tomato', 'onion', 'sunflower', 'strawberry', 'cucumber'],
    SoilType.blackSoil: ['cotton', 'sunflower', 'wheat', 'soybean', 'chickpea', 'lentil'],
    SoilType.lateriteSoil: ['rice', 'wheat', 'barley', 'lentil', 'kidneybeans'],
    SoilType.redSoil: ['groundnut', 'potato', 'tomato', 'pepper', 'orange', 'grapes', 'plum', 'lemon'],
    SoilType.yellowSoil: ['rice', 'potato', 'tomato', 'orange', 'wheat'],
    SoilType.aridSoil: ['barley', 'chickpea', 'lentil', 'pomegranate', 'grapes'],
    SoilType.mountainSoil: ['barley', 'potato', 'lentil', 'chickpea', 'wheat'],
    SoilType.notSoil: [],
  };


  static const Map<String, List<String>> plantingSeasons = {
    'wheat': ['AUTUMN', 'WINTER'],
    'barley': ['AUTUMN', 'WINTER'],
    'maize': ['SPRING', 'SUMMER'],
    'rice': ['SPRING', 'SUMMER'],
    'lentil': ['AUTUMN', 'SPRING'],
    'chickpea': ['SPRING'],
    'kidneybeans': ['SPRING', 'SUMMER'],
    'sunflower': ['SPRING'],
    'cotton': ['SPRING'],
    'soybean': ['SPRING', 'SUMMER'],
    'groundnut': ['SPRING'],
    'grapes': ['SPRING'],
    'watermelon': ['SPRING', 'SUMMER'],
    'pomegranate': ['SPRING'],
    'orange': ['SPRING', 'AUTUMN'],
    'potato': ['SPRING', 'AUTUMN'],
    'tomato': ['SPRING', 'SUMMER'],
    'onion': ['AUTUMN', 'SPRING'],
    'pepper': ['SPRING', 'SUMMER'],
    'strawberry': ['SPRING', 'AUTUMN'],
    'plum': ['WINTER', 'SPRING'],
    'cucumber': ['SPRING', 'SUMMER'],
    'lemon': ['SPRING', 'AUTUMN'],
  };

  static const Map<String, List<String>> cropTips = {
    'wheat': ['Ekim sonbahar aylarında yapılır', 'Soğuğa dayanıklıdır', 'Düzenli sulama gerektirir'],
    'barley': ['Buğdaydan önce olgunlaşır', 'Kuraklığa dayanıklıdır', 'Yem bitkisi olarak da kullanılır'],
    'maize': ['Sıcak iklim sever', 'Bol sulama gerektirir', 'Azotlu gübre önerilir'],
    'rice': ['Su baskını ile yetişir', 'Sıcak ve nemli iklim ister', 'Özel sulama sistemi gerekir'],
    'lentil': ['Kışlık veya yazlık ekilebilir', 'Az sulama ile yetinir', 'Toprağa azot bağlar'],
    'chickpea': ['İlkbahar ekimi idealdir', 'Kuraklığa dayanıklıdır', 'Derin kök sistemi vardır'],
    'sunflower': ['Güneşli alanları sever', 'Derin toprak ister', 'Yağ üretimi için idealdir'],
    'cotton': ['Sıcak iklim gerektirir', 'Bol sulama şarttır', 'Hasat el emeği gerektirir'],
    'potato': ['Serin iklimi sever', 'Hafif toprak tercih eder', 'Düzenli çapalama gerekir'],
    'tomato': ['Sera veya açıkta yetişir', 'Düzenli sulama önemli', 'Destek sistemi gerekir'],
    'watermelon': ['Sıcak yaz aylarını sever', 'Geniş alan gerektirir', 'Bol su ister'],
    'grapes': ['Çok yıllık bitkidir', 'Budama önemlidir', 'Drenajlı toprak sever'],
    'pomegranate': ['Sıcak yazları sever', 'Kuraklığa dayanıklıdır', 'Az bakım gerektirir'],
    'orange': ['Akdeniz iklimi ister', 'Dondan koruma şart', 'Düzenli sulama gerekir'],
    'kidneybeans': ['İlkbahar ekimi yapılır', 'Düzenli sulama önemli', 'Çapa ile ot kontrolü gerekir'],
    'soybean': ['Sıcak iklimı sever', 'Azot bağlayan bitkidir', 'Derin toprak tercih eder'],
    'groundnut': ['Kumlu toprak sever', 'Sıcak iklim gerektirir', 'Hasat öncesi kurutma önemli'],
    'onion': ['Soğuk iklimi tolere eder', 'Yüzlek sulama yapılır', 'Yabancı ot kontrolü şart'],
    'pepper': ['Sıcak ortam sever', 'Düzenli sulama gerekir', 'Sera üretimi yaygındır'],
    'strawberry': ['Toprağı sürekli nemli tutulmalı', 'Malçlama çürümeyi önler', 'İlkbahar ekimi idealdir'],
    'plum': ['İlkbahar geç donlarına dikkat edilmeli', 'Budama kışın yapılmalı', 'Meyve seyreltmesi yapılabilir'],
    'cucumber': ['Askıya alınarak yetiştirilebilir', 'Düzenli sulanmalıdır', 'Sabah hasat edilmeli'],
    'lemon': ['Dondan korunmalıdır', 'Demir takviyesi gerekebilir', 'Süzek toprak sever'],
  };

  // Türkçe'den İngilizce'ye bitki adı dönüşümü
  static const Map<String, String> cropNamesTrToEn = {
    'buğday': 'wheat',
    'arpa': 'barley',
    'mısır': 'maize',
    'pirinç': 'rice',
    'mercimek': 'lentil',
    'nohut': 'chickpea',
    'kuru fasulye': 'kidneybeans',
    'fasulye': 'kidneybeans',
    'ayçiçeği': 'sunflower',
    'pamuk': 'cotton',
    'soya fasulyesi': 'soybean',
    'soya': 'soybean',
    'yer fıstığı': 'groundnut',
    'fıstık': 'groundnut',
    'üzüm': 'grapes',
    'karpuz': 'watermelon',
    'nar': 'pomegranate',
    'portakal': 'orange',
    'patates': 'potato',
    'domates': 'tomato',
    'soğan': 'onion',
    'biber': 'pepper',
    'çilek': 'strawberry',
    'erik': 'plum',
    'salatalık': 'cucumber',
    'hıyar': 'cucumber',
    'limon': 'lemon',
  };

  // Detaylı yetiştirme rehberi
  static const Map<String, CropGrowingGuide> growingGuides = {
    'wheat': CropGrowingGuide(
      plantingTime: 'Ekim-Kasım (Kışlık), Şubat-Mart (Yazlık)',
      harvestTime: 'Haziran-Temmuz',
      soilPreparation: 'Derin sürüm yapılmalı, toprak iyice ufalanmalı. Ekim öncesi taban gübresi verilmeli.',
      wateringNeeds: 'Kardeşlenme ve başaklanma dönemlerinde sulama kritik. Haftada 1-2 sulama yeterli.',
      fertilization: 'Ekimde DAP (18-46-0) dekara 20-25 kg, ilkbaharda üre 15-20 kg/da.',
      pestControl: 'Pas hastalığı ve süne-kımıl zararlılarına dikkat. Gerekirse fungisit ve insektisit uygulanır.',
      harvestingTips: 'Tane nemi %14 altına düştüğünde hasat edilir. Biçerdöverle hasat idealdir.',
    ),
    'barley': CropGrowingGuide(
      plantingTime: 'Ekim-Kasım (Kışlık), Şubat-Mart (Yazlık)',
      harvestTime: 'Mayıs-Haziran',
      soilPreparation: 'Orta derin sürüm yeterli. Tuzlu topraklara buğdaydan daha toleranslı.',
      wateringNeeds: 'Kardeşlenme döneminde sulama önemli. Kuraklığa buğdaydan dayanıklı.',
      fertilization: 'Ekimde kompoze gübre (15-15-15) 20 kg/da, başaklanmada azot takviyesi.',
      pestControl: 'Yaprak hastalıkları ve yaprak bitlerine karşı önlem alınmalı.',
      harvestingTips: 'Tane nemi %13 civarında hasat. Bira arpası için protein oranı önemli.',
    ),
    'maize': CropGrowingGuide(
      plantingTime: 'Nisan-Mayıs (Ana ürün), Haziran-Temmuz (İkinci ürün)',
      harvestTime: 'Eylül-Ekim (Ana), Kasım (İkinci ürün)',
      soilPreparation: 'Derin sürüm, iyi drenaj önemli. Sıra arası 70 cm, sıra üzeri 20-25 cm.',
      wateringNeeds: 'Püskül çıkışı ve koçan dolumu döneminde bol sulama şart. Haftada 2-3 sulama.',
      fertilization: 'Ekimde 20-20-0 taban gübresi 25 kg/da, diz boyu ve püskülde azot 20 kg/da.',
      pestControl: 'Mısır kurdu, yaprak biti ve koçan kurdu ana zararlılar. Biyolojik mücadele tercih edilmeli.',
      harvestingTips: 'Tane nemi %24-26 iken silaj, %14 altında tane mısır hasadı yapılır.',
    ),
    'rice': CropGrowingGuide(
      plantingTime: 'Mayıs-Haziran',
      harvestTime: 'Eylül-Ekim',
      soilPreparation: 'Çeltik tarlaları düzlenmeli, su tutabilmeli. Çamur halinde hazırlanır.',
      wateringNeeds: 'Sürekli 5-10 cm su seviyesi tutulmalı. Hasattan 2 hafta önce su kesilir.',
      fertilization: 'Dikimde azot-fosfor, kardeşlenmede ve başaklanmada azot takviyesi.',
      pestControl: 'Çeltik yanıklığı, yaprak leke hastalığı ve pirinç biti ana sorunlar.',
      harvestingTips: 'Salkımların %85\'i sarardığında hasat. Tane nemi %20-24 olmalı.',
    ),
    'tomato': CropGrowingGuide(
      plantingTime: 'Fide dikimi: Mart-Mayıs (Açıkta), Yıl boyu (Sera)',
      harvestTime: 'Haziran-Ekim (Açıkta), Yıl boyu (Sera)',
      soilPreparation: 'Derin, organik maddece zengin toprak. Sıra arası 100-120 cm, sıra üzeri 40-50 cm.',
      wateringNeeds: 'Düzenli ve damla sulama ideal. Aşırı sulama meyve çatlamasına neden olur.',
      fertilization: 'Dikimde taban gübresi, meyve tutumunda potasyum ve kalsiyum takviyesi önemli.',
      pestControl: 'Yaprak küfü, beyaz sinek ve domates güvesi ana sorunlar. Entegre mücadele uygulanmalı.',
      harvestingTips: 'Pembe olum döneminde hasat sofralık için, kırmızı olumda salça için ideal.',
    ),
    'potato': CropGrowingGuide(
      plantingTime: 'Şubat-Nisan (İlkbahar), Ağustos-Eylül (Sonbahar)',
      harvestTime: 'Haziran-Temmuz (İlkbahar ekimi), Kasım-Aralık (Sonbahar ekimi)',
      soilPreparation: 'Hafif, kumlu-tınlı toprak ideal. Derin sürüm, yumru yatağı hazırlığı önemli.',
      wateringNeeds: 'Yumru oluşumu döneminde düzenli sulama kritik. Aşırı su çürüklüğe neden olur.',
      fertilization: 'Dikimde NPK dengeli gübre, yumru şişmesinde potasyum takviyesi.',
      pestControl: 'Patates böceği, mildiyö ve virüs hastalıkları ana sorunlar. Sertifikalı tohumluk kullanın.',
      harvestingTips: 'Bitki sapları sararmaya başladığında hasat. Yumrular gölgede kurutulur.',
    ),
    'pepper': CropGrowingGuide(
      plantingTime: 'Fide dikimi: Nisan-Mayıs (Açıkta), Şubat (Sera)',
      harvestTime: 'Temmuz-Ekim',
      soilPreparation: 'Organik maddece zengin, iyi drene toprak. Sıra arası 70 cm, sıra üzeri 40 cm.',
      wateringNeeds: 'Düzenli sulama, kök bölgesine damla sulama ideal. Yaprak ıslatılmamalı.',
      fertilization: 'Dikimde taban gübresi, çiçeklenme ve meyve döneminde potasyum-kalsiyum.',
      pestControl: 'Yaprak bitleri, trips ve solgunluk hastalıkları. Dayanıklı çeşitler tercih edilmeli.',
      harvestingTips: 'Yeşil biber için erken, kırmızı için tam olgunlukta hasat. Keskin bıçakla kesilir.',
    ),
    'onion': CropGrowingGuide(
      plantingTime: 'Eylül-Ekim (Kışlık), Şubat-Mart (Yazlık)',
      harvestTime: 'Mayıs-Haziran (Kışlık), Temmuz-Ağustos (Yazlık)',
      soilPreparation: 'Tınlı-kumlu toprak ideal. Yüzlek sürüm, düzgün tohum yatağı hazırlığı.',
      wateringNeeds: 'Karık sulama yaygın. Hasat öncesi 2-3 hafta sulama kesilir.',
      fertilization: 'Dikimde fosforlu gübre, büyüme döneminde azot. Fazla azot depolamayı bozar.',
      pestControl: 'Soğan sineği, mildiyö ve mor leke hastalığı. Münavebe önemli.',
      harvestingTips: 'Yaprakların %50\'si devrildiğinde hasat. Tarlada 1-2 hafta kurutma.',
    ),
    'sunflower': CropGrowingGuide(
      plantingTime: 'Nisan-Mayıs',
      harvestTime: 'Ağustos-Eylül',
      soilPreparation: 'Derin köklü bitki, derin sürüm önemli. Sıra arası 70 cm, sıra üzeri 25-30 cm.',
      wateringNeeds: 'Çiçeklenme döneminde sulama kritik. Kuraklığa orta derecede toleranslı.',
      fertilization: 'Ekimde NPK 15-15-15 gübre 30 kg/da, başak dönemi öncesi azot takviyesi.',
      pestControl: 'Ayçiçeği güvesi, mildiyö ve pas hastalıkları ana sorunlar.',
      harvestingTips: 'Tablaların arkası sarardığında, nem %9-10 olunca hasat. Kuşlara dikkat.',
    ),
    'cotton': CropGrowingGuide(
      plantingTime: 'Nisan-Mayıs',
      harvestTime: 'Eylül-Kasım',
      soilPreparation: 'Derin sürüm, düzgün tohum yatağı. Sıra arası 70-100 cm.',
      wateringNeeds: 'Çiçeklenme ve koza açımı döneminde bol sulama. 7-10 günde bir.',
      fertilization: 'Ekimde taban gübresi, çiçeklenme öncesi ve koza döneminde azot.',
      pestControl: 'Yeşil kurt, pembe kurt ve yaprak bitleri. Entegre mücadele şart.',
      harvestingTips: '%60 kozalar açıldığında ilk el, sonra 2-3 el daha toplama.',
    ),
    'grapes': CropGrowingGuide(
      plantingTime: 'Ocak-Mart (Çelik dikimi)',
      harvestTime: 'Ağustos-Ekim (Çeşide göre)',
      soilPreparation: 'Derin, drenajlı toprak. Çukur açılır, organik gübre karıştırılır.',
      wateringNeeds: 'Meyve tutumu ve irileşme döneminde sulama. Olgunlaşmada sulama azaltılır.',
      fertilization: 'Kış dormansında organik gübre, ilkbaharda azot, meyve döneminde potasyum.',
      pestControl: 'Külleme, mildiyö ve salkım güvesi ana sorunlar. Düzenli ilaçlama programı.',
      harvestingTips: 'Şeker oranı (Brix) istenilen seviyeye ulaşınca hasat. Sabah erken saatlerde.',
    ),
    'watermelon': CropGrowingGuide(
      plantingTime: 'Nisan-Mayıs',
      harvestTime: 'Temmuz-Ağustos',
      soilPreparation: 'Kumlu-tınlı toprak. Ocak usulü veya düz ekim. Geniş sıra arası (2-3 m).',
      wateringNeeds: 'Meyve irileşme döneminde bol sulama. Olgunlaşmada sulama kesilir.',
      fertilization: 'Dikimde fosfor-potasyum ağırlıklı, meyve tutumunda azot takviyesi.',
      pestControl: 'Yaprak bitleri, kırmızı örümcek ve fusarium solgunluğu. Aşılı fide kullanımı.',
      harvestingTips: 'Sap bağlantısındaki suluk kuruyunca, vurunca tok ses verince hasat.',
    ),
    'pomegranate': CropGrowingGuide(
      plantingTime: 'Şubat-Mart veya Kasım-Aralık',
      harvestTime: 'Eylül-Kasım',
      soilPreparation: 'Kireçli, drenajlı toprak sever. Çukur 60x60x60 cm açılır.',
      wateringNeeds: 'Kuraklığa dayanıklı ama meyve kalitesi için düzenli sulama önemli.',
      fertilization: 'Kış ayında organik gübre, ilkbaharda NPK, meyve döneminde potasyum.',
      pestControl: 'Nar içkurdu, yaprak bitleri ve çürüklük hastalıkları. Budama hijyeni önemli.',
      harvestingTips: 'Kabuk rengi çeşide özgü renge ulaşınca, hafif basınçla yumuşayınca hasat.',
    ),
    'orange': CropGrowingGuide(
      plantingTime: 'Şubat-Nisan veya Eylül-Ekim',
      harvestTime: 'Kasım-Mart (Çeşide göre)',
      soilPreparation: 'Derin, drenajlı toprak. Çukur 80x80x80 cm. Don riski olmayan yerlerde.',
      wateringNeeds: 'Yaz aylarında düzenli sulama şart. Damla sulama ideal.',
      fertilization: 'İlkbahar ve sonbaharda NPK, yaprak gübresi ile mikro element takviyesi.',
      pestControl: 'Kırmızı örümcek, yaprak bitleri ve kabuklubitlere dikkat. Kışlık yağ uygulaması.',
      harvestingTips: 'Kabuk rengi turunculaştığında, tatla kontrol edilerek hasat.',
    ),
    'lentil': CropGrowingGuide(
      plantingTime: 'Ekim-Kasım (Kışlık), Şubat-Mart (Yazlık)',
      harvestTime: 'Haziran-Temmuz',
      soilPreparation: 'Orta derin sürüm. Yabancı otlardan temiz tohum yatağı.',
      wateringNeeds: 'Çiçeklenme döneminde bir sulama yeterli. Kuraklığa dayanıklı.',
      fertilization: 'Azot bağlayan bitki, fosfor ve potasyum yeterli. DAP 15-20 kg/da.',
      pestControl: 'Mercimek antraknozu ve yaprak bitleri. Tohum ilaçlaması önemli.',
      harvestingTips: 'Alt baklaların kahverengileşmesiyle hasat. Tane dökümüne dikkat.',
    ),
    'chickpea': CropGrowingGuide(
      plantingTime: 'Şubat-Mart',
      harvestTime: 'Haziran-Temmuz',
      soilPreparation: 'Derin, iyi drene toprak. Pulluk + diskaro ile hazırlık.',
      wateringNeeds: 'Çiçeklenme ve bakla dolumu döneminde sulama faydalı.',
      fertilization: 'Azot bağlayıcı, fosfor ve potasyum gübrelemesi yeterli.',
      pestControl: 'Nohut yanıklığı ve antraknozu ciddi sorun. Dayanıklı çeşit seçimi.',
      harvestingTips: 'Yapraklar sarardığında, baklalar sertleşince hasat.',
    ),
    'kidneybeans': CropGrowingGuide(
      plantingTime: 'Nisan-Mayıs',
      harvestTime: 'Ağustos-Eylül',
      soilPreparation: 'Organik maddece zengin, hafif toprak. Sıra arası 50 cm, sıra üzeri 10 cm.',
      wateringNeeds: 'Çiçeklenme ve bakla dolumu döneminde düzenli sulama kritik.',
      fertilization: 'Azot bağlayıcı, fosfor-potasyum ağırlıklı gübre yeterli.',
      pestControl: 'Yaprak lekeleri, pas ve yaprak bitleri. Tohum ilaçlaması önerilir.',
      harvestingTips: 'Baklalar sararmaya başladığında hasat. Tarlada kurutma yapılır.',
    ),
    'soybean': CropGrowingGuide(
      plantingTime: 'Nisan-Mayıs (Ana ürün), Haziran (İkinci ürün)',
      harvestTime: 'Eylül-Ekim',
      soilPreparation: 'Derin, drenajlı toprak. Sıra arası 70 cm, sıra üzeri 4-5 cm.',
      wateringNeeds: 'Çiçeklenme ve bakla dolumu döneminde sulama şart.',
      fertilization: 'İlk ekim yapılan yerlerde bakteri aşılaması. Fosfor-potasyum gübresi.',
      pestControl: 'Yaprak bitleri, kırmızı örümcek ve bakteri yanıklığı.',
      harvestingTips: 'Yapraklar döküldüğünde, tane nemi %13 altında hasat.',
    ),
    'groundnut': CropGrowingGuide(
      plantingTime: 'Nisan-Mayıs',
      harvestTime: 'Eylül-Ekim',
      soilPreparation: 'Kumlu, hafif toprak şart. Kireç oranı düşük olmalı.',
      wateringNeeds: 'Çiçeklenme ve meyve oluşumu döneminde düzenli sulama.',
      fertilization: 'Azot bağlayıcı, kalsiyum ve fosfor önemli. Jips uygulaması faydalı.',
      pestControl: 'Yaprak leke hastalıkları ve toprak kökenli hastalıklar.',
      harvestingTips: 'Yapraklar sarardığında söküm. İç olgunluk kontrol edilmeli.',
    ),
    'strawberry': CropGrowingGuide(
      plantingTime: 'Ekim-Kasım veya Mart-Nisan',
      harvestTime: 'Mayıs-Temmuz',
      soilPreparation: 'Kumlu-tınlı ve süzek topraklar hazırlanır. Yüksek sırtlar oluşturulup malç naylonu serilir.',
      wateringNeeds: 'Meyve gelişimi süresince damlama yöntemiyle her gün veya gün aşırı sulanmalıdır.',
      fertilization: 'Dikim öncesi çiftlik gübresi, gelişim döneminde fosfor ve potasyum takviyesi.',
      pestControl: 'Kırmızı örümcek, yaprak bitleri ve külleme mantarına karşı koruyucu ilaçlama yapılır.',
      harvestingTips: 'Meyveler tamamen kırmızılaştığında sabah serinliğinde sapıyla birlikte koparılır.',
    ),
    'plum': CropGrowingGuide(
      plantingTime: 'Kasım-Aralık (Açık kök) veya Mart-Nisan (Tüplü fidan)',
      harvestTime: 'Mayıs-Ağustos (Çeşide göre)',
      soilPreparation: 'Fidan çukurları 60x60 cm açılır. Dip kısma organik kompost ve üst toprak karıştırılarak doldurulur.',
      wateringNeeds: 'Meyve büyüme ve olgunlaşma dönemlerinde haftada 1-2 kez derin sulama yapılmalıdır.',
      fertilization: 'Her yıl ilkbahar başında kompoze NPK gübresi, sonbaharda organik gübre verilir.',
      pestControl: 'Monilya (mumya) ve yaprak delen hastalıkları ile erik testereli arısı zararlısına dikkat edilmelidir.',
      harvestingTips: 'Meyveler çeşidin olgunluk sertliğine ve rengine ulaştığında ezilmeden toplanır.',
    ),
    'cucumber': CropGrowingGuide(
      plantingTime: 'Nisan-Mayıs',
      harvestTime: 'Haziran-Eylül',
      soilPreparation: 'Killi-tınlı, zengin topraklar tercih edilir. Sıra arası 100 cm, sıra üzeri 40-50 cm olarak ekilir.',
      wateringNeeds: 'Su ihtiyacı yüksektir. Meyvelerin acılaşmaması için her gün düzenli damlama sulama yapılmalıdır.',
      fertilization: 'Hızlı büyüme için gelişim boyunca azot ve fosfor takviyeli kompoze gübreler.',
      pestControl: 'Külleme, mildiyö mantarı ve yaprak bitlerine karşı biyolojik veya kimyasal mücadele.',
      harvestingTips: 'Meyveler çeşide özgü büyüklüğe ulaştığında körpeyken makas yardımıyla hasat edilir.',
    ),
    'lemon': CropGrowingGuide(
      plantingTime: 'Mart-Nisan veya Eylül-Ekim',
      harvestTime: 'Kasım-Mart',
      soilPreparation: 'Drenajı iyi, kireçsiz fidan yatakları hazırlanır. Don rüzgarlarından korunaklı cepheler seçilir.',
      wateringNeeds: 'Yaz aylarında 3-5 günde bir bol sulanmalıdır. Kışın toprak kuruluğuna göre sulama azaltılır.',
      fertilization: 'İlkbaharda azot ve mikro element (çinko, demir), yaz başında potasyum takviyesi.',
      pestControl: 'Uçkurutan hastalığı, narenciye kırmızı örümceği ve unlu bit zararlıları takip edilmelidir.',
      harvestingTips: 'Kabuk limon sarısı rengine döndüğünde makasla sapı kesilerek hasat edilir.',
    ),
  };

  // Autocomplete için bitki arama
  static List<String> searchCrops(String query) {
    if (query.isEmpty) return [];
    
    final normalizedQuery = query.toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ş', 's')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c');
    
    final results = <String>[];
    
    for (final entry in cropNamesTr.entries) {
      final turkishName = entry.value.toLowerCase();
      final normalizedTurkish = turkishName
          .replaceAll('ı', 'i')
          .replaceAll('ğ', 'g')
          .replaceAll('ü', 'u')
          .replaceAll('ş', 's')
          .replaceAll('ö', 'o')
          .replaceAll('ç', 'c');
      
      if (normalizedTurkish.contains(normalizedQuery) || 
          entry.key.contains(normalizedQuery)) {
        results.add(entry.value);
      }
    }
    
    return results;
  }

  // Türkçe isimden İngilizce isme dönüşüm
  static String? turkishToEnglish(String turkishName) {
    final normalized = turkishName.toLowerCase().trim();
    return cropNamesTrToEn[normalized];
  }

  // Tüm Türkçe bitki isimlerini getir
  static List<String> getAllCropNamesTurkish() {
    return cropNamesTr.values.toList()..sort();
  }

  static String getCurrentSeason() {
    final month = DateTime.now().month;
    if (month >= 3 && month <= 5) return 'SPRING';
    if (month >= 6 && month <= 8) return 'SUMMER';
    if (month >= 9 && month <= 11) return 'AUTUMN';
    return 'WINTER';
  }

  static String getSeasonTurkish(String season) {
    switch (season) {
      case 'SPRING': return 'İlkbahar';
      case 'SUMMER': return 'Yaz';
      case 'AUTUMN': return 'Sonbahar';
      case 'WINTER': return 'Kış';
      default: return season;
    }
  }

  static CropRecommendationResult getRecommendations({
    required String cityName,
    required SoilType soilType,
    required SoilProperties soilProperties,
    String? season,
  }) {
    final currentSeason = season ?? getCurrentSeason();
    final climate = ClimateService.getCityClimate(cityName);
    
    if (climate == null) {
      throw Exception('Şehir bulunamadı: $cityName');
    }

    final recommended = <CropInfo>[];
    final notRecommended = <CropInfo>[];

    // Toprak türüne uygun ürünleri öncelikle değerlendir
    final suitableForSoil = soilSuitableCrops[soilType] ?? [];

    for (final crop in trAllowlist) {
      final rules = cropRules[crop];
      final seasons = plantingSeasons[crop] ?? [];
      
      // Skor hesapla
      double score = 0.5; // Başlangıç skoru
      final reasons = <String>[];
      
      // 1. Toprak uygunluğu (+0.2)
      if (suitableForSoil.contains(crop)) {
        score += 0.2;
        reasons.add('Toprak türüne uygun');
      }

      // 2. Mevsim uygunluğu (+0.15)
      if (seasons.contains(currentSeason)) {
        score += 0.15;
        reasons.add('Ekim mevsimi uygun');
      } else {
        score -= 0.1;
        reasons.add('Ekim mevsimi değil');
      }

      // 3. İklim uygunluğu
      if (rules != null) {
        final climateScore = _calculateClimateScore(
          rules: rules,
          temp: climate.avgTemperature,
          rain: climate.avgRainfall,
          ph: soilProperties.ph,
        );
        score += climateScore.score;
        reasons.addAll(climateScore.reasons);
      }

      // 4. pH uygunluğu kontrolü
      if (rules != null) {
        if (soilProperties.ph >= (rules.phMin ?? 0) && 
            soilProperties.ph <= (rules.phMax ?? 14)) {
          score += 0.1;
        } else {
          score -= 0.15;
          reasons.add('pH uygun değil');
        }
      }

      // Skoru normalize et
      score = score.clamp(0.0, 1.0);

      final cropInfo = CropInfo(
        englishName: crop,
        turkishName: cropNamesTr[crop] ?? crop,
        score: score,
        reason: reasons.join(', '),
        tips: cropTips[crop] ?? [],
      );

      if (score >= 0.4) {
        recommended.add(cropInfo);
      } else {
        notRecommended.add(cropInfo);
      }
    }

    // Skora göre sırala
    recommended.sort((a, b) => b.score.compareTo(a.score));
    notRecommended.sort((a, b) => b.score.compareTo(a.score));

    return CropRecommendationResult(
      cityName: cityName,
      season: currentSeason,
      soilType: soilType,
      climate: climate,
      soilProperties: soilProperties,
      recommendations: recommended.take(8).toList(),
      notRecommended: notRecommended.take(5).toList(),
    );
  }

  static _ClimateScoreResult _calculateClimateScore({
    required CropRules rules,
    required double temp,
    required double rain,
    required double ph,
  }) {
    double score = 0;
    final reasons = <String>[];

    // Sıcaklık kontrolü
    if (rules.tempMin != null && temp < rules.tempMin!) {
      final diff = rules.tempMin! - temp;
      score -= min(0.2, diff * 0.02);
      reasons.add('Sıcaklık düşük');
    } else if (rules.tempMax != null && temp > rules.tempMax!) {
      final diff = temp - rules.tempMax!;
      score -= min(0.2, diff * 0.02);
      reasons.add('Sıcaklık yüksek');
    } else {
      score += 0.15;
      reasons.add('Sıcaklık uygun');
    }

    // Yağış kontrolü
    if (rules.rainMin != null && rain < rules.rainMin!) {
      final ratio = rain / rules.rainMin!;
      score -= 0.15 * (1 - ratio);
      reasons.add('Yağış yetersiz');
    } else if (rules.rainMax != null && rain > rules.rainMax!) {
      reasons.add('Yağış fazla');
      score -= 0.1;
    } else {
      score += 0.1;
      reasons.add('Yağış uygun');
    }

    return _ClimateScoreResult(score: score, reasons: reasons);
  }

  CropInfo querySingleCrop({
    required String cropName,
    required SoilType soilType,
    required SoilProperties soilProperties,
    required CityClimateData climate,
  }) {
    // Önce Türkçe ismi İngilizce'ye çevir
    String englishName = cropName.toLowerCase().trim();
    
    // Türkçe isim kontrolü
    final convertedName = turkishToEnglish(cropName);
    if (convertedName != null) {
      englishName = convertedName;
    }
    
    // Hala bulunamadıysa, cropNamesTr'den ters arama yap
    if (!cropRules.containsKey(englishName)) {
      for (final entry in cropNamesTr.entries) {
        if (entry.value.toLowerCase() == cropName.toLowerCase().trim()) {
          englishName = entry.key;
          break;
        }
      }
    }
    
    double score = 0.0;
    final reasons = <String>[];

    final rules = cropRules[englishName];
    
    // Bitki bulunamadıysa
    if (rules == null) {
      return CropInfo(
        englishName: englishName,
        turkishName: cropName,
        score: 0.0,
        reason: 'Bu bitki veritabanında bulunamadı. Lütfen listeden bir bitki seçin.',
        tips: [],
      );
    }

    if (soilSuitableCrops[soilType]?.contains(englishName) ?? false) {
      score += 0.3;
      reasons.add('Bu toprak türü için uygun');
    } else {
      score -= 0.1;
      reasons.add('Bu toprak türü için ideal değil ancak yetişebilir');
    }

    final climateScore = _calculateClimateScore(
      rules: rules,
      temp: climate.avgTemperature,
      rain: climate.avgRainfall,
      ph: soilProperties.ph,
    );
    score += climateScore.score;
    reasons.addAll(climateScore.reasons);

    if (soilProperties.ph >= (rules.phMin ?? 0) && 
        soilProperties.ph <= (rules.phMax ?? 14)) {
      score += 0.1;
      reasons.add('pH değeri uygun');
    } else {
      score -= 0.15;
      reasons.add('pH değeri ideal aralıkta değil');
    }
    
    // Minimum skor 0.1 olsun (bitki bulundu ama çok uygun değil)
    score = score.clamp(0.1, 1.0);

    return CropInfo(
      englishName: englishName,
      turkishName: cropNamesTr[englishName] ?? cropName,
      score: score,
      reason: reasons.join(', '),
      tips: cropTips[englishName] ?? [],
    );
  }
  
  // Yetiştirme rehberini getir
  static CropGrowingGuide? getGrowingGuide(String cropName) {
    // Önce İngilizce isimle dene
    if (growingGuides.containsKey(cropName.toLowerCase())) {
      return growingGuides[cropName.toLowerCase()];
    }
    
    // Türkçe isimden İngilizce'ye çevir
    final englishName = turkishToEnglish(cropName);
    if (englishName != null && growingGuides.containsKey(englishName)) {
      return growingGuides[englishName];
    }
    
    // cropNamesTr'den ters arama
    for (final entry in cropNamesTr.entries) {
      if (entry.value.toLowerCase() == cropName.toLowerCase().trim()) {
        return growingGuides[entry.key];
      }
    }
    
    return null;
  }
}

class CropRules {
  final double? tempMin;
  final double? tempMax;
  final double? rainMin;
  final double? rainMax;
  final double? phMin;
  final double? phMax;

  const CropRules({
    this.tempMin,
    this.tempMax,
    this.rainMin,
    this.rainMax,
    this.phMin,
    this.phMax,
  });
}

class _ClimateScoreResult {
  final double score;
  final List<String> reasons;

  _ClimateScoreResult({required this.score, required this.reasons});
}
