import 'package:flutter/material.dart';

/// Premium dinamik arka plan - Login ekranı için
/// Saate göre otomatik değişen fotoğraf + doğal rüzgar esintisi
/// 
/// Sabah/Öğlen (06:00-18:00): Güneşli tarla
/// Akşam/Gece (18:00-06:00): Lavanta tarlası
class FlowerFieldBackground extends StatefulWidget {
  final Widget child;
  
  const FlowerFieldBackground({
    super.key, 
    required this.child,
  });

  @override
  State<FlowerFieldBackground> createState() => _FlowerFieldBackgroundState();
}

class _FlowerFieldBackgroundState extends State<FlowerFieldBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _windController;
  
  @override
  void initState() {
    super.initState();
    
    // Doğal rüzgar esintisi - yavaş ve organik
    _windController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _windController.dispose();
    super.dispose();
  }

  /// Saate göre gündüz mü gece mi kontrol et
  bool get _isDaytime {
    final hour = DateTime.now().hour;
    // 06:00 - 17:59 arası gündüz (sabah/öğlen)
    return hour >= 6 && hour < 18;
  }

  /// Saate göre uygun fotoğrafı seç
  String get _backgroundImage {
    if (_isDaytime) {
      return 'assets/images/morning_field.jpg'; // Güneşli tarla
    } else {
      return 'assets/images/lavender_field.jpg'; // Lavanta (akşam/gece)
    }
  }

  /// Saate göre overlay renkleri
  List<Color> get _overlayColors {
    if (_isDaytime) {
      // Sabah/Öğlen - sıcak, aydınlık tonlar
      return [
        Colors.black.withOpacity(0.1),
        Colors.transparent,
        Colors.black.withOpacity(0.2),
      ];
    } else {
      // Akşam/Gece - daha koyu, mor tonlar
      return [
        Colors.black.withOpacity(0.2),
        Colors.transparent,
        const Color(0xFF1a1a2e).withOpacity(0.35),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Arka plan fotoğrafı + doğal rüzgar animasyonu
        AnimatedBuilder(
          animation: _windController,
          builder: (context, child) {
            final t = _windController.value;
            final eased = Curves.easeInOutSine.transform(t);
            
            // Çok hafif yatay kayma
            final offsetX = (eased - 0.5) * 4;
            // Minimal scale değişimi
            final scale = 1.01 + (eased * 0.008);
            
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..scale(scale)
                ..translate(offsetX, 0.0),
              child: child,
            );
          },
          child: Image.asset(
            _backgroundImage,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _isDaytime
                        ? [
                            const Color(0xFF87CEEB), // Açık mavi
                            const Color(0xFF98D8AA), // Açık yeşil
                            const Color(0xFF4CAF50), // Yeşil
                          ]
                        : [
                            const Color(0xFF9B59B6), // Mor
                            const Color(0xFF8E44AD),
                            const Color(0xFF4A235A),
                          ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              );
            },
          ),
        ),
        
        // Saate göre dinamik gradient overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: _overlayColors,
              stops: const [0.0, 0.45, 1.0],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        
        // Soft vignette
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(_isDaytime ? 0.15 : 0.2),
              ],
              stops: const [0.6, 1.0],
              center: Alignment.center,
              radius: 1.0,
            ),
          ),
        ),
        
        // Ana içerik
        widget.child,
      ],
    );
  }
}
