import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

/// Toprak türleri
enum SoilType {
  kumlu,      // Sandy - Açık kahverengi/bej
  killi,      // Clay - Koyu kırmızımsı kahve
  tinli,      // Loamy - Koyu kahve
  humuslu,    // Humus-rich - Çok koyu/siyahımsı
  calcareous, // Kireçli - Açık gri/beyazımsı
}

/// Toprak analiz sonucu
class SoilAnalysisResult {
  final SoilType soilType;
  final String soilTypeName;
  final double confidence;
  final double estimatedPH;
  final double estimatedNitrogen;   // kg/ha
  final double estimatedPhosphorus; // kg/ha
  final double estimatedPotassium;  // kg/ha
  final String description;
  final List<String> characteristics;

  SoilAnalysisResult({
    required this.soilType,
    required this.soilTypeName,
    required this.confidence,
    required this.estimatedPH,
    required this.estimatedNitrogen,
    required this.estimatedPhosphorus,
    required this.estimatedPotassium,
    required this.description,
    required this.characteristics,
  });
}

/// Toprak analiz servisi - Renk analizi ile toprak türü tahmini
class SoilAnalysisService {
  
  /// Toprak türü için ortalama değerler tablosu
  static final Map<SoilType, Map<String, dynamic>> soilProperties = {
    SoilType.kumlu: {
      'name': 'Kumlu Toprak',
      'ph_min': 5.5, 'ph_max': 7.0, 'ph_avg': 6.2,
      'n_min': 20, 'n_max': 60, 'n_avg': 40,
      'p_min': 10, 'p_max': 40, 'p_avg': 25,
      'k_min': 50, 'k_max': 150, 'k_avg': 100,
      'description': 'Kumlu topraklar iyi drene olur ancak besin tutma kapasitesi düşüktür. Sık sulama gerektirir.',
      'characteristics': ['Hızlı drenaj', 'Düşük besin tutma', 'Kolay işlenebilir', 'Çabuk ısınır'],
      // Renk: Açık kahve/bej tonu - RGB yaklaşık (180-210, 150-180, 120-150)
      'color_h_min': 25, 'color_h_max': 45,
      'color_s_min': 0.15, 'color_s_max': 0.40,
      'color_l_min': 0.55, 'color_l_max': 0.80,
    },
    SoilType.killi: {
      'name': 'Killi Toprak',
      'ph_min': 6.0, 'ph_max': 8.0, 'ph_avg': 7.0,
      'n_min': 40, 'n_max': 100, 'n_avg': 70,
      'p_min': 20, 'p_max': 60, 'p_avg': 40,
      'k_min': 100, 'k_max': 250, 'k_avg': 175,
      'description': 'Killi topraklar besin açısından zengindir ancak drenajı zayıftır. Ağır ve işlenmesi zordur.',
      'characteristics': ['Yüksek besin tutma', 'Zayıf drenaj', 'Ağır yapı', 'Yavaş ısınır'],
      // Renk: Kırmızımsı kahve - RGB yaklaşık (140-170, 80-120, 60-100)
      'color_h_min': 10, 'color_h_max': 30,
      'color_s_min': 0.35, 'color_s_max': 0.60,
      'color_l_min': 0.30, 'color_l_max': 0.50,
    },
    SoilType.tinli: {
      'name': 'Tınlı Toprak',
      'ph_min': 6.0, 'ph_max': 7.5, 'ph_avg': 6.8,
      'n_min': 50, 'n_max': 120, 'n_avg': 85,
      'p_min': 25, 'p_max': 70, 'p_avg': 47,
      'k_min': 120, 'k_max': 280, 'k_avg': 200,
      'description': 'Tınlı topraklar tarım için ideal kabul edilir. Dengeli drenaj ve besin tutma kapasitesine sahiptir.',
      'characteristics': ['Dengeli drenaj', 'İyi besin tutma', 'Kolay işlenebilir', 'Çoğu bitki için uygun'],
      // Renk: Koyu kahve - RGB yaklaşık (100-140, 70-100, 50-80)
      'color_h_min': 20, 'color_h_max': 40,
      'color_s_min': 0.30, 'color_s_max': 0.55,
      'color_l_min': 0.25, 'color_l_max': 0.45,
    },
    SoilType.humuslu: {
      'name': 'Humuslu Toprak',
      'ph_min': 5.5, 'ph_max': 7.0, 'ph_avg': 6.3,
      'n_min': 80, 'n_max': 200, 'n_avg': 140,
      'p_min': 40, 'p_max': 100, 'p_avg': 70,
      'k_min': 150, 'k_max': 350, 'k_avg': 250,
      'description': 'Humuslu topraklar organik madde açısından çok zengindir. Sebze yetiştiriciliği için idealdir.',
      'characteristics': ['Çok zengin besin', 'İyi su tutma', 'Yüksek organik madde', 'Koyu renk'],
      // Renk: Çok koyu kahve/siyahımsı - RGB yaklaşık (50-90, 40-70, 30-60)
      'color_h_min': 15, 'color_h_max': 35,
      'color_s_min': 0.20, 'color_s_max': 0.50,
      'color_l_min': 0.10, 'color_l_max': 0.30,
    },
    SoilType.calcareous: {
      'name': 'Kireçli Toprak',
      'ph_min': 7.5, 'ph_max': 8.5, 'ph_avg': 8.0,
      'n_min': 30, 'n_max': 80, 'n_avg': 55,
      'p_min': 15, 'p_max': 50, 'p_avg': 32,
      'k_min': 80, 'k_max': 200, 'k_avg': 140,
      'description': 'Kireçli topraklar alkali yapıdadır. Bazı bitkiler için demir eksikliğine neden olabilir.',
      'characteristics': ['Yüksek pH', 'Kalsiyum zengini', 'Açık renkli', 'Bazı besin eksiklikleri'],
      // Renk: Açık gri/beyazımsı kahve - RGB yaklaşık (190-220, 180-210, 160-190)
      'color_h_min': 30, 'color_h_max': 50,
      'color_s_min': 0.05, 'color_s_max': 0.25,
      'color_l_min': 0.65, 'color_l_max': 0.85,
    },
  };

