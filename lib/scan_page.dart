import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'result_page.dart';
import 'camera_scan_page.dart';

class ScanPage extends StatefulWidget {
  final bool useCamera;
  const ScanPage({super.key, required this.useCamera});
  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  File? _imageFile;
  bool _isLoading = false;
  Interpreter? _interpreter;
  List<String>? _labels;
  Map<String, dynamic>? _giziData;

  // Threshold keyakinan minimum (15%) — di bawah ini = tidak terdeteksi
  static const double _threshold = 0.15;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset(
          'assets/models/model_buah.tflite');
      final lRaw = await rootBundle.loadString('assets/data/labels.json');
      final lMap = json.decode(lRaw) as Map<String, dynamic>;
      _labels = List.generate(lMap.length,
          (i) => lMap[i.toString()] ?? 'Unknown');
      final gRaw = await rootBundle.loadString('assets/data/gizi_buah.json');
      _giziData = json.decode(gRaw) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Error load model: $e');
    }
  }

  Future<void> _openCamera() async {
    final result = await Navigator.push<File>(
        context, MaterialPageRoute(builder: (_) => const CameraScanPage()));
    if (result != null) setState(() => _imageFile = result);
  }

  Future<void> _pickGaleri() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<void> _predict() async {
    if (_imageFile == null || _interpreter == null) return;
    setState(() => _isLoading = true);

    try {
      final bytes   = await _imageFile!.readAsBytes();
      final decoded = img.decodeImage(bytes)!;
      final resized = img.copyResize(decoded, width: 224, height: 224);

      final input = List.generate(1, (_) =>
        List.generate(224, (y) =>
          List.generate(224, (x) {
            final px = resized.getPixel(x, y);
            return [
              px.r.toDouble() / 255.0,
              px.g.toDouble() / 255.0,
              px.b.toDouble() / 255.0,
            ];
          })));

      final output = List.filled(1 * _labels!.length, 0.0)
          .reshape([1, _labels!.length]);
      _interpreter!.run(input, output);

      final scores = output[0] as List<double>;
      int bestIdx = 0; double best = 0;
      for (int i = 0; i < scores.length; i++) {
        if (scores[i] > best) { best = scores[i]; bestIdx = i; }
      }

      if (!mounted) return;

      // ── Cek threshold — jika di bawah 55%, tidak terdeteksi ──
      if (best < _threshold) {
        setState(() => _isLoading = false);
        _showTidakTerdeteksi(best);
        return;
      }

      final nama      = _labels![bestIdx];
      final keyakinan = (best * 100).toStringAsFixed(1);
      final gizi      = _giziData?[nama] as Map<String, dynamic>?;

      await _saveHistory(nama, gizi?['emoji'] ?? '🍎',
          keyakinan, _imageFile!.path);

      if (!mounted) return;
      await Navigator.push(context, MaterialPageRoute(
        builder: (_) => ResultPage(
          imagePath: _imageFile!.path,
          namaBuah: nama,
          keyakinan: keyakinan,
          gizi: gizi,
        ),
      ));
      if (mounted) setState(() => _imageFile = null);
    } catch (e) {
      debugPrint('Error predict: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  // ── Dialog tidak terdeteksi ──
  void _showTidakTerdeteksi(double confidence) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                shape: BoxShape.circle,
              ),
              child: const Text('🔍',
                  style: TextStyle(fontSize: 44)),
            ),
            const SizedBox(height: 16),
            const Text('Tidak Dapat Terdeteksi',
                style: TextStyle(fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A2E))),
            const SizedBox(height: 10),
            Text(
              'Keyakinan AI terlalu rendah (${(confidence * 100).toStringAsFixed(1)}%).\n\n'
              'Kemungkinan penyebab:\n'
              '• Objek bukan salah satu dari 20 buah\n'
              '• Foto terlalu gelap atau buram\n'
              '• Buah tidak terlihat jelas di foto',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, height: 1.6, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '20 buah: Pisang, Mangga, Apel, Jeruk, Alpukat,\n'
                'Stroberi, Nanas, Salak, Jambu Biji, Kelapa,\n'
                'Pepaya, Lemon, Anggur, Semangka, Kiwi,\n'
                'Manggis, Rambutan, Buah Naga, Kurma, Persik',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 10, color: Color(0xFF2E7D32), height: 1.5),
              ),
            ),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF00A86B),
                    side: const BorderSide(color: Color(0xFF00A86B)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() => _imageFile = null);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00A86B),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Coba Lagi'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Future<void> _saveHistory(String nama, String emoji,
      String keyakinan, String path) async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('current_user_phone') ?? '';
    final hist  = prefs.getStringList('scan_history_$phone') ?? [];
    hist.insert(0, json.encode({
      'nama': nama, 'emoji': emoji,
      'keyakinan': keyakinan, 'imagePath': path,
      'timestamp': DateTime.now().toIso8601String(),
      'feedback': null,
      'correctedLabel': null,
      'correctedEmoji': null,
    }));
    await prefs.setStringList('scan_history_$phone', hist.take(50).toList());
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            // Header
            Row(children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF00A86B),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.asset('assets/images/logo.png', height: 34,
                    errorBuilder: (_, __, ___) => const Text('🍎',
                        style: TextStyle(fontSize: 24))),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('FruitScan', style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold,
                      color: Color(0xFF00A86B))),
                  Text('Deteksi Buah & Info Gizi',
                      style: TextStyle(fontSize: 11, color: Colors.grey)),
                ],
              ),
            ]),
            const SizedBox(height: 16),

            // Preview foto
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(
                      color: const Color(0xFF00A86B).withValues(alpha: 0.1),
                      blurRadius: 12, offset: const Offset(0, 4))],
                ),
                child: _imageFile != null
                    ? Stack(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(_imageFile!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity),
                        ),
                        Positioned(top: 12, right: 12,
                          child: GestureDetector(
                            onTap: () => setState(() => _imageFile = null),
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.close,
                                  color: Colors.white, size: 18)),
                          )),
                      ])
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              gradient: RadialGradient(colors: [
                                const Color(0xFF00A86B).withValues(alpha: 0.15),
                                const Color(0xFF00A86B).withValues(alpha: 0.03),
                              ]),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.qr_code_scanner,
                                size: 64, color: Color(0xFF00A86B)),
                          ),
                          const SizedBox(height: 16),
                          const Text('Scan atau pilih foto buah',
                              style: TextStyle(fontWeight: FontWeight.w600,
                                  fontSize: 15, color: Color(0xFF1A1A2E))),
                          const SizedBox(height: 6),
                          const Text(
                            'Arahkan kamera ke buah atau\nupload foto dari galeri',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 12),
                          // Info 20 buah
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F5E9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Mendukung 20 jenis buah Indonesia',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11,
                                  color: Color(0xFF00A86B),
                                  fontWeight: FontWeight.w500)),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 14),

            // Tombol kamera & galeri
            Row(children: [
              Expanded(child: _btnOutline(
                Icons.qr_code_scanner, 'Kamera Scan',
                _isLoading ? null : _openCamera)),
              const SizedBox(width: 10),
              Expanded(child: _btnOutline(
                Icons.photo_library_outlined, 'Galeri',
                _isLoading ? null : _pickGaleri)),
            ]),
            const SizedBox(height: 10),

            // Tombol analisis
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: (_imageFile == null || _isLoading) ? null : _predict,
                icon: _isLoading
                    ? const SizedBox(width: 18, height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.search),
                label: Text(_isLoading ? 'Menganalisis...' : 'Analisis Buah'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _imageFile != null
                      ? const Color(0xFFFF6B35) : Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  textStyle: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _btnOutline(IconData icon, String label, VoidCallback? onTap) =>
      OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF00A86B),
          side: const BorderSide(color: Color(0xFF00A86B)),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
      );
}