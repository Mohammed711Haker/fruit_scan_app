import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'result_page.dart';
import 'services/fruit_classifier.dart';

class ScanPage extends StatefulWidget {
  final bool useCamera;
  const ScanPage({super.key, required this.useCamera});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  Uint8List? _imageBytes;
  String? _imagePath;
  bool _isLoading = false;
  bool _modelLoading = true;
  bool _modelReady = false;
  List<String>? _labels;
  Map<String, dynamic>? _giziData;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadModel();
  }

  Future<void> _loadModel() async {
    setState(() {
      _modelLoading = true;
      _modelReady = false;
      _errorMessage = null;
    });
    try {
      final labelRaw = await rootBundle.loadString('assets/data/labels.json');
      final labelMap = json.decode(labelRaw) as Map<String, dynamic>;
      final giziRaw = await rootBundle.loadString('assets/data/gizi_buah.json');
      await loadFruitModel().timeout(
        const Duration(seconds: 90),
        onTimeout: () => throw StateError('Model load timeout'),
      );
      if (!mounted) return;
      setState(() {
        _labels = List.generate(
          labelMap.length,
          (i) => labelMap[i.toString()] ?? 'Unknown',
        );
        _giziData = json.decode(giziRaw) as Map<String, dynamic>;
        _modelReady = true;
        _modelLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      debugPrint('Error load model: $e');
      if (!mounted) return;
      setState(() {
        _modelLoading = false;
        _modelReady = false;
        _errorMessage = kIsWeb
            ? 'Model AI belum siap. Tunggu sebentar lalu tekan "Coba Lagi".'
            : 'Gagal memuat model AI.';
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imagePath = picked.path;
        _errorMessage = null;
      });
    }
  }

  Future<void> _openResult(String nama, String keyakinan) async {
    final gizi = _giziData?[nama] as Map<String, dynamic>?;
    await _saveToHistory(
      nama,
      gizi?['emoji'] ?? '🍎',
      keyakinan,
      _imageBytes!,
      _imagePath,
    );

    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(
          imageBytes: _imageBytes!,
          imagePath: _imagePath,
          namaBuah: nama,
          keyakinan: keyakinan,
          gizi: gizi,
        ),
      ),
    );
  }

  Future<void> _predict() async {
    if (_imageBytes == null || !_modelReady || _labels == null) return;
    setState(() => _isLoading = true);
    try {
      final result = await predictFruit(_imageBytes!);
      final nama = _labels![result.index];
      final keyakinan = (result.confidence * 100).toStringAsFixed(1);
      await _openResult(nama, keyakinan);
    } catch (e) {
      debugPrint('Error predict: $e');
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Analisis gagal. Coba gambar lain atau pilih manual.';
      });
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _pickFruitManual() async {
    if (_imageBytes == null || _labels == null) return;

    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (context, controller) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF0FFF4),
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text(
                'Pilih Jenis Buah',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E),
                ),
              ),
              const Padding(
                padding: EdgeInsets.all(12),
                child: Text(
                  'Model AI belum siap di browser. Pilih buah secara manual.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: _labels!.length,
                  itemBuilder: (_, index) {
                    final nama = _labels![index];
                    final emoji =
                        (_giziData?[nama] as Map<String, dynamic>?)?['emoji'] ??
                            '🍎';
                    return ListTile(
                      leading: Text(emoji, style: const TextStyle(fontSize: 24)),
                      title: Text(nama),
                      onTap: () => Navigator.pop(context, nama),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected != null) {
      await _openResult(selected, 'Manual');
    }
  }

  void _onAnalyzePressed() {
    if (_imageBytes == null || _isLoading || _modelLoading) return;
    if (_modelReady) {
      _predict();
    } else if (kIsWeb) {
      _pickFruitManual();
    }
  }

  bool get _canAnalyze =>
      _imageBytes != null && !_isLoading && !_modelLoading && (_modelReady || kIsWeb);

  Future<void> _saveToHistory(
    String nama,
    String emoji,
    String keyakinan,
    Uint8List imageBytes,
    String? imagePath,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('scan_history') ?? [];
    final entry = json.encode({
      'nama': nama,
      'emoji': emoji,
      'keyakinan': keyakinan,
      'imagePath': kIsWeb ? '' : (imagePath ?? ''),
      'imageBase64': kIsWeb ? base64Encode(imageBytes) : '',
      'timestamp': DateTime.now().toIso8601String(),
    });
    history.insert(0, entry);
    await prefs.setStringList('scan_history', history.take(50).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF00A86B),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Text('🍎', style: TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('FruitScan',
                      style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00A86B))),
                  Text('Deteksi Buah & Info Gizi',
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ]),
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00A86B).withValues(alpha: 0.1),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: _imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.memory(_imageBytes!, fit: BoxFit.cover),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: const BoxDecoration(
                              color: Color(0xFFE8F5E9),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.camera_alt_outlined,
                                size: 56, color: Color(0xFF00A86B)),
                          ),
                          const SizedBox(height: 16),
                          const Text('Ambil foto atau pilih dari galeri',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 14)),
                          const SizedBox(height: 6),
                          const Text('untuk mendeteksi jenis buah',
                              style: TextStyle(
                                  color: Colors.grey, fontSize: 12)),
                        ],
                      ),
              ),
            ),
            if (_modelLoading) ...[
              const SizedBox(height: 12),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF00A86B),
                    ),
                  ),
                  SizedBox(width: 10),
                  Text(
                    'Memuat model AI... (±10 detik)',
                    style: TextStyle(color: Color(0xFF00A86B), fontSize: 13),
                  ),
                ],
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFC62828), fontSize: 13),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _modelLoading ? null : _loadModel,
                icon: const Icon(Icons.refresh, color: Color(0xFF00A86B)),
                label: const Text(
                  'Coba Lagi',
                  style: TextStyle(color: Color(0xFF00A86B)),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed:
                      _isLoading ? null : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Kamera'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF00A86B),
                    side: const BorderSide(color: Color(0xFF00A86B)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galeri'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF00A86B),
                    side: const BorderSide(color: Color(0xFF00A86B)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _canAnalyze ? _onAnalyzePressed : null,
                icon: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.search),
                label: Text(
                  _isLoading
                      ? 'Menganalisis...'
                      : _modelLoading
                          ? 'Menunggu model AI...'
                          : _modelReady
                              ? 'Analisis Buah'
                              : 'Pilih Buah Manual',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _canAnalyze
                      ? const Color(0xFF00A86B)
                      : Colors.grey,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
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
}
