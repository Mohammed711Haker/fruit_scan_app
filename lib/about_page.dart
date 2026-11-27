import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Aplikasi'),
          backgroundColor: const Color(0xFF00A86B), foregroundColor: Colors.white),
      backgroundColor: const Color(0xFFF0FFF4),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFF00A86B), Color(0xFF004D40)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(children: [
              Image.asset('assets/images/logo.png', height: 80,
                  errorBuilder: (_, __, ___) =>
                      const Text('🍎', style: TextStyle(fontSize: 56))),
              const SizedBox(height: 12),
              const Text('FruitScan', style: TextStyle(fontSize: 24,
                  fontWeight: FontWeight.bold, color: Colors.white)),
              const SizedBox(height: 4),
              const Text('Versi 1.0.0', style: TextStyle(
                  color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 8),
              Container(padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20)),
                child: const Text('Deteksi Buah & Info Kandungan Gizi',
                    style: TextStyle(color: Colors.white, fontSize: 12))),
            ]),
          ),
          const SizedBox(height: 20),
          _card('📱 Tentang FruitScan',
              'FruitScan adalah aplikasi mobile berbasis kecerdasan buatan (AI) '
              'yang dapat mendeteksi jenis buah dari foto dan menampilkan '
              'informasi kandungan gizi secara lengkap. Dikembangkan sebagai '
              'project akhir mata kuliah Kecerdasan Buatan.'),
          const SizedBox(height: 12),
          _card('🧠 Teknologi yang Digunakan',
              '• Model AI: MobileNetV2 + Transfer Learning\n'
              '• Framework: TensorFlow Lite\n'
              '• UI: Flutter / Dart\n'
              '• Akurasi Model: 86.73%\n'
              '• Jumlah Kelas: 20 jenis buah Indonesia'),
          const SizedBox(height: 12),
          _card('🎯 Fitur Utama',
              '• Deteksi buah via kamera atau upload foto\n'
              '• Info kandungan gizi lengkap (kalori, vitamin, mineral)\n'
              '• Manfaat kesehatan per buah\n'
              '• Waktu terbaik konsumsi buah\n'
              '• Saran olahan sehat\n'
              '• Riwayat scan tersimpan\n'
              '• Profil pengguna'),
          const SizedBox(height: 12),
          _card('👨‍💻 Pengembang',
              'Dikembangkan oleh mahasiswa\nMata Kuliah: Kecerdasan Buatan\n'
              'Program Studi: Teknik Informatika\n\n'
              '© 2025 FruitScan. All rights reserved.'),
        ]),
      ),
    );
  }

  Widget _card(String title, String content) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: const Color(0xFF00A86B).withValues(alpha: 0.07),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 14,
            fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        const SizedBox(height: 8),
        Text(content, style: const TextStyle(
            fontSize: 13, height: 1.6, color: Color(0xFF555555))),
      ]),
    );
  }
}