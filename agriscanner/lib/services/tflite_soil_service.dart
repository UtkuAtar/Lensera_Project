import 'dart:io';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

enum SoilType {
  alluvialSoil,
  blackSoil,
  lateriteSoil,
  redSoil,
  yellowSoil,
  aridSoil,
  mountainSoil,
  notSoil,
}

class SoilClassificationResult {
  final SoilType soilType;
  final double confidence;
  final Map<SoilType, double> allProbabilities;
  final SoilProperties properties;

  SoilClassificationResult({
    required this.soilType,
    required this.confidence,
    required this.allProbabilities,
    required this.properties,
  });
}

class SoilProperties {
  final double ph;
  final double nitrogen;
  final double phosphorus;
  final double potassium;
  final double moisture;
  final double drainage;
  final String description;
  final String turkishName;
  final List<String> characteristics;
  final List<String> suitableCrops;

  SoilProperties({
    required this.ph,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.moisture,
    required this.drainage,
    required this.description,
    required this.turkishName,
    required this.characteristics,
    required this.suitableCrops,
  });
}

class TFLiteSoilService {
  static const String modelPath = 'assets/models/soil_model.tflite';
  static const int inputSize = 224;
  static const int numClasses = 8;
  static const double confidenceThreshold = 0.35; // 8 sınıf için ideal denge noktası

  Interpreter? _interpreter;
  bool _isInitialized = false;
  bool _modelExists = false;

  // Eğitimdeki sınıf sırası ile birebir aynı olmalı (labels.txt)
  static const List<String> classNames = [
    'Alluvial Soil',
    'Black Soil',
    'Laterite Soil',
    'Red Soil',
    'Yellow Soil',
    'Arid Soil',
    'Mountain Soil',
    'Not Soil',
  ];

  static final Map<SoilType, SoilProperties> soilPropertiesMap = {
    SoilType.alluvialSoil: SoilProperties(
      ph: 6.7,
      nitrogen: 90,
      phosphorus: 45,
      potassium: 120,
      moisture: 0.55,
      drainage: 0.65,
      turkishName: 'Alüvyal Toprak',
      description: 'Nehir yataklarında biriken verimli toprak. Tarım için idealdir.',
      characteristics: [
        'Yüksek verimlilik',
        'İyi su tutma kapasitesi',
        'Zengin mineral içeriği',
        'Kolay işlenebilir',
      ],
      suitableCrops: ['Buğday', 'Pirinç', 'Mısır', 'Sebzeler', 'Meyve ağaçları'],
    ),
    SoilType.blackSoil: SoilProperties(
      ph: 7.3,
      nitrogen: 110,
      phosphorus: 55,
      potassium: 200,
      moisture: 0.70,
      drainage: 0.45,
      turkishName: 'Siyah Toprak (Çernozyom)',
      description: 'Organik maddece zengin, koyu renkli toprak. Çok verimlidir.',
      characteristics: [
        'Yüksek organik madde',
        'Mükemmel su tutma',
        'Yoğun besin içeriği',
        'Ağır yapılı',
      ],
      suitableCrops: ['Pamuk', 'Ayçiçeği', 'Buğday', 'Soya', 'Şeker pancarı'],
    ),
    SoilType.lateriteSoil: SoilProperties(
      ph: 5.5,
      nitrogen: 50,
      phosphorus: 25,
      potassium: 80,
      moisture: 0.40,
      drainage: 0.75,
      turkishName: 'Laterit Toprak',
      description: 'Tropikal bölgelerde oluşan, demir ve alüminyum oksit bakımından zengin toprak.',
      characteristics: [
        'Demir ve alüminyum oksit bakımından zengin',
        'Kırmızımsı-kahverengi renk',
        'Düşük verimlilik',
        'İyi drenaj',
      ],
      suitableCrops: ['Çay', 'Kahve', 'Kauçuk', 'Hindistan cevizi', 'Kaju'],
    ),
    SoilType.redSoil: SoilProperties(
      ph: 5.8,
      nitrogen: 60,
      phosphorus: 35,
      potassium: 90,
      moisture: 0.45,
      drainage: 0.70,
      turkishName: 'Kırmızı Toprak',
      description: 'Demir oksit içeren asidik toprak. İyi drenaja sahiptir.',
      characteristics: [
        'Asidik yapı',
        'İyi drenaj',
        'Düşük besin içeriği',
        'Hafif yapılı',
      ],
      suitableCrops: ['Yer fıstığı', 'Patates', 'Domates', 'Tütün', 'Narenciye'],
    ),
    SoilType.yellowSoil: SoilProperties(
      ph: 5.5,
      nitrogen: 55,
      phosphorus: 30,
      potassium: 85,
      moisture: 0.50,
      drainage: 0.60,
      turkishName: 'Sarı Toprak',
      description: 'Nemli iklim koşullarında oluşan, hidrate demir oksit içeren toprak.',
      characteristics: [
        'Hidrate demir oksit bakımından zengin',
        'Orta düzey verimlilik',
        'Nemli iklim koşullarına uygun',
        'Asidik yapı',
      ],
      suitableCrops: ['Pirinç', 'Buğday', 'Patates', 'Portakal', 'Çay'],
    ),
    SoilType.aridSoil: SoilProperties(
      ph: 7.8,
      nitrogen: 30,
      phosphorus: 20,
      potassium: 150,
      moisture: 0.20,
      drainage: 0.80,
      turkishName: 'Kurak Toprak (Çöl Toprağı)',
      description: 'Kurak ve yarı kurak bölgelerde bulunan, düşük organik maddeli toprak.',
      characteristics: [
        'Düşük organik madde',
        'Yüksek mineral içeriği',
        'Çok düşük nem',
        'Alkalin yapı',
      ],
      suitableCrops: ['Hurma', 'Arpa', 'Darı', 'Kaktüs', 'Aloe vera'],
    ),
    SoilType.mountainSoil: SoilProperties(
      ph: 6.0,
      nitrogen: 70,
      phosphorus: 40,
      potassium: 100,
      moisture: 0.55,
      drainage: 0.70,
      turkishName: 'Dağ Toprağı',
      description: 'Yüksek rakımlı bölgelerde oluşan, humus bakımından zengin toprak.',
      characteristics: [
        'Humus bakımından zengin',
        'İnce toprak tabakası',
        'İyi drenaj',
        'Düşük sıcaklık toleransı',
      ],
      suitableCrops: ['Çay', 'Kahve', 'Baharat', 'Meyve ağaçları', 'Orman ürünleri'],
    ),
    SoilType.notSoil: SoilProperties(
      ph: 0,
      nitrogen: 0,
      phosphorus: 0,
      potassium: 0,
      moisture: 0,
      drainage: 0,
      turkishName: 'Toprak Değil',
      description: 'Bu görüntü toprak olarak tanımlanamadı.',
      characteristics: [
        'Toprak sınıfına ait değil',
      ],
      suitableCrops: [],
    ),
  };

