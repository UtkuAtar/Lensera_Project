import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/tflite_soil_service.dart';
import '../services/tflite_plant_service.dart';
import '../services/crop_recommendation_service.dart';
import '../services/climate_service.dart';
import '../services/location_service.dart';
import '../services/history_service.dart';
import 'city_selection_page.dart';
import 'analysis_result_page.dart';

enum ScanMode { plant, soil, qr }

class ScanPage extends StatefulWidget {
  final ScanMode mode;

  const ScanPage({super.key, required this.mode});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  CameraController? _cameraController;
  MobileScannerController? _qrController;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  bool _isLoading = true;
  String? _errorMessage;
  String? _scannedQRCode;

  final TFLiteSoilService _soilService = TFLiteSoilService();
  final TFLitePlantService _plantService = TFLitePlantService();

  bool _isAnalyzing = false;

  String? _selectedCity;

  String get _title {
    switch (widget.mode) {
      case ScanMode.plant:
        return 'Bitki Tara';
      case ScanMode.soil:
        return 'Toprak Tara';
      case ScanMode.qr:
        return 'QR Kod Tara';
    }
  }

  String get _description {
    switch (widget.mode) {
      case ScanMode.plant:
        return 'Bitki yaprağına, gövdesine veya bitkinin genel görüntüsüne kamerayı yaklaştırın.';
      case ScanMode.soil:
        return 'Toprak yüzeyini net görecek şekilde kamerayı konumlandırın.';
      case ScanMode.qr:
        return 'QR kodu kamera görüş alanına getirin. Otomatik olarak taranacaktır.';
    }
  }

  @override
  void initState() {
    super.initState();
    _initializePage();
  }

  Future<void> _initializePage() async {
    try {
      if (widget.mode == ScanMode.plant) {
        await _plantService.initialize();
      }
      await _initializeCamera();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = widget.mode == ScanMode.plant
            ? 'Bitki modeli yüklenemedi: $e'
            : 'Başlatma hatası: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _initializeCamera() async {
    try {
      if (widget.mode == ScanMode.qr) {
        _qrController = MobileScannerController(
          detectionSpeed: DetectionSpeed.normal,
          facing: CameraFacing.back,
        );
        setState(() {
          _isInitialized = true;
          _isLoading = false;
        });
      } else {
        _cameras = await availableCameras();
        if (_cameras == null || _cameras!.isEmpty) {
          setState(() {
            _errorMessage = 'Kamera bulunamadı';
            _isLoading = false;
          });
          return;
        }

        _cameraController = CameraController(
          _cameras!.first,
          ResolutionPreset.high,
          enableAudio: false,
        );

        await _cameraController!.initialize();

        if (mounted) {
          setState(() {
            _isInitialized = true;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Kamera başlatılamadı: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _takePicture() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return;
    }

    try {
      final XFile image = await _cameraController!.takePicture();
      setState(() {
        // _capturedImage removed
      });

      if (mounted) {
        _showCapturedImageDialog(image);
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Fotoğraf çekilemedi: $e')));
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 90,
      );
      if (image != null && mounted) {
        _showCapturedImageDialog(image);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Galeri açılamadı: $e')),
        );
      }
    }
  }

  void _showCapturedImageDialog(XFile image) {
    // Hem toprak hem bitki modu için şehir seçimi gerekli
    if ((widget.mode == ScanMode.soil || widget.mode == ScanMode.plant) && _selectedCity == null) {
      _selectCityFirst(image);
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(
          widget.mode == ScanMode.plant
              ? "Bitki Görüntüsü"
              : (widget.mode == ScanMode.soil ? "Toprak Görüntüsü" : "Görüntü"),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(image.path),
                height: 200,
                width: 250,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),
            if (_selectedCity != null) ...[
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_on, color: Colors.green[600], size: 18),
                    const SizedBox(width: 4),
                    Text(
                      _selectedCity!,
                      style: TextStyle(
                        color: Colors.green[800],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Text(
              widget.mode == ScanMode.soil
                  ? 'Görüntü yakalandı. Toprak analizi başlatılsın mı?'
                  : widget.mode == ScanMode.plant
                      ? 'Görüntü yakalandı. Bitki analizi başlatılsın mı?'
                      : 'Görüntü başarıyla yakalandı! Analiz edilsin mi?',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                // _capturedImage removed
              });
            },
            child: const Text('Tekrar Çek'),
          ),
          if (widget.mode == ScanMode.soil || widget.mode == ScanMode.plant)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _selectCityFirst(image);
              },
              child: const Text('Şehir Değiştir'),
            ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              if (widget.mode == ScanMode.soil) {
                _analyzeSoilImage(image);
              } else if (widget.mode == ScanMode.plant) {
                _analyzePlantImage(image);
              } else {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Geçersiz mod')));
              }
            },
            child: const Text('Analiz Et'),
          ),
        ],
      ),
    );
  }

  void _selectCityFirst(XFile image) {
    _showLoadingDialog('Konumunuz bulunuyor...');

    LocationService()
        .getCurrentCity()
        .then((city) {
          Navigator.pop(context);

          if (city != null) {
            final climate = ClimateService.getCityClimate(city);
            if (climate != null) {
              setState(() {
                _selectedCity = city;
                // _selectedClimate removed
              });
              _showCapturedImageDialog(image);
              return;
            }
          }

          _showLocationDialog(image);
        })
        .catchError((_) {
          Navigator.pop(context);
          _showLocationDialog(image);
        });
  }

  void _showLocationDialog(XFile image) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Şehir Seçimi'),
        content: const Text(
          'Konum otomatik alınamadı. Lütfen şehrinizi seçin.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CitySelectionPage(
                    onCitySelected: (cityName, climate) {
                      setState(() {
                        _selectedCity = cityName;
                        // _selectedClimate removed
                      });
                      Navigator.pop(context);
                      _showCapturedImageDialog(image);
                    },
                  ),
                ),
              );
            },
            child: const Text('Şehir Seç'),
          ),
        ],
      ),
    );
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  Future<void> _analyzeSoilImage(XFile image) async {
    if (_selectedCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen önce bir şehir seçin')),
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text('Toprak analiz ediliyor...'),
            const SizedBox(height: 8),
            Text(
              'TFLite modeli çalıştırılıyor',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );

    try {
      final soilResult = await _soilService.classifyFromFile(File(image.path));
      if (mounted) Navigator.pop(context);

      if (soilResult == null) {
        if (mounted) _showNoSoilDetectedDialog();
        return;
      }

      final cropResult = CropRecommendationService.getRecommendations(
        cityName: _selectedCity!,
        soilType: soilResult.soilType,
        soilProperties: soilResult.properties,
      );

      await HistoryService.addRecord(
        HistoryRecord(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'Toprak Analizi - ${soilResult.properties.turkishName}',
          subtitle:
              '$_selectedCity - ${(soilResult.confidence * 100).toStringAsFixed(0)}% güven',
          type: 'soil',
          date: DateTime.now(),
          data: {
            'Toprak Türü': soilResult.properties.turkishName,
            'Güven': '%${(soilResult.confidence * 100).toStringAsFixed(0)}',
            'pH': soilResult.properties.ph.toStringAsFixed(1),
            'Şehir': _selectedCity,
            'Önerilen Ürün Sayısı': cropResult.recommendations.length,
          },
        ),
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AnalysisResultPage(
              soilResult: soilResult,
              cropResult: cropResult,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        _showAnalysisError(e.toString(), title: 'Toprak Analizi Hatası');
      }
    } finally {
      setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _analyzePlantImage(XFile image) async {
    if (_selectedCity == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen önce bir şehir seçin')),
      );
      return;
    }

    setState(() => _isAnalyzing = true);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            const Text('Bitki analiz ediliyor...'),
            const SizedBox(height: 8),
            Text(
              'TFLite modeli çalıştırılıyor',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );

    try {
      final file = File(image.path);
      final prediction = await _plantService.classifyFromFile(file);

      if (mounted) Navigator.pop(context);

      if (prediction == null) {
        if (mounted) _showNoPlantDetectedDialog();
        return;
      }

      // %60 güven eşiği kontrolü
      if (prediction.confidence < TFLitePlantService.confidenceThreshold) {
        if (mounted) _showLowConfidencePlantDialog(prediction);
        return;
      }

      // Geçmişe kaydet
      final climate = ClimateService.getCityClimate(_selectedCity!);
      final plantTr = prediction.careInfo?.turkishName ?? prediction.plantName;
      final diseaseTr = prediction.isHealthy 
          ? 'Sağlıklı' 
          : (prediction.diseaseInfo?.turkishName ?? prediction.diseaseName);

      await HistoryService.addRecord(
        HistoryRecord(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'Bitki Analizi - $plantTr',
          subtitle:
              '$_selectedCity - ${(prediction.confidence * 100).toStringAsFixed(0)}% güven',
          type: 'plant',
          date: DateTime.now(),
          data: {
            'Bitki': plantTr,
            'Durum': diseaseTr,
            'Güven': '%${(prediction.confidence * 100).toStringAsFixed(0)}',
            'Şehir': _selectedCity,
          },
        ),
      );

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => AnalysisResultPage(
              plantResult: prediction,
              cityName: _selectedCity!,
              climateData: climate,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      if (mounted) {
        _showAnalysisError(e.toString(), title: 'Bitki Analizi Hatası');
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  void _showNoPlantDetectedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange[700],
              size: 28,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Bitki Tanınamadı',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.eco_outlined,
                    color: Colors.orange[600],
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Görüntüde analiz edilebilir bitki bulunamadı.',
                      style: TextStyle(
                        color: Colors.orange[900],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Daha iyi sonuç için:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildTipRow(
              Icons.camera_alt,
              'Kamerayı bitki yaprağına yaklaştırın',
            ),
            _buildTipRow(
              Icons.wb_sunny,
              'Yeterli aydınlatma olduğundan emin olun',
            ),
            _buildTipRow(
              Icons.center_focus_strong,
              'Yaprak veya bitkiyi kadraj içinde tutun',
            ),
            _buildTipRow(Icons.blur_off, 'Bulanık olmayan net bir fotoğraf çekin'),
            _buildTipRow(
              Icons.nature,
              'Tek bir bitki yaprağına odaklanın',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Tekrar Dene'),
          ),
        ],
      ),
    );
  }

  void _showLowConfidencePlantDialog(PlantClassificationResult prediction) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange[700],
              size: 28,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Bitki Tanınamadı',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.eco_outlined,
                        color: Colors.orange[600],
                        size: 32,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Güven oranı çok düşük (%${(prediction.confidence * 100).toStringAsFixed(0)}). Bitki net olarak tanımlanamadı.',
                          style: TextStyle(
                            color: Colors.orange[900],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Güven çubuğu
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: prediction.confidence,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.orange[600]!),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Güven: %${(prediction.confidence * 100).toStringAsFixed(1)}',
                        style: TextStyle(fontSize: 11, color: Colors.orange[700]),
                      ),
                      Text(
                        'Eşik: %${(TFLitePlantService.confidenceThreshold * 100).toStringAsFixed(0)}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Daha iyi sonuç için:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildTipRow(
              Icons.camera_alt,
              'Yaprak veya bitkiyi daha yakından çekin',
            ),
            _buildTipRow(
              Icons.wb_sunny,
              'Doğal ışıkta fotoğraf çekin',
            ),
            _buildTipRow(
              Icons.center_focus_strong,
              'Tek bir yaprağa/bitkiye odaklanın',
            ),
            _buildTipRow(
              Icons.blur_off,
              'Görüntünün net olduğundan emin olun',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {});
            },
            child: const Text('Tekrar Dene'),
          ),
        ],
      ),
    );
  }

  void _showNoSoilDetectedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange[700],
              size: 28,
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Toprak Tanınamadı',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.landscape_outlined,
                    color: Colors.orange[600],
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Görüntüde analiz edilebilir toprak bulunamadı.',
                      style: TextStyle(
                        color: Colors.orange[900],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Daha iyi sonuç için:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildTipRow(
              Icons.camera_alt,
              'Kamerayı doğrudan toprağa doğrultun',
            ),
            _buildTipRow(
              Icons.wb_sunny,
              'Yeterli aydınlatma olduğundan emin olun',
            ),
            _buildTipRow(
              Icons.grass,
              'Çim, bitki veya taş yerine toprağı çekin',
            ),
            _buildTipRow(Icons.zoom_in, 'Toprağa daha yakın çekim yapın'),
            _buildTipRow(
              Icons.filter_hdr,
              'Gökyüzü veya su gibi alanlardan kaçının',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                // _capturedImage removed
              });
            },
            child: const Text('Tekrar Dene'),
          ),
        ],
      ),
    );
  }

  Widget _buildTipRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  void _showAnalysisError(String error, {String title = 'Analiz Hatası'}) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red[600]),
            const SizedBox(width: 8),
            Expanded(child: Text(title)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Analiz sırasında bir hata oluştu.',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                error,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.red[800],
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  void _onQRCodeDetected(BarcodeCapture capture) {
    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty && _scannedQRCode == null) {
      final String? code = barcodes.first.rawValue;
      if (code != null) {
        setState(() {
          _scannedQRCode = code;
        });
        _qrController?.stop();
        _showQRResultDialog(code);
      }
    }
  }

  void _showQRResultDialog(String code) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('QR Kod Bulundu'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code, size: 64, color: Colors.green),
            const SizedBox(height: 16),
            Text(
              code,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _scannedQRCode = null;
              });
              _qrController?.start();
            },
            child: const Text('Tekrar Tara'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, code);
            },
            child: const Text('Tamam'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _qrController?.dispose();
    _soilService.dispose();
    _plantService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(_title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black.withOpacity(0.4),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _buildBody(colorScheme),
    );
  }

  Widget _buildBody(ColorScheme colorScheme) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 16),
            Text('Kamera başlatılıyor...', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.white),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  await _initializePage();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
                child: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return const Center(child: Text('Kamera hazır değil', style: TextStyle(color: Colors.white)));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera Preview Layer
        widget.mode == ScanMode.qr ? _buildQRScanner() : _buildCameraPreview(),
        
        // Info Banner Layer
        Positioned(
          top: kToolbarHeight + MediaQuery.of(context).padding.top + 20,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    widget.mode == ScanMode.qr ? Icons.qr_code_scanner : Icons.info_outline,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    _description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Bottom Controls Layer
        if (widget.mode != ScanMode.qr)
          Positioned(
            bottom: 40,
            left: 30,
            right: 30,
            child: _buildCameraControls(colorScheme),
          ),
      ],
    );
  }

  Widget _buildCameraPreview() {
    if (_cameraController == null || !_cameraController!.value.isInitialized) {
      return const Center(child: Text('Kamera hazır değil', style: TextStyle(color: Colors.white)));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(_cameraController!),
        Center(
          child: _buildCornerMarkers(),
        ),
      ],
    );
  }

  Widget _buildQRScanner() {
    return Stack(
      fit: StackFit.expand,
      children: [
        MobileScanner(controller: _qrController!, onDetect: _onQRCodeDetected),
        Center(
          child: _buildCornerMarkers(),
        ),
      ],
    );
  }

  Widget _buildCornerMarkers() {
    const double size = 40;
    const double thickness = 4;
    const Color color = Colors.white;

    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        children: [
          Positioned(top: 0, left: 0, child: Container(width: size, height: thickness, color: color, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)))),
          Positioned(top: 0, left: 0, child: Container(width: thickness, height: size, color: color, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)))),
          Positioned(top: 0, right: 0, child: Container(width: size, height: thickness, color: color, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)))),
          Positioned(top: 0, right: 0, child: Container(width: thickness, height: size, color: color, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)))),
          Positioned(bottom: 0, left: 0, child: Container(width: size, height: thickness, color: color, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)))),
          Positioned(bottom: 0, left: 0, child: Container(width: thickness, height: size, color: color, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)))),
          Positioned(bottom: 0, right: 0, child: Container(width: size, height: thickness, color: color, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)))),
          Positioned(bottom: 0, right: 0, child: Container(width: thickness, height: size, color: color, decoration: BoxDecoration(borderRadius: BorderRadius.circular(2)))),
        ],
      ),
    );
  }

  Widget _buildCameraControls(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Colors.white.withOpacity(0.15), width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            onPressed: _isAnalyzing ? null : _pickFromGallery,
            icon: Icon(
              Icons.photo_library_rounded,
              color: _isAnalyzing ? Colors.white38 : Colors.white,
              size: 28,
            ),
            tooltip: 'Galeriden Seç',
          ),
          GestureDetector(
            onTap: _isAnalyzing ? null : _takePicture,
            child: Opacity(
              opacity: _isAnalyzing ? 0.5 : 1,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.8), width: 3),
                  color: Colors.white.withOpacity(0.2),
                ),
                child: Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: _switchCamera,
            icon: const Icon(
              Icons.flip_camera_ios_rounded,
              color: Colors.white,
              size: 28,
            ),
            tooltip: 'Kamera Değiştir',
          ),
        ],
      ),
    );
  }

  Future<void> _switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;
    if (_cameraController == null) return;

    final currentIndex = _cameras!.indexOf(_cameraController!.description);
    final newIndex = (currentIndex + 1) % _cameras!.length;

    await _cameraController?.dispose();

    _cameraController = CameraController(
      _cameras![newIndex],
      ResolutionPreset.high,
      enableAudio: false,
    );

    await _cameraController!.initialize();

    if (mounted) {
      setState(() {});
    }
  }
}

