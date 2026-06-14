import 'dart:io';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class PlantCareInfo {
  final String turkishName;
  final String scientificName;
  final String description;
  final String wateringNeeds;
  final String wateringFrequency;
  final String sunlight;
  final String temperature;
  final String humidity;
  final String soilType;
  final String fertilization;
  final String pruning;
  final List<String> commonDiseases;
  final List<String> tips;

  const PlantCareInfo({
    required this.turkishName,
    required this.scientificName,
    required this.description,
    required this.wateringNeeds,
    required this.wateringFrequency,
    required this.sunlight,
    required this.temperature,
    required this.humidity,
    required this.soilType,
    required this.fertilization,
    required this.pruning,
    required this.commonDiseases,
    required this.tips,
  });
}

class PlantDiseaseInfo {
  final String turkishName;
  final String description;
  final String severity;
  final List<String> symptoms;
  final List<String> causes;
  final List<String> treatments;
  final List<String> preventions;

  const PlantDiseaseInfo({
    required this.turkishName,
    required this.description,
    required this.severity,
    required this.symptoms,
    required this.causes,
    required this.treatments,
    required this.preventions,
  });
}

class PlantClassificationResult {
  final String label;
  final double confidence;
  final Map<String, double> allProbabilities;

  PlantClassificationResult({
    required this.label,
    required this.confidence,
    this.allProbabilities = const {},
  });

  String get plantName => label.split('___').first.replaceAll('_', ' ');
  String get diseaseName {
    final parts = label.split('___');
    if (parts.length > 1) {
      return parts.last.replaceAll('_', ' ');
    }
    return '';
  }

  bool get isHealthy => diseaseName.toLowerCase().contains('healthy');

  PlantCareInfo? get careInfo => TFLitePlantService.plantCareMap[plantName.toLowerCase()];
  PlantDiseaseInfo? get diseaseInfo =>
      isHealthy ? null : TFLitePlantService.diseaseInfoMap[label];
}

class TFLitePlantService {
  static const String modelPath = 'assets/models/model.tflite';
  static const String labelsPath = 'assets/models/labels.txt';
  static const double confidenceThreshold = 0.75;

  Interpreter? _interpreter;
  List<String> _labels = [];
  bool _isInitialized = false;

