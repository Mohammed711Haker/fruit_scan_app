import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Syarat & Ketentuan'),
          backgroundColor: const Color(0xFF00A86B), foregroundColor: Colors.white),
      backgroundColor: const Color(0xFFF0FFF4),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _header('Syarat & Ketentuan FruitScan'),
          _sub('Berlaku sejak: Juni 2025'),
          const SizedBox(height: 16),
          _section('1. Penerimaan Syarat',
              'Dengan menggunakan aplikasi FruitScan, kamu menyetujui syarat dan ketentuan ini. Jika tidak setuju, mohon tidak menggunakan aplikasi ini.'),
          _section('2. Penggunaan Aplikasi',
              '• Aplikasi ini diperuntukkan untuk keperluan informatif dan edukatif\n'
              '• Hasil deteksi AI bersifat perkiraan dan tidak menggantikan saran ahli gizi\n'
              '• Pengguna bertanggung jawab atas penggunaan aplikasi ini\n'
              '• Dilarang menggunakan aplikasi untuk tujuan yang merugikan pihak lain'),
          _section('3. Batasan Layanan',
              '• FruitScan tidak bertanggung jawab atas keputusan yang diambil berdasarkan hasil deteksi\n'
              '• Akurasi deteksi bergantung pada kualitas foto yang diberikan\n'
              '• Aplikasi dapat mengalami gangguan sewaktu-waktu untuk pemeliharaan'),
          _section('4. Akun Pengguna',
              '• Pengguna bertanggung jawab menjaga kerahasiaan sandi akun\n'
              '• Satu nomor HP hanya dapat digunakan untuk satu akun\n'
              '• Kami berhak menangguhkan akun yang melanggar ketentuan'),
          _section('5. Perubahan Ketentuan',
              'Kami dapat mengubah syarat dan ketentuan ini sewaktu-waktu. Perubahan akan diberitahukan melalui pembaruan aplikasi.'),
          _section('6. Hukum yang Berlaku',
              'Syarat dan ketentuan ini diatur berdasarkan hukum yang berlaku di Republik Indonesia.'),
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