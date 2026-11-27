import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';

class CameraScanPage extends StatefulWidget {
  const CameraScanPage({super.key});
  @override
  State<CameraScanPage> createState() => _CameraScanPageState();
}

class _CameraScanPageState extends State<CameraScanPage>
    with WidgetsBindingObserver {
  CameraController? _ctrl;
  List<CameraDescription> _cameras = [];
  bool _ready   = false;
  bool _loading = false;
  bool _flash   = false;
  int  _camIdx  = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;
      await _startCamera(_camIdx);
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  Future<void> _startCamera(int idx) async {
    final ctrl = CameraController(
      _cameras[idx],
      ResolutionPreset.high,
      enableAudio: false,
    );
    try {
      await ctrl.initialize();
      if (!mounted) return;
      _ctrl?.dispose();
      setState(() { _ctrl = ctrl; _ready = true; });
    } catch (e) {
      debugPrint('Camera start error: $e');
    }
  }

  Future<void> _toggleFlash() async {
    if (_ctrl == null) return;
    _flash = !_flash;
    await _ctrl!.setFlashMode(_flash ? FlashMode.torch : FlashMode.off);
    setState(() {});
  }

  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;
    _camIdx = (_camIdx + 1) % _cameras.length;
    setState(() => _ready = false);
    await _startCamera(_camIdx);
  }

  Future<void> _capture() async {
    if (_ctrl == null || !_ctrl!.value.isInitialized || _loading) return;
    setState(() => _loading = true);
    try {
      final xFile = await _ctrl!.takePicture();
      final dir   = await getTemporaryDirectory();
      final path  = '${dir.path}/scan_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(xFile.path).copy(path);
      if (!mounted) return;
      Navigator.pop(context, File(path));
    } catch (e) {
      debugPrint('Capture error: $e');
      setState(() => _loading = false);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_ctrl == null || !_ctrl!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _ctrl?.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _startCamera(_camIdx);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [

        // Preview kamera
        if (_ready && _ctrl != null)
          Positioned.fill(
            child: CameraPreview(_ctrl!),
          )
        else
          const Center(child: CircularProgressIndicator(
              color: Color(0xFF00A86B))),

        // Overlay gelap di luar frame scan
        if (_ready)
          Positioned.fill(
            child: CustomPaint(
              painter: _ScanOverlay(
                frameSize: size.width * 0.72,
                frameRadius: 16,
              ),
            ),
          ),

        // Label atas
        Positioned(
          top: MediaQuery.of(context).padding.top + 16,
          left: 0, right: 0,
          child: Column(children: [
            const Text('Scan Buah', style: TextStyle(
                color: Colors.white, fontSize: 18,
                fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Arahkan kamera ke buah dalam bingkai',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
          ]),
        ),

        // Tombol atas kanan (flash & switch)
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          right: 16,
          child: Column(children: [
            _iconBtn(
              _flash ? Icons.flash_on : Icons.flash_off,
              _flash ? const Color(0xFFFFD740) : Colors.white,
              _toggleFlash,
            ),
            const SizedBox(height: 8),
            if (_cameras.length > 1)
              _iconBtn(Icons.flip_camera_ios, Colors.white, _switchCamera),
          ]),
        ),

        // Tombol tutup (kiri atas)
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          child: _iconBtn(Icons.close, Colors.white,
              () => Navigator.pop(context)),
        ),

        // Animasi scan line
        if (_ready)
          _ScanLine(frameSize: size.width * 0.72),

        // Tombol capture (bawah tengah)
        Positioned(
          bottom: 48, left: 0, right: 0,
          child: Center(
            child: GestureDetector(
              onTap: _loading ? null : _capture,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: _loading ? 64 : 72,
                height: _loading ? 64 : 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _loading
                      ? Colors.white38
                      : const Color(0xFF00A86B),
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [BoxShadow(
                      color: const Color(0xFF00A86B).withValues(alpha: 0.5),
                      blurRadius: 20, spreadRadius: 4)],
                ),
                child: _loading
                    ? const Center(child: SizedBox(width: 28, height: 28,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 3)))
                    : const Icon(Icons.camera, color: Colors.white, size: 32),
              ),
            ),
          ),
        ),

        // Label bawah
        Positioned(
          bottom: 24, left: 0, right: 0,
          child: const Center(
            child: Text('Tekan untuk mengambil foto',
                style: TextStyle(color: Colors.white60, fontSize: 12)),
          ),
        ),
      ]),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black38,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 24),
      ),
    );
  }
}

// Custom painter untuk overlay scan frame
class _ScanOverlay extends CustomPainter {
  final double frameSize;
  final double frameRadius;
  _ScanOverlay({required this.frameSize, required this.frameRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withValues(alpha: 0.55);
    final cx    = size.width / 2;
    final cy    = size.height / 2;
    final half  = frameSize / 2;

    final full   = Rect.fromLTWH(0, 0, size.width, size.height);
    final frame  = RRect.fromRectAndRadius(
      Rect.fromLTRB(cx - half, cy - half, cx + half, cy + half),
      Radius.circular(frameRadius),
    );

    final path = Path()
      ..addRect(full)
      ..addRRect(frame)
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, paint);

    // Sudut-sudut bingkai (corner brackets)
    final corner = Paint()
      ..color = const Color(0xFF00A86B)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const len = 24.0;
    final r   = frameRadius;
    final l   = cx - half; final t = cy - half;
    final ri  = cx + half; final b = cy + half;

    // Sudut kiri atas
    canvas.drawLine(Offset(l + r, t),   Offset(l + r + len, t),   corner);
    canvas.drawLine(Offset(l, t + r),   Offset(l, t + r + len),   corner);
    // Sudut kanan atas
    canvas.drawLine(Offset(ri - r, t),  Offset(ri - r - len, t),  corner);
    canvas.drawLine(Offset(ri, t + r),  Offset(ri, t + r + len),  corner);
    // Sudut kiri bawah
    canvas.drawLine(Offset(l + r, b),   Offset(l + r + len, b),   corner);
    canvas.drawLine(Offset(l, b - r),   Offset(l, b - r - len),   corner);
    // Sudut kanan bawah
    canvas.drawLine(Offset(ri - r, b),  Offset(ri - r - len, b),  corner);
    canvas.drawLine(Offset(ri, b - r),  Offset(ri, b - r - len),  corner);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}

// Animasi garis scan yang bergerak naik-turun
class _ScanLine extends StatefulWidget {
  final double frameSize;
  const _ScanLine({required this.frameSize});
  @override
  State<_ScanLine> createState() => _ScanLineState();
}

class _ScanLineState extends State<_ScanLine>
    with SingleTickerProviderStateMixin {
  late AnimationController _anim;
  late Animation<double> _pos;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
        duration: const Duration(seconds: 2), vsync: this)
      ..repeat(reverse: true);
    _pos = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _anim, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size  = MediaQuery.of(context).size;
    final half  = widget.frameSize / 2;
    final top   = size.height / 2 - half;

    return AnimatedBuilder(
      animation: _pos,
      builder: (_, __) {
        final y = top + _pos.value * widget.frameSize;
        return Positioned(
          top: y,
          left: size.width / 2 - half + 8,
          right: size.width / 2 - half + 8,
          child: Container(
            height: 2,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFF00A86B).withValues(alpha: 0.8),
                  const Color(0xFF00A86B),
                  const Color(0xFF00A86B).withValues(alpha: 0.8),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}