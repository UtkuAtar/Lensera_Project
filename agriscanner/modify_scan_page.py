import re

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/scan_page.dart', 'r') as f:
    content = f.read()

# I will replace from "  @override\n  Widget build(BuildContext context) {" to the end of "_switchCamera() {" and matching brace.
# Actually, it's safer to use regex to capture the whole section.
# Let's find where build(BuildContext context) starts.

target_pattern = re.compile(r'  @override\n  Widget build\(BuildContext context\) \{.*\}', re.DOTALL)

replacement = '''  @override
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
'''

new_content = target_pattern.sub(replacement, content)

with open('/Users/utkuatar/Desktop/Bitirme/agriscanner/lib/pages/scan_page.dart', 'w') as f:
    f.write(new_content)