  // ─── Bitki bakım bilgileri ───
  static const Map<String, PlantCareInfo> plantCareMap = {
    'apple': PlantCareInfo(
      turkishName: 'Elma',
      scientificName: 'Malus domestica',
      description: 'Elma, ılıman iklimlerde yetişen en yaygın meyve ağaçlarından biridir.',
      wateringNeeds: 'Orta düzeyde sulama gerektirir. Toprak nemli tutulmalı ancak su baskınından kaçınılmalıdır.',
      wateringFrequency: 'Yaz aylarında haftada 2-3 kez, kış aylarında haftada 1 kez',
      sunlight: 'Tam güneş (günde en az 6-8 saat)',
      temperature: '15-25°C arası ideal, -30°C\'ye kadar soğuğa dayanabilir',
      humidity: '%50-70 arası ideal nem',
      soilType: 'İyi drene olan, hafif asidik toprak (pH 6.0-7.0)',
      fertilization: 'İlkbaharda azotlu gübre, sonbaharda potasyum ve fosfor takviyesi',
      pruning: 'Kış dormansında budama yapılmalı. Ölü ve hasta dallar çıkarılmalı.',
      commonDiseases: ['Elma karalekesi', 'Siyah çürüklük', 'Sedir elma pası', 'Külleme'],
      tips: [
        'Ağaçlar arası mesafe en az 4-5 metre olmalı',
        'Tozlaşma için en az 2 farklı çeşit dikilmeli',
        'Meyve seyreltme yapılarak kalite artırılabilir',
        'Kış ilaçlaması ihmal edilmemeli',
      ],
    ),
    'blueberry': PlantCareInfo(
      turkishName: 'Yaban Mersini',
      scientificName: 'Vaccinium corymbosum',
      description: 'Yaban mersini, asidik topraklarda yetişen antioksidan açısından zengin bir meyvedir.',
      wateringNeeds: 'Düzenli ve bol sulama gerektirir. Kök bölgesi sürekli nemli tutulmalıdır.',
      wateringFrequency: 'Haftada 3-4 kez, sıcak havalarda günlük',
      sunlight: 'Tam güneş veya yarı gölge (günde 6-8 saat)',
      temperature: '16-25°C arası ideal, soğuklama ihtiyacı var',
      humidity: '%60-80 arası yüksek nem sever',
      soilType: 'Çok asidik toprak (pH 4.5-5.5), organik maddece zengin',
      fertilization: 'Asidik gübre (sülfür bazlı) kullanılmalı, aşırı azottan kaçınılmalı',
      pruning: 'Kış sonunda eski dallar çıkarılmalı, 5 yaş üstü dallar budanmalı',
      commonDiseases: ['Botrytis', 'Antraknozu', 'Kök çürüklüğü'],
      tips: [
        'pH 4.5-5.5 arasında tutulmalı, kükürt ile düşürülebilir',
        'Malçlama ile kök bölgesi korunmalı',
        'Kuş ağı ile meyveler korunmalı',
        'Tozlaşma için birden fazla çeşit dikilmeli',
      ],
    ),
    'cherry (including sour)': PlantCareInfo(
      turkishName: 'Kiraz / Vişne',
      scientificName: 'Prunus avium / Prunus cerasus',
      description: 'Kiraz ve vişne, ılıman iklimde yetişen, çiçekleriyle de güzel meyve ağaçlarıdır.',
      wateringNeeds: 'Orta düzeyde sulama. Meyve döneminde sulama artırılmalı ancak aşırıya kaçılmamalı.',
      wateringFrequency: 'Haftada 2-3 kez derin sulama',
      sunlight: 'Tam güneş (günde en az 6 saat)',
      temperature: '15-25°C arası ideal, soğuklama ihtiyacı yüksek',
      humidity: '%50-70 arası nem',
      soilType: 'İyi drene olan, hafif asidik-nötr toprak (pH 6.0-7.5)',
      fertilization: 'İlkbaharda dengeli NPK gübresi, aşırı azottan kaçınılmalı',
      pruning: 'Yaz budaması tercih edilir, gümüş yaprak hastalığından korunmak için',
      commonDiseases: ['Külleme', 'Yaprak delici', 'Kiraz sineği', 'Monilya'],
      tips: [
        'Rüzgara karşı korunaklı alan seçilmeli',
        'Geç donlara karşı önlem alınmalı',
        'Hasat zamanı dikkatli olunmalı, çatlama riski var',
        'Düzenli budama ile havalandırma sağlanmalı',
      ],
    ),
    'corn (maize)': PlantCareInfo(
      turkishName: 'Mısır',
      scientificName: 'Zea mays',
      description: 'Mısır, dünyada en yaygın yetiştirilen tahıl bitkilerinden biridir.',
      wateringNeeds: 'Bol sulama gerektirir, özellikle püskül ve koçan döneminde kritik öneme sahiptir.',
      wateringFrequency: 'Haftada 2-3 kez derin sulama, sıcak dönemde daha sık',
      sunlight: 'Tam güneş (günde en az 8 saat)',
      temperature: '20-30°C arası ideal, dona dayanıksız',
      humidity: '%50-80 arası nem',
      soilType: 'Derin, verimli, iyi drene olan toprak (pH 5.8-7.0)',
      fertilization: 'Ekimde taban gübresi, diz boyu ve püskülde azotlu üst gübre',
      pruning: 'Budama gerekmez, yan sürgünler çıkarılabilir',
      commonDiseases: ['Cercospora yaprak lekesi', 'Pas hastalığı', 'Kuzey yaprak yanıklığı', 'Koçan kurdu'],
      tips: [
        'Rüzgar tozlaşması için blok halinde ekilmeli',
        'Sıra arası 70 cm, sıra üzeri 20-25 cm',
        'Su stresi koçan dolumunu ciddi etkiler',
        'Hasat, tane nemi %14 altına düşünce yapılmalı',
      ],
    ),
  };

