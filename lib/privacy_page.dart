import 'package:flutter/material.dart';

class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kebijakan Privasi'),
          backgroundColor: const Color(0xFF00A86B), foregroundColor: Colors.white),
      backgroundColor: const Color(0xFFF0FFF4),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _header('Kebijakan Privasi FruitScan'),
          _sub('Terakhir diperbarui: Juni 2025'),
          const SizedBox(height: 16),
          _section('1. Informasi yang Kami Kumpulkan',
              'FruitScan mengumpulkan informasi berikut:\n\n'
              '• Nama lengkap dan nomor HP saat pendaftaran\n'
              '• Foto yang digunakan untuk analisis buah\n'
              '• Riwayat hasil scan buah\n'
              '• Foto profil (opsional)\n\n'
              'Semua data disimpan secara lokal di perangkat kamu dan tidak dikirim ke server manapun.'),
          _section('2. Penggunaan Data',
              'Data yang dikumpulkan digunakan untuk:\n\n'
              '• Mengidentifikasi pengguna dan mengelola akun\n'
              '• Menyimpan riwayat scan untuk referensi pribadi\n'
              '• Menampilkan informasi profil pengguna\n\n'
              'Kami tidak menggunakan data kamu untuk keperluan komersial atau iklan.'),
          _section('3. Keamanan Data',
              'FruitScan berkomitmen menjaga keamanan data kamu:\n\n'
              '• Data disimpan lokal di perangkat\n'
              '• Tidak ada transmisi data ke internet\n'
              '• Aplikasi bekerja sepenuhnya offline'),
          _section('4. Hak Pengguna',
              'Kamu memiliki hak untuk:\n\n'
              '• Mengakses dan melihat data pribadi kamu\n'
              '• Menghapus riwayat scan kapan saja\n'
              '• Mengubah foto profil\n'
              '• Menghapus akun dengan cara menghapus aplikasi'),
          _section('5. Kontak',
              'Jika ada pertanyaan mengenai kebijakan privasi ini, '
              'silakan hubungi pengembang melalui institusi terkait.'),
        ]),
      ),
    );
  }

  Widget _header(String t) => Text(t, style: const TextStyle(
      fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E)));
  Widget _sub(String t) => Padding(padding: const EdgeInsets.only(top: 4),
      child: Text(t, style: const TextStyle(fontSize: 12, color: Colors.grey)));
  Widget _section(String title, String body) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: const Color(0xFF00A86B).withValues(alpha: 0.07),
            blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 14,
          fontWeight: FontWeight.bold, color: Color(0xFF00A86B))),
      const SizedBox(height: 8),
      Text(body, style: const TextStyle(
          fontSize: 13, height: 1.6, color: Color(0xFF555555))),
    ]),
  );
}