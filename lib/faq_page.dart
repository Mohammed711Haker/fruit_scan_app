import 'package:flutter/material.dart';

class FaqPage extends StatelessWidget {
  const FaqPage({super.key});

  static const _faqs = [
    {'q': 'Bagaimana cara menggunakan FruitScan?',
     'a': 'Buka halaman Scan, lalu pilih "Kamera" untuk foto langsung '
          'atau "Galeri" untuk upload foto dari HP. Setelah foto dipilih, '
          'tekan tombol "Analisis Buah" dan tunggu hasilnya.'},
    {'q': 'Buah apa saja yang bisa dideteksi?',
     'a': 'FruitScan mendukung 20 jenis buah: Pisang, Mangga, Pepaya, '
          'Nanas, Kelapa, Jambu Biji, Salak, Rambutan, Apel, Alpukat, '
          'Kiwi, Persik, Jeruk, Lemon, Manggis, Stroberi, Anggur, '
          'Kurma, Buah Naga, dan Semangka.'},
    {'q': 'Mengapa hasil deteksi tidak akurat?',
     'a': 'Akurasi tergantung kualitas foto. Tips untuk hasil terbaik:\n'
          '• Pastikan pencahayaan cukup\n'
          '• Foto buah dengan jelas dan fokus\n'
          '• Hindari background yang terlalu ramai\n'
          '• Foto dari jarak dekat (20-30cm)'},
    {'q': 'Apakah data saya aman?',
     'a': 'Semua data tersimpan lokal di perangkat kamu. '
          'FruitScan tidak mengirim data apapun ke server eksternal.'},
    {'q': 'Bagaimana cara melihat riwayat scan?',
     'a': 'Pergi ke halaman "Riwayat" di menu bawah. '
          'Semua hasil scan tersimpan otomatis di sana. '
          'Kamu bisa menghapus riwayat yang tidak diinginkan.'},
    {'q': 'Apakah bisa digunakan tanpa internet?',
     'a': 'Ya! FruitScan bekerja sepenuhnya offline. '
          'Model AI sudah tertanam di dalam aplikasi.'},
    {'q': 'Bagaimana cara menghapus beberapa riwayat sekaligus?',
     'a': 'Di halaman Riwayat, tekan ikon checklist di pojok kanan atas, '
          'pilih data yang ingin dihapus, lalu tekan ikon tempat sampah. '
          'Ada juga opsi "Pilih Semua" untuk memilih semua sekaligus.'},
    {'q': 'Bagaimana cara mengganti foto profil?',
     'a': 'Di halaman Profil, tekan ikon kamera di pojok foto profil. '
          'Kamu bisa memilih foto dari galeri atau mengambil foto baru.'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bantuan & FAQ'),
          backgroundColor: const Color(0xFF00A86B), foregroundColor: Colors.white),
      backgroundColor: const Color(0xFFF0FFF4),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _faqs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) {
          final f = _faqs[i];
          return Theme(
            data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(
                    color: const Color(0xFF00A86B).withValues(alpha: 0.07),
                    blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 4),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                leading: Container(
                  width: 28, height: 28,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F5E9), shape: BoxShape.circle),
                  child: Center(child: Text('${i + 1}', style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.bold,
                      color: Color(0xFF00A86B)))),
                ),
                title: Text(f['q']!, style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A2E))),
                iconColor: const Color(0xFF00A86B),
                collapsedIconColor: Colors.grey,
                children: [
                  Text(f['a']!, style: const TextStyle(
                      fontSize: 13, height: 1.6, color: Color(0xFF555555))),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}