  Future<void> initialize() async {
    if (_isInitialized) return;
    try {
      _interpreter = await Interpreter.fromAsset(modelPath);
      _modelExists = true;
      _isInitialized = true;
    } catch (e) {
      _modelExists = false;
      _isInitialized = true;
    }
  }

  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
  }

  Future<SoilClassificationResult?> classifyFromFile(File imageFile) async {
    if (!_isInitialized) {
      await initialize();
    }
    final bytes = await imageFile.readAsBytes();

    if (_modelExists && _interpreter != null) {
      return _classifyWithTFLite(bytes);
    } else {
      return _classifyWithColorAnalysis(bytes);
    }
  }

  Future<SoilClassificationResult?> _classifyWithTFLite(Uint8List bytes) async {
    final input = _preprocessImage(bytes);
    final output = List.filled(numClasses, 0.0).reshape([1, numClasses]);
    _interpreter!.run(input, output);

    final probabilities = List<double>.from(output[0] as List);

    print("===== MODEL TAHMİNLERİ =====");
    for (int i = 0; i < probabilities.length; i++) {
      print("${classNames[i]}: ${probabilities[i].toStringAsFixed(4)}");
    }
    print("============================");

    // Model zaten softmax çıktısı veriyor, tekrar softmax uygulamaya gerek yok
    // Ancak "Not Soil" sınıfı en yüksekse null döndür
    int maxIndex = 0;
    double maxProb = probabilities[0];
    for (int i = 1; i < probabilities.length; i++) {
      if (probabilities[i] > maxProb) {
        maxProb = probabilities[i];
        maxIndex = i;
      }
    }

    // Not Soil sınıfı (index 7)
    if (maxIndex == 7) {
      print("-> NOT SOIL tespit edildi, reddediliyor!");
      return null;
    }

    final finalConfidence = _calculateConfidence(probabilities);
    if (finalConfidence < confidenceThreshold) {
      return null;
    }

    return _processResults(probabilities, finalConfidence);
  }

  Future<SoilClassificationResult?> _classifyWithColorAnalysis(Uint8List bytes) async {
    final image = img.decodeImage(bytes);
    if (image == null) return null;

    final resized = img.copyResize(image, width: 100, height: 100);
    double totalR = 0, totalG = 0, totalB = 0;
    int pixelCount = 0;

    for (int y = 0; y < resized.height; y++) {
      for (int x = 0; x < resized.width; x++) {
        final pixel = resized.getPixel(x, y);
        totalR += pixel.r;
        totalG += pixel.g;
        totalB += pixel.b;
        pixelCount++;
      }
    }

    final avgR = totalR / pixelCount;
    final avgG = totalG / pixelCount;
    final avgB = totalB / pixelCount;
    final hsl = _rgbToHsl(avgR, avgG, avgB);
    final probabilities = _calculateColorProbabilities(hsl[0], hsl[1], hsl[2]);

    final finalConfidence = _calculateConfidence(probabilities);
    if (finalConfidence < confidenceThreshold) return null;
    return _processResults(probabilities, finalConfidence);
  }

  List<double> _rgbToHsl(double r, double g, double b) {
    r /= 255;
    g /= 255;
    b /= 255;
    final max = [r, g, b].reduce(math.max);
    final min = [r, g, b].reduce(math.min);
    double h = 0, s = 0;
    final l = (max + min) / 2;

    if (max != min) {
      final d = max - min;
      s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
      if (max == r) {
        h = (g - b) / d + (g < b ? 6 : 0);
      } else if (max == g) {
        h = (b - r) / d + 2;
      } else {
        h = (r - g) / d + 4;
      }
      h /= 6;
    }
    return [h * 360, s, l];
  }

  List<double> _calculateColorProbabilities(double hue, double saturation, double lightness) {
    // Fallback renk analizi - 8 sınıf için
    final probs = <double>[0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1, 0.1];

    if (lightness < 0.25) {
      probs[1] = 0.6 + (0.25 - lightness) * 1.2; // Black Soil
    }
    if ((hue >= 0 && hue <= 25) || (hue >= 340 && hue <= 360)) {
      probs[3] = 0.4 + saturation * 0.4; // Red Soil
      probs[2] = 0.3 + saturation * 0.3; // Laterite Soil
    }
    if (hue >= 30 && hue <= 55) {
      probs[4] = 0.4 + saturation * 0.3; // Yellow Soil
      probs[0] = 0.3 + lightness * 0.3; // Alluvial Soil
    }
    if (saturation < 0.15 && lightness > 0.5) {
      probs[5] = 0.5; // Arid Soil
    }
    if (lightness > 0.3 && lightness < 0.5 && saturation < 0.3) {
      probs[6] = 0.4; // Mountain Soil
    }

    final total = probs.reduce((a, b) => a + b);
    for (int i = 0; i < probs.length; i++) {
      probs[i] /= total;
    }
    return probs;
  }

  SoilClassificationResult _processResults(List<double> probabilities, double finalConfidence) {
    int maxIndex = 0;
    double maxProb = probabilities[0];
    for (int i = 1; i < probabilities.length; i++) {
      if (probabilities[i] > maxProb) {
        maxProb = probabilities[i];
        maxIndex = i;
      }
    }

    // Not Soil ise null döndürmeyiz, processResults'a gelmeden önce kontrol edildi
    final soilType = SoilType.values[maxIndex];
    final allProbs = <SoilType, double>{};
    for (int i = 0; i < probabilities.length; i++) {
      allProbs[SoilType.values[i]] = probabilities[i];
    }

    return SoilClassificationResult(
      soilType: soilType,
      confidence: finalConfidence,
      allProbabilities: allProbs,
      properties: soilPropertiesMap[soilType]!,
    );
  }

  /// MobileNetV2 ön işleme: 224x224, normalize /127.5 - 1
  List<List<List<List<double>>>> _preprocessImage(Uint8List bytes) {
    final image = img.decodeImage(bytes);
    if (image == null) throw Exception('Görüntü decode edilemedi');

    final resized = img.copyResize(image, width: inputSize, height: inputSize);
    return List.generate(
      1,
      (_) => List.generate(
        inputSize,
        (y) => List.generate(
          inputSize,
          (x) {
            final pixel = resized.getPixel(x, y);
            // Model (MobileNetV2 preprocess_input) bunu kendi içinde yapıyor
            // Bu yüzden buraya 0-255 arası ham değerleri göndermeliyiz.
            return [
              pixel.r.toDouble(),
              pixel.g.toDouble(),
              pixel.b.toDouble(),
            ];
          },
        ),
      ),
    );
  }

  double _calculateConfidence(List<double> probs) {
    final maxProb = probs.reduce((a, b) => a > b ? a : b);
    // Entropy cezasını tamamen kaldırdık. Direkt modelin verdiği en yüksek olasılığı kullanıyoruz.
    return maxProb.clamp(0.05, 0.95);
  }

  SoilProperties getWeightedProperties(Map<SoilType, double> probabilities) {
    double ph = 0, n = 0, p = 0, k = 0, moist = 0, drain = 0;
    probabilities.forEach((type, prob) {
      if (type == SoilType.notSoil) return; // Not Soil'u hesaplamaya dahil etme
      final props = soilPropertiesMap[type]!;
      ph += props.ph * prob;
      n += props.nitrogen * prob;
      p += props.phosphorus * prob;
      k += props.potassium * prob;
      moist += props.moisture * prob;
      drain += props.drainage * prob;
    });

    final dominantType = probabilities.entries
        .where((e) => e.key != SoilType.notSoil)
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
    final dominantProps = soilPropertiesMap[dominantType]!;

    return SoilProperties(
      ph: ph,
      nitrogen: n,
      phosphorus: p,
      potassium: k,
      moisture: moist,
      drainage: drain,
      turkishName: dominantProps.turkishName,
      description: dominantProps.description,
      characteristics: dominantProps.characteristics,
      suitableCrops: dominantProps.suitableCrops,
    );
  }
}
