import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'widgets/scan_image_preview.dart';

class ResultPage extends StatelessWidget {
  final Uint8List imageBytes;
  final String? imagePath;
  final String namaBuah;
  final String keyakinan;
  final Map<String, dynamic>? gizi;
  const ResultPage({
    super.key,
    required this.imageBytes,
    this.imagePath,
    required this.namaBuah,
    required this.keyakinan,
    required this.gizi,
  });
 
  @override
  Widget build(BuildContext context) {
    final emoji     = gizi?['emoji']     ?? '🍎';
    final kategori  = gizi?['kategori']  ?? '-';
    final kalori    = gizi?['kalori']    ?? '-';
    final karbo     = gizi?['karbohidrat'] ?? '-';
    final protein   = gizi?['protein']   ?? '-';
    final lemak     = gizi?['lemak']     ?? '-';
 
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      appBar: AppBar(
        title: const Text('Hasil Deteksi'),
        backgroundColor: const Color(0xFF00A86B),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
 
          // Foto
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: ScanImagePreview(
              imageBytes: imageBytes,
              height: 220,
              width: double.infinity,
            ),
          ),
          const SizedBox(height: 16),
 
          // Nama + Kategori
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: Colors.green.withOpacity(0.08),
                  blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Column(children: [
              Text('$emoji $namaBuah', style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E))),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(kategori, style: const TextStyle(
                    fontSize: 12, color: Color(0xFF00A86B))),
              ),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.psychology, size: 15, color: Colors.grey),
                const SizedBox(width: 4),
                Text('Keyakinan AI: $keyakinan%',
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
              ]),
            ]),
          ),
          const SizedBox(height: 14),
 
          // Ringkasan gizi (4 kolom)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF00A86B), Color(0xFF007A4D)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
              _statBox('Kalori', kalori),
              _statBox('Karbo', karbo),
              _statBox('Protein', protein),
              _statBox('Lemak', lemak),
            ]),
          ),
          const SizedBox(height: 16),
 
          // Tombol Lihat Detail
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showDetail(context),
              icon: const Icon(Icons.expand_more),
              label: const Text('Lihat Info Lengkap',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B35),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 10),
 
          // Tombol scan lagi
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.camera_alt),
              label: const Text('Scan Buah Lain'),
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
      ),
    );
  }
 
  Widget _statBox(String label, String value) {
    return Column(children: [
      Text(value, style: const TextStyle(
          color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ]);
  }
 
  void _showDetail(BuildContext context) {
    final serat    = gizi?['serat']       ?? '-';
    final vitamin  = gizi?['vitamin']     ?? '-';
    final mineral  = gizi?['mineral']     ?? '-';
    final manfaat  = (gizi?['manfaat']    as List?)?.cast<String>() ?? ['-'];
    final waktu    = gizi?['waktu_makan'] ?? '-';
    final olahan   = (gizi?['olahan']     as List?)?.cast<String>() ?? ['-'];
    final cocok    = (gizi?['cocok_untuk'] as List?)?.cast<String>() ?? ['-'];
    final simpan   = gizi?['cara_simpan'] ?? '-';
 
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF0FFF4),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4,
                decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            const Text('Info Lengkap', style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A2E))),
            const Divider(),
            Expanded(
              child: ListView(controller: ctrl, padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                children: [
                  _detailCard('📊 Gizi Lengkap / 100g', [
                    _row('Serat', serat),
                    _row('Vitamin', vitamin),
                    _row('Mineral', mineral),
                  ]),
                  _detailCard('💚 Manfaat Kesehatan',
                      manfaat.map((m) => _bullet(m)).toList()),
                  _detailCard('⏰ Waktu Terbaik Makan',
                      [Padding(padding: const EdgeInsets.only(top: 4),
                          child: Text(waktu, style: const TextStyle(
                              fontSize: 13, height: 1.6)))]),
                  _detailCard('🍳 Saran Olahan Sehat',
                      olahan.map((o) => _bullet(o)).toList()),
                  _detailCard('👥 Cocok untuk Siapa',
                      cocok.map((c) => _bullet(c)).toList()),
                  _detailCard('🧊 Cara Menyimpan',
                      [Padding(padding: const EdgeInsets.only(top: 4),
                          child: Text(simpan, style: const TextStyle(
                              fontSize: 13, height: 1.6)))]),
                ],
              ),
            ),
          ]),
        ),
      ),
    );
  }
 
  Widget _detailCard(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.06),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(
            fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 8),
        ...children,
      ]),
    );
  }
 
  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Text(label, style: const TextStyle(
            fontSize: 13, color: Colors.grey)),
        const Spacer(),
        Text(value, style: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A2E))),
      ]),
    );
  }
 
  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('• ', style: TextStyle(
            color: Color(0xFF00A86B), fontWeight: FontWeight.bold)),
        Expanded(child: Text(text, style: const TextStyle(
            fontSize: 13, height: 1.5))),
      ]),
    );
  }
}
 