  // ─── Hastalık bilgileri ───
  static const Map<String, PlantDiseaseInfo> diseaseInfoMap = {
    'Apple___Apple_scab': PlantDiseaseInfo(
      turkishName: 'Elma Karalekesi',
      description: 'Venturia inaequalis mantarının neden olduğu yaygın bir elma hastalığıdır.',
      severity: 'Orta-Yüksek',
      symptoms: [
        'Yapraklarda koyu yeşil-kahverengi lekeler',
        'Meyvelerde çatlak ve kabuklu lekeler',
        'Şiddetli enfeksiyonda yaprak dökümü',
        'Meyve şekil bozukluğu',
      ],
      causes: [
        'Venturia inaequalis mantarı',
        'Nemli ve serin hava koşulları',
        'Enfekteli yaprak döküntülerinden yayılım',
      ],
      treatments: [
        'Fungisit (mankozeb, kaptan) uygulaması',
        'Enfekteli yaprakların toplanıp imha edilmesi',
        'Bakırlı ilaçlarla kış ilaçlaması',
      ],
      preventions: [
        'Dayanıklı çeşit seçimi',
        'İyi havalandırma için budama',
        'Düşen yaprakların temizlenmesi',
        'Koruyucu fungisit programı',
      ],
    ),
    'Apple___Black_rot': PlantDiseaseInfo(
      turkishName: 'Elma Siyah Çürüklüğü',
      description: 'Botryosphaeria obtusa mantarının neden olduğu ciddi bir hastalıktır.',
      severity: 'Yüksek',
      symptoms: [
        'Yapraklarda "kurbağa gözü" şeklinde lekeler',
        'Meyvelerde genişleyen siyah çürük alanlar',
        'Dal ve gövdede kanserli yaralar',
        'Mumyalaşmış meyveler',
      ],
      causes: [
        'Botryosphaeria obtusa mantarı',
        'Yaralı dokulardan giriş',
        'Sıcak ve nemli hava',
      ],
      treatments: [
        'Enfekteli dalların 15 cm sağlam dokudan budanması',
        'Fungisit uygulaması (kaptan, tiofanat-metil)',
        'Mumyalaşmış meyvelerin toplanması',
      ],
      preventions: [
        'Ölü ve hasta dalların düzenli temizliği',
        'Ağaç yaralanmalarından kaçınma',
        'Dengeli gübreleme ile ağacın güçlendirilmesi',
        'İyi havalandırma sağlayan budama',
      ],
    ),
    'Apple___Cedar_apple_rust': PlantDiseaseInfo(
      turkishName: 'Sedir-Elma Pası',
      description: 'Gymnosporangium juniperi-virginianae mantarının neden olduğu, iki konakçılı bir pas hastalığıdır.',
      severity: 'Orta',
      symptoms: [
        'Yapraklarda parlak turuncu-sarı lekeler',
        'Yaprak altında tüylü çıkıntılar',
        'Meyvelerde turuncu lekeler',
        'Şiddetli durumda erken yaprak dökümü',
      ],
      causes: [
        'Gymnosporangium mantarı',
        'Yakında bulunan sedir/ardıç ağaçlarından yayılım',
        'İlkbahar yağmurları ile spor dağılımı',
      ],
      treatments: [
        'Fungisit (miklobutanil, mankozeb) uygulaması',
        'İlkbahar başında koruyucu ilaçlama',
        'Enfekteli yaprakların toplanması',
      ],
      preventions: [
        'Dayanıklı elma çeşidi seçimi',
        'Yakındaki sedir/ardıç ağaçlarındaki gallerin temizlenmesi',
        'Erken ilkbaharda koruyucu ilaçlama programı',
        'İyi havalandırma için budama',
      ],
    ),
    'Cherry_(including_sour)___Powdery_mildew': PlantDiseaseInfo(
      turkishName: 'Kiraz Külleme Hastalığı',
      description: 'Podosphaera clandestina mantarının neden olduğu yaygın bir mantar hastalığıdır.',
      severity: 'Orta',
      symptoms: [
        'Yapraklarda beyaz-gri toz tabakası',
        'Yaprakların kıvrılması ve deforme olması',
        'Genç sürgünlerde büyüme geriliği',
        'Meyvelerde küf kaplaması',
      ],
      causes: [
        'Podosphaera clandestina mantarı',
        'Sıcak ve kuru hava koşulları',
        'Kötü havalandırma',
      ],
      treatments: [
        'Kükürt bazlı fungisit uygulaması',
        'Sistemik fungisitler (miklobutanil)',
        'Enfekteli yaprakların çıkarılması',
      ],
      preventions: [
        'İyi havalandırma için budama',
        'Aşırı azotlu gübrelemeden kaçınma',
        'Dayanıklı çeşit seçimi',
        'Erken ilkbahar ilaçlama programı',
      ],
    ),
    'Corn_(maize)___Cercospora_leaf_spot Gray_leaf_spot': PlantDiseaseInfo(
      turkishName: 'Mısır Cercospora Yaprak Lekesi (Gri Yaprak Lekesi)',
      description: 'Cercospora zeae-maydis mantarının neden olduğu yaygın bir mısır yaprak hastalığıdır.',
      severity: 'Yüksek',
      symptoms: [
        'Yapraklarda dikdörtgen, gri-kahverengi lekeler',
        'Lekeler damarlar arasında sınırlı kalır',
        'Şiddetli enfeksiyonda yaprak kuruması',
        'Verim kaybı %50\'ye ulaşabilir',
      ],
      causes: [
        'Cercospora zeae-maydis mantarı',
        'Nemli ve sıcak hava koşulları',
        'Anız üzerinde kışlayan spor kaynağı',
      ],
      treatments: [
        'Fungisit uygulaması (strobilurin grubu)',
        'Püsküllenme öncesi ilaçlama',
        'Enfekteli bitki kalıntılarının temizlenmesi',
      ],
      preventions: [
        'Dayanıklı hibrit çeşit seçimi',
        'Anız işleme ve münavebe',
        'Ekim sıklığının ayarlanması',
        'Erken ekim ile hastalıktan kaçış',
      ],
    ),
    'Corn_(maize)___Common_rust_': PlantDiseaseInfo(
      turkishName: 'Mısır Pas Hastalığı',
      description: 'Puccinia sorghi mantarının neden olduğu yaygın bir mısır hastalığıdır.',
      severity: 'Orta',
      symptoms: [
        'Yapraklarda küçük, kırmızımsı-kahverengi kabarcıklar (püstüller)',
        'Püstüller her iki yaprak yüzeyinde de oluşur',
        'Şiddetli enfeksiyonda yaprak sararması',
        'Erken olgunlaşma ve verim kaybı',
      ],
      causes: [
        'Puccinia sorghi mantarı',
        'Serin ve nemli hava koşulları',
        'Rüzgarla taşınan sporlar',
      ],
      treatments: [
        'Fungisit uygulaması gerekirse',
        'Genellikle ekonomik zarar eşiğini geçmez',
        'Ciddi durumda strobilurin/triazol fungisit',
      ],
      preventions: [
        'Dayanıklı hibrit çeşit kullanımı',
        'Erken ekim',
        'Dengeli gübreleme',
        'Tarlada temizlik',
      ],
    ),
    'Corn_(maize)___Northern_Leaf_Blight': PlantDiseaseInfo(
      turkishName: 'Mısır Kuzey Yaprak Yanıklığı',
      description: 'Exserohilum turcicum mantarının neden olduğu önemli bir mısır hastalığıdır.',
      severity: 'Yüksek',
      symptoms: [
        'Yapraklarda uzun, eliptik gri-yeşil lekeler (5-15 cm)',
        'Lekeler zamanla kahverengileşir',
        'Alt yapraklardan başlar, yukarı yayılır',
        'Şiddetli enfeksiyonda tüm yaprak kurur',
      ],
      causes: [
        'Exserohilum turcicum mantarı',
        'Serin ve nemli hava (18-27°C)',
        'Enfekteli bitki kalıntıları',
      ],
      treatments: [
        'Fungisit (strobilurin + triazol kombinasyonu)',
        'Hastalık ilk görüldüğünde ilaçlama',
        'Enfekteli kalıntıların temizlenmesi',
      ],
      preventions: [
        'Dayanıklı hibrit çeşit seçimi (Ht genleri)',
        'Münavebe uygulaması',
        'Anız işleme',
        'Dengeli gübreleme ve sulama',
      ],
    ),
  };

  // ─── İklim bazlı sulama önerileri ───
  static Map<String, String> getWateringRecommendation({
    required String plantName,
    required double avgTemp,
    required double avgRainfall,
    required double avgHumidity,
    required String climateZone,
  }) {
    final plant = plantCareMap[plantName.toLowerCase()];
    if (plant == null) return {};

    String frequency;
    String amount;
    String method;
    String seasonalNote;

    // Sıcaklığa göre sulama sıklığı ayarlama
    if (avgTemp > 25) {
      frequency = 'Sıcak iklim nedeniyle günde 1-2 kez sulama önerilir';
      amount = 'Her sulamada bol miktarda, derin sulama yapılmalı';
    } else if (avgTemp > 18) {
      frequency = 'Ilıman iklim; haftada 3-4 kez sulama yeterli';
      amount = 'Orta miktarda, toprak nemini koruyacak kadar';
    } else if (avgTemp > 10) {
      frequency = 'Serin iklim; haftada 1-2 kez sulama yeterli';
      amount = 'Az miktarda, toprağın aşırı ıslak olmamasına dikkat edin';
    } else {
      frequency = 'Soğuk iklim; toprak kuruduğunda sulama yapın';
      amount = 'Minimum sulama, dondan kaçının';
    }

    // Yağış miktarına göre ek not
    if (avgRainfall > 800) {
      seasonalNote = 'Bölgenizde yağış yüksek. Doğal yağışla desteklendiği için sulama ihtiyacı azalır. Drenaja dikkat edin.';
    } else if (avgRainfall > 500) {
      seasonalNote = 'Bölgenizde orta düzeyde yağış var. Yaz aylarında ek sulama gerekebilir.';
    } else if (avgRainfall > 300) {
      seasonalNote = 'Bölgenizde yağış düşük. Düzenli sulama programı uygulanmalı.';
    } else {
      seasonalNote = 'Bölgeniz kurak. Damla sulama sistemi şiddetle önerilir. Su tasarrufuna dikkat edin.';
    }

    // Nem oranına göre yöntem
    if (avgHumidity > 70) {
      method = 'Yüksek nem nedeniyle sabah erken saatte sulama yapın. Yaprak ıslatmaktan kaçının, damla sulama tercih edin.';
    } else if (avgHumidity > 50) {
      method = 'Damla sulama veya karık sulama uygulanabilir. Sabah veya akşam sulama idealdir.';
    } else {
      method = 'Düşük nem nedeniyle malçlama ile toprak nemini koruyun. Damla sulama ile buharlaşmayı azaltın.';
    }

    return {
      'frequency': frequency,
      'amount': amount,
      'method': method,
      'seasonalNote': seasonalNote,
      'baseInfo': plant.wateringNeeds,
      'baseFrequency': plant.wateringFrequency,
    };
  }

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      _interpreter = await Interpreter.fromAsset(modelPath);
      final labelData = await rootBundle.loadString(labelsPath);
      _labels = labelData.split('\n').where((s) => s.trim().isNotEmpty).toList();
      _isInitialized = true;
      print("Plant model loaded successfully.");
    } catch (e) {
      print("Failed to load plant model: $e");
    }
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }

  Future<PlantClassificationResult?> classifyFromFile(File imageFile) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (_interpreter == null) {
      throw Exception('Interpreter is not initialized');
    }

    final bytes = await imageFile.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception('Failed to decode image');
    }

    // Determine expected input size from interpreter
    final inputShape = _interpreter!.getInputTensor(0).shape;
    final int inputSize = inputShape[1]; // Usually width == height (e.g., 224 or 256)

    final resized = img.copyResize(image, width: inputSize, height: inputSize);

    // Provide input output tensors
    // Model expects Float32: [1, inputSize, inputSize, 3]
    var input = List.generate(
      1,
      (i) => List.generate(
        inputSize,
        (y) => List.generate(
          inputSize,
          (x) {
            final pixel = resized.getPixel(x, y);
            return [
              // Normalize if required by your model. Assuming 0-1 range.
              pixel.r.toDouble() / 255.0,
              pixel.g.toDouble() / 255.0,
              pixel.b.toDouble() / 255.0,
            ];
          },
        ),
      ),
    );

    var output = List.filled(1 * _labels.length, 0.0).reshape([1, _labels.length]);

    _interpreter!.run(input, output);

    final List<double> probabilities = (output[0] as List).cast<double>();

    // Tüm olasılıkları map'e kaydet
    final allProbs = <String, double>{};
    double maxProb = -1.0;
    int maxIndex = -1;

    for (int i = 0; i < probabilities.length; i++) {
      if (i < _labels.length) {
        allProbs[_labels[i]] = probabilities[i];
      }
      if (probabilities[i] > maxProb) {
        maxProb = probabilities[i];
        maxIndex = i;
      }
    }

    if (maxIndex != -1 && maxIndex < _labels.length) {
      return PlantClassificationResult(
        label: _labels[maxIndex],
        confidence: maxProb,
        allProbabilities: allProbs,
      );
    }

    return null;
  }
}