  /// Görüntüden toprak analizi yap
  static Future<SoilAnalysisResult> analyzeFromImage(File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        throw Exception('Görüntü okunamadı');
      }

      // Görüntünün merkez bölgesinden renk örneği al
      final avgColor = _getAverageColor(image);
      
      // HSL değerlerini hesapla
      final hsl = _rgbToHsl(avgColor.red, avgColor.green, avgColor.blue);
      
      // Toprak türünü belirle
      final result = _classifySoil(hsl['h']!, hsl['s']!, hsl['l']!);
      
      return result;
    } catch (e) {
      // Hata durumunda varsayılan olarak tınlı toprak döndür
      return _createResult(SoilType.tinli, 0.5);
    }
  }

  /// Görüntünün merkez bölgesinden ortalama renk al
  static Color _getAverageColor(img.Image image) {
    int totalR = 0, totalG = 0, totalB = 0;
    int count = 0;
    
    // Merkez bölgeyi al (görüntünün %40'ı)
    final centerX = image.width ~/ 2;
    final centerY = image.height ~/ 2;
    final sampleSize = (image.width * 0.2).toInt();
    
    for (int y = centerY - sampleSize; y < centerY + sampleSize; y++) {
      for (int x = centerX - sampleSize; x < centerX + sampleSize; x++) {
        if (x >= 0 && x < image.width && y >= 0 && y < image.height) {
          final pixel = image.getPixel(x, y);
          totalR += pixel.r.toInt();
          totalG += pixel.g.toInt();
          totalB += pixel.b.toInt();
          count++;
        }
      }
    }
    
    if (count == 0) count = 1;
    
    return Color.fromRGBO(
      totalR ~/ count,
      totalG ~/ count,
      totalB ~/ count,
      1.0,
    );
  }

  /// RGB'yi HSL'ye çevir
  static Map<String, double> _rgbToHsl(int r, int g, int b) {
    double rd = r / 255.0;
    double gd = g / 255.0;
    double bd = b / 255.0;
    
    double max = [rd, gd, bd].reduce((a, b) => a > b ? a : b);
    double min = [rd, gd, bd].reduce((a, b) => a < b ? a : b);
    double l = (max + min) / 2;
    double h = 0, s = 0;
    
    if (max != min) {
      double d = max - min;
      s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
      
      if (max == rd) {
        h = (gd - bd) / d + (gd < bd ? 6 : 0);
      } else if (max == gd) {
        h = (bd - rd) / d + 2;
      } else {
        h = (rd - gd) / d + 4;
      }
      h *= 60;
    }
    
    return {'h': h, 's': s, 'l': l};
  }

  /// HSL değerlerine göre toprak türü sınıflandır
  static SoilAnalysisResult _classifySoil(double h, double s, double l) {
    double bestScore = 0;
    SoilType bestType = SoilType.tinli;
    
    for (var entry in soilProperties.entries) {
      final props = entry.value;
      double score = 0;
      
      // Hue skoru
      double hMin = (props['color_h_min'] as int).toDouble();
      double hMax = (props['color_h_max'] as int).toDouble();
      if (h >= hMin && h <= hMax) {
        score += 0.4;
      } else {
        double hDist = [
          (h - hMin).abs(),
          (h - hMax).abs(),
        ].reduce((a, b) => a < b ? a : b);
        score += 0.4 * (1 - (hDist / 180).clamp(0, 1));
      }
      
      // Saturation skoru
      double sMin = props['color_s_min'] as double;
      double sMax = props['color_s_max'] as double;
      if (s >= sMin && s <= sMax) {
        score += 0.3;
      } else {
        double sDist = [
          (s - sMin).abs(),
          (s - sMax).abs(),
        ].reduce((a, b) => a < b ? a : b);
        score += 0.3 * (1 - sDist);
      }
      
      // Lightness skoru
      double lMin = props['color_l_min'] as double;
      double lMax = props['color_l_max'] as double;
      if (l >= lMin && l <= lMax) {
        score += 0.3;
      } else {
        double lDist = [
          (l - lMin).abs(),
          (l - lMax).abs(),
        ].reduce((a, b) => a < b ? a : b);
        score += 0.3 * (1 - lDist);
      }
      
      if (score > bestScore) {
        bestScore = score;
        bestType = entry.key;
      }
    }
    
    return _createResult(bestType, bestScore.clamp(0.5, 0.95));
  }

  /// Sonuç oluştur
  static SoilAnalysisResult _createResult(SoilType type, double confidence) {
    final props = soilProperties[type]!;
    
    return SoilAnalysisResult(
      soilType: type,
      soilTypeName: props['name'] as String,
      confidence: confidence,
      estimatedPH: props['ph_avg'] as double,
      estimatedNitrogen: (props['n_avg'] as int).toDouble(),
      estimatedPhosphorus: (props['p_avg'] as int).toDouble(),
      estimatedPotassium: (props['k_avg'] as int).toDouble(),
      description: props['description'] as String,
      characteristics: List<String>.from(props['characteristics'] as List),
    );
  }
}
