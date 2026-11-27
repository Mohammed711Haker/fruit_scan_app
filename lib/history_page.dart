import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'result_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with WidgetsBindingObserver {
  List<Map<String, dynamic>> _history = [];
  bool _selectMode = false;
  Set<int> _selected = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('current_user_phone') ?? '';
    final raw   = prefs.getStringList('scan_history_$phone') ?? [];
    if (!mounted) return;
    setState(() {
      _history    = raw.map((e) => json.decode(e) as Map<String, dynamic>).toList();
      _isLoading  = false;
      _selectMode = false;
      _selected   = {};
    });
  }

  Future<void> _deleteSelected() async {
    if (_selected.isEmpty) return;
    final ok = await _confirm('Hapus ${_selected.length} data?',
        'Data yang dipilih akan dihapus permanen.');
    if (ok != true) return;
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('current_user_phone') ?? '';
    final raw   = prefs.getStringList('scan_history_$phone') ?? [];
    for (final i in (_selected.toList()..sort((a, b) => b.compareTo(a)))) {
      if (i < raw.length) raw.removeAt(i);
    }
    await prefs.setStringList('scan_history_$phone', raw);
    if (!mounted) return;
    setState(() {
      _history    = raw.map((e) => json.decode(e) as Map<String, dynamic>).toList();
      _selectMode = false;
      _selected   = {};
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Data terpilih dihapus'),
      backgroundColor: Color(0xFF00A86B),
    ));
  }

  Future<bool?> _confirm(String title, String body) => showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title), content: Text(body),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal')),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Hapus', style: TextStyle(color: Colors.white)),
        ),
      ],
    ),
  );

  void _toggleSelect(int i) => setState(() {
    if (_selected.contains(i)) {
      _selected.remove(i);
      if (_selected.isEmpty) _selectMode = false;
    } else {
      _selected.add(i);
    }
  });

  void _selectAll() => setState(() {
    if (_selected.length == _history.length) {
      _selected.clear(); _selectMode = false;
    } else {
      _selected = Set.from(List.generate(_history.length, (i) => i));
    }
  });

  String _formatTime(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      return '${dt.day}/${dt.month}/${dt.year} '
          '${dt.hour.toString().padLeft(2,'0')}:'
          '${dt.minute.toString().padLeft(2,'0')}';
    } catch (_) { return '-'; }
  }

  Future<void> _openDetail(Map<String, dynamic> item) async {
    final path = item['imagePath'] as String? ?? '';
    if (path.isEmpty || !File(path).existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('File foto tidak ditemukan'),
        backgroundColor: Colors.orange,
      ));
      return;
    }
    final rawG = await rootBundle.loadString('assets/data/gizi_buah.json');
    final dataG = json.decode(rawG) as Map<String, dynamic>;
    // Gunakan label koreksi jika ada
    final displayName = item['correctedLabel'] as String? ?? item['nama'] as String? ?? '';
    final gizi = dataG[displayName] as Map<String, dynamic>?;
    if (!mounted) return;
    await Navigator.push(context, MaterialPageRoute(
      builder: (_) => ResultPage(
        imagePath: path,
        namaBuah: item['nama'] as String? ?? '',
        keyakinan: item['keyakinan'] as String? ?? '0',
        gizi: gizi,
        fromHistory: true,
        existingFeedback: item['feedback'] as String?,
        correctedLabel: item['correctedLabel'] as String?,
      ),
    ));
    _load();
  }

  // ── Widget badge validasi ──
  Widget _feedbackBadge(Map<String, dynamic> item) {
    final fb = item['feedback'] as String?;
    if (fb == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.help_outline, size: 11, color: Colors.grey[500]),
          const SizedBox(width: 3),
          Text('Belum divalidasi', style: TextStyle(
              fontSize: 10, color: Colors.grey[500])),
        ]),
      );
    }
    if (fb == 'correct') {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF00A86B).withValues(alpha: 0.4)),
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.check_circle, size: 11, color: Color(0xFF00A86B)),
          SizedBox(width: 3),
          Text('Terverifikasi', style: TextStyle(
              fontSize: 10, color: Color(0xFF00A86B), fontWeight: FontWeight.w600)),
        ]),
      );
    }
    // incorrect
    final corr = item['correctedLabel'] as String? ?? '';
    final corrEmoji = item['correctedEmoji'] as String? ?? '';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFF6B35).withValues(alpha: 0.4)),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.edit, size: 11, color: Color(0xFFE65100)),
        const SizedBox(width: 3),
        Text('$corrEmoji $corr', style: const TextStyle(
            fontSize: 10, color: Color(0xFFE65100),
            fontWeight: FontWeight.w600)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allSel = _selected.length == _history.length && _history.isNotEmpty;
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      appBar: AppBar(
        title: Text(_selectMode
            ? '${_selected.length} dipilih' : 'Riwayat Scan'),
        backgroundColor: _selectMode
            ? const Color(0xFF004D40) : const Color(0xFF00A86B),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          if (_history.isNotEmpty && !_selectMode)
            IconButton(icon: const Icon(Icons.checklist),
                tooltip: 'Pilih item',
                onPressed: () => setState(() => _selectMode = true)),
          if (_selectMode) ...[
            TextButton(
              onPressed: _selectAll,
              child: Text(allSel ? 'Batal Semua' : 'Pilih Semua',
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
            IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: _selected.isEmpty ? null : _deleteSelected),
            IconButton(icon: const Icon(Icons.close),
                onPressed: () => setState(() {
                  _selectMode = false; _selected.clear();
                })),
          ],
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(
              color: Color(0xFF00A86B)))
          : RefreshIndicator(
              onRefresh: _load,
              color: const Color(0xFF00A86B),
              child: _history.isEmpty
                  ? ListView(children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.65,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: const BoxDecoration(
                                  color: Color(0xFFE8F5E9),
                                  shape: BoxShape.circle),
                              child: const Icon(Icons.history, size: 56,
                                  color: Color(0xFF00A86B)),
                            ),
                            const SizedBox(height: 16),
                            const Text('Belum ada riwayat scan',
                                style: TextStyle(fontSize: 16,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            const Text('Tarik ke bawah untuk refresh',
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ])
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _history.length,
                      itemBuilder: (_, i) {
                        final item = _history[i];
                        final path  = item['imagePath'] as String? ?? '';
                        final hasFile = path.isNotEmpty && File(path).existsSync();
                        final isSel   = _selected.contains(i);
                        final fb      = item['feedback'] as String?;
                        // Tampilkan nama koreksi jika ada
                        final dispName = item['correctedLabel'] as String?
                            ?? item['nama'] as String? ?? '-';
                        final dispEmoji = item['correctedEmoji'] as String?
                            ?? item['emoji'] as String? ?? '🍎';

                        return GestureDetector(
                          onTap: () => _selectMode
                              ? _toggleSelect(i) : _openDetail(item),
                          onLongPress: () => setState(() {
                            _selectMode = true; _selected.add(i);
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSel
                                  ? const Color(0xFFB7F5DC) : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: isSel
                                  ? Border.all(color: const Color(0xFF00A86B), width: 2)
                                  : Border.all(
                                      color: fb == 'correct'
                                          ? const Color(0xFF00A86B).withValues(alpha: 0.3)
                                          : fb == 'incorrect'
                                              ? const Color(0xFFFF6B35).withValues(alpha: 0.3)
                                              : Colors.transparent),
                              boxShadow: [BoxShadow(
                                  color: const Color(0xFF00A86B).withValues(alpha: 0.07),
                                  blurRadius: 8, offset: const Offset(0, 2))],
                            ),
                            child: Row(children: [
                              // Checkbox atau foto
                              if (_selectMode)
                                Icon(isSel
                                    ? Icons.check_circle
                                    : Icons.radio_button_unchecked,
                                    color: isSel
                                        ? const Color(0xFF00A86B) : Colors.grey,
                                    size: 30)
                              else
                                Stack(children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: hasFile
                                        ? Image.file(File(path),
                                            width: 58, height: 58,
                                            fit: BoxFit.cover)
                                        : Container(
                                            width: 58, height: 58,
                                            color: const Color(0xFFE8F5E9),
                                            child: Center(child: Text(dispEmoji,
                                                style: const TextStyle(fontSize: 26)))),
                                  ),
                                  // Indikator warna pojok kiri atas foto
                                  if (fb != null)
                                    Positioned(top: 0, left: 0,
                                      child: Container(
                                        width: 16, height: 16,
                                        decoration: BoxDecoration(
                                          color: fb == 'correct'
                                              ? const Color(0xFF00A86B)
                                              : const Color(0xFFFF6B35),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.white, width: 1.5),
                                        ),
                                        child: Icon(
                                          fb == 'correct'
                                              ? Icons.check : Icons.edit,
                                          color: Colors.white, size: 9),
                                      ),
                                    ),
                                ]),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('$dispEmoji $dispName',
                                        style: const TextStyle(
                                            fontSize: 14, fontWeight: FontWeight.bold,
                                            color: Color(0xFF1A1A2E))),
                                    const SizedBox(height: 4),
                                    Row(children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                            color: const Color(0xFFE8F5E9),
                                            borderRadius: BorderRadius.circular(20)),
                                        child: Text(
                                          '${item['keyakinan'] ?? '-'}%',
                                          style: const TextStyle(
                                              fontSize: 10,
                                              color: Color(0xFF00A86B),
                                              fontWeight: FontWeight.w600)),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(_formatTime(item['timestamp'] ?? ''),
                                          style: TextStyle(
                                              fontSize: 10, color: Colors.grey[500])),
                                    ]),
                                    const SizedBox(height: 5),
                                    // Badge validasi
                                    _feedbackBadge(item),
                                  ],
                                ),
                              ),
                              if (!_selectMode)
                                const Icon(Icons.chevron_right,
                                    color: Colors.grey, size: 18),
                            ]),
                          ),
                        );
                      }),
            ),
    );
  }
}