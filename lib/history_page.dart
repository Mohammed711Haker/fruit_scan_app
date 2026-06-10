import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'result_page.dart';
import 'utils/history_image_loader.dart';
import 'widgets/history_thumbnail.dart';
 
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}
 
class _HistoryPageState extends State<HistoryPage> {
  List<Map<String, dynamic>> _history = [];
 
  @override
  void initState() {
    super.initState();
    _loadHistory();
  }
 
  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getStringList('scan_history') ?? [];
    if (!mounted) return;
    setState(() {
      _history = raw
          .map((e) => json.decode(e) as Map<String, dynamic>)
          .toList();
    });
  }
 
  Future<void> _deleteItem(int index) async {
    final prefs = await SharedPreferences.getInstance();
    final raw   = prefs.getStringList('scan_history') ?? [];
    raw.removeAt(index);
    await prefs.setStringList('scan_history', raw);
    if (!mounted) return;
    setState(() => _history.removeAt(index));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Riwayat dihapus'),
        backgroundColor: Color(0xFF00A86B),
        duration: Duration(seconds: 2),
      ),
    );
  }
 
  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Semua Riwayat?'),
        content: const Text(
            'Semua data riwayat scan akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red),
            child: const Text('Hapus Semua',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('scan_history');
      if (!mounted) return;
      setState(() => _history.clear());
    }
  }
 
  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day}/${dt.month}/${dt.year} '
          '${dt.hour.toString().padLeft(2, '0')}:'
          '${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '-';
    }
  }
 
  Future<void> _openDetail(Map<String, dynamic> item) async {
    final imageBytes = await loadHistoryImageBytes(item);
    if (imageBytes == null) return;

    final raw = await rootBundle.loadString('assets/data/gizi_buah.json');
    final data = json.decode(raw) as Map<String, dynamic>;
    final gizi = data[item['nama']] as Map<String, dynamic>?;

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPage(
          imageBytes: imageBytes,
          imagePath: item['imagePath'] as String?,
          namaBuah: item['nama'] ?? '',
          keyakinan: item['keyakinan'] ?? '0',
          gizi: gizi,
        ),
      ),
    );
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      appBar: AppBar(
        title: const Text('Riwayat Scan'),
        backgroundColor: const Color(0xFF00A86B),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Hapus Semua',
              onPressed: _clearAll,
            ),
        ],
      ),
      body: _history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE8F5E9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.history,
                        size: 56, color: Color(0xFF00A86B)),
                  ),
                  const SizedBox(height: 16),
                  const Text('Belum ada riwayat scan',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  const Text(
                    'Scan buah dulu untuk melihat riwayatnya di sini',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _history.length,
              itemBuilder: (_, i) {
                final item = _history[i];

                return Dismissible(
                  key: Key('$i-${item['timestamp']}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: Colors.red[400],
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) => _deleteItem(i),
                  child: GestureDetector(
                    onTap: () => _openDetail(item),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00A86B)
                                .withValues(alpha: 0.07),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ],
                      ),
                      child: Row(children: [
                        // Foto kecil atau emoji
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: buildHistoryThumbnail(item),
                        ),
                        const SizedBox(width: 14),
                        // Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item['emoji'] ?? '🍎'} ${item['nama'] ?? '-'}',
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A2E)),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Keyakinan: ${item['keyakinan'] ?? '-'}%',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF00A86B)),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _formatTime(item['timestamp'] ?? ''),
                                style: TextStyle(
                                    fontSize: 11, color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right,
                            color: Colors.grey, size: 20),
                      ]),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
 