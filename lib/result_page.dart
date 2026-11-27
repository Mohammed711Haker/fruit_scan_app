import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ResultPage extends StatefulWidget {
  final String imagePath;
  final String namaBuah;
  final String keyakinan;
  final Map<String, dynamic>? gizi;
  final bool fromHistory;
  final String? existingFeedback;
  final String? correctedLabel;

  const ResultPage({
    super.key,
    required this.imagePath,
    required this.namaBuah,
    required this.keyakinan,
    required this.gizi,
    this.fromHistory = false,
    this.existingFeedback,
    this.correctedLabel,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  String? _feedback;      // 'correct' | 'incorrect' | null
  String? _corrected;     // nama buah koreksi
  bool _validated = false;

  static const _allFruits = [
    'Pisang', 'Mangga', 'Pepaya', 'Nanas', 'Kelapa',
    'Jambu Biji', 'Salak', 'Rambutan', 'Apel', 'Alpukat',
    'Kiwi', 'Persik', 'Jeruk', 'Lemon', 'Manggis',
    'Stroberi', 'Anggur', 'Kurma', 'Buah Naga', 'Semangka',
  ];
  static const _emojiMap = {
    'Pisang':'🍌','Mangga':'🥭','Pepaya':'🧡','Nanas':'🍍','Kelapa':'🥥',
    'Jambu Biji':'🍈','Salak':'🐍','Rambutan':'🔴','Apel':'🍎','Alpukat':'🥑',
    'Kiwi':'🥝','Persik':'🍑','Jeruk':'🍊','Lemon':'🍋','Manggis':'🟣',
    'Stroberi':'🍓','Anggur':'🍇','Kurma':'🟤','Buah Naga':'🐉','Semangka':'🍉',
  };

  @override
  void initState() {
    super.initState();
    _feedback  = widget.existingFeedback;
    _corrected = widget.correctedLabel;
    _validated = widget.existingFeedback != null;
  }

  // ─── nama & emoji yang ditampilkan (pakai koreksi jika ada) ───
  String get _displayName => _corrected ?? widget.namaBuah;
  String get _displayEmoji => _emojiMap[_displayName] ?? (widget.gizi?['emoji'] ?? '🍎');

  Future<void> _saveFeedback(bool correct, String? corr) async {
    final prefs = await SharedPreferences.getInstance();
    final phone = prefs.getString('current_user_phone') ?? '';
    final hist  = prefs.getStringList('scan_history_$phone') ?? [];
    if (hist.isEmpty) return;

    // Update entri paling baru
    final entry = json.decode(hist[0]) as Map<String, dynamic>;
    entry['feedback']       = correct ? 'correct' : 'incorrect';
    entry['correctedLabel'] = corr;
    entry['correctedEmoji'] = corr != null ? _emojiMap[corr] : null;
    hist[0] = json.encode(entry);
    await prefs.setStringList('scan_history_$phone', hist);
  }

  Future<void> _onBenar() async {
    await _saveFeedback(true, null);
    setState(() { _feedback = 'correct'; _validated = true; });
    _showThanks(true, null);
  }

  Future<void> _onKurangTepat() async {
    // Tampilkan pilihan 19 buah lain
    final others = _allFruits.where((f) => f != widget.namaBuah).toList();
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _FruitPickerSheet(fruits: others, emojiMap: _emojiMap),
    );
    if (picked == null || !mounted) return;
    await _saveFeedback(false, picked);
    setState(() {
      _feedback  = 'incorrect';
      _corrected = picked;
      _validated = true;
    });
    if (!mounted) return;
    _showThanks(false, picked);
  }

  void _showThanks(bool correct, String? corr) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _ThanksDialog(
        correct: correct,
        correctedLabel: corr,
        emojiMap: _emojiMap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final emoji    = _displayEmoji;
    final nama     = _displayName;
    final kategori = widget.gizi?['kategori'] ?? '-';
    final kalori   = widget.gizi?['kalori']   ?? '-';
    final karbo    = widget.gizi?['karbohidrat'] ?? '-';
    final protein  = widget.gizi?['protein']  ?? '-';
    final lemak    = widget.gizi?['lemak']    ?? '-';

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

          // Foto buah
          Stack(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.file(File(widget.imagePath),
                  height: 200, width: double.infinity,
                  fit: BoxFit.cover),
            ),
            // Badge validasi di atas foto
            if (_validated)
              Positioned(top: 10, right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _feedback == 'correct'
                        ? const Color(0xFF00A86B)
                        : const Color(0xFFFF6B35),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 6)],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(_feedback == 'correct'
                        ? Icons.check_circle : Icons.edit,
                        color: Colors.white, size: 14),
                    const SizedBox(width: 4),
                    Text(_feedback == 'correct' ? 'Terverifikasi' : 'Dikoreksi',
                        style: const TextStyle(color: Colors.white,
                            fontSize: 11, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 14),

          // Nama buah
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: const Color(0xFF00A86B).withValues(alpha: 0.08),
                  blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Column(children: [
              // Jika ada koreksi, tampilkan badge "Dikoreksi dari X"
              if (_corrected != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFF6B35)),
                  ),
                  child: Text(
                    'AI memprediksi: ${_emojiMap[widget.namaBuah] ?? ''} ${widget.namaBuah}',
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFFE65100)),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text('$emoji $nama', style: const TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A2E))),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 5),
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
                Text('Keyakinan AI: ${widget.keyakinan}%',
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
              ]),
            ]),
          ),
          const SizedBox(height: 12),

          // Ringkasan gizi
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                  colors: [Color(0xFF00A86B), Color(0xFF004D40)]),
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
          const SizedBox(height: 14),

          // ─── SEKSI VALIDASI ───
          if (!widget.fromHistory) ...[
            _buildValidasiSection(),
            const SizedBox(height: 14),
          ] else if (_validated) ...[
            _buildFeedbackResult(),
            const SizedBox(height: 14),
          ],

          // Tombol detail
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showDetail(context),
              icon: const Icon(Icons.expand_more),
              label: const Text('Lihat Info Lengkap',
                  style: TextStyle(fontSize: 15,
                      fontWeight: FontWeight.bold)),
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

  Widget _buildValidasiSection() {
    if (_validated) return _buildFeedbackResult();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF00A86B).withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(
            color: const Color(0xFF00A86B).withValues(alpha: 0.08),
            blurRadius: 10)],
      ),
      child: Column(children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFE8F5E9), shape: BoxShape.circle),
            child: const Icon(Icons.help_outline,
                color: Color(0xFF00A86B), size: 20)),
          const SizedBox(width: 10),
          const Expanded(child: Text('Apakah hasil deteksi ini sudah benar?',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1A2E)))),
        ]),
        const SizedBox(height: 6),
        const Text(
          'Bantu kami meningkatkan akurasi dengan memberikan validasi.',
          style: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _onBenar,
              icon: const Icon(Icons.check_circle_outline, size: 18),
              label: const Text('Sudah Benar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A86B),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _onKurangTepat,
              icon: const Icon(Icons.edit_outlined, size: 18),
              label: const Text('Kurang Tepat'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFFF6B35),
                side: const BorderSide(color: Color(0xFFFF6B35)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ]),
      ]),
    );
  }

  Widget _buildFeedbackResult() {
    final isCorrect = _feedback == 'correct';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCorrect
            ? const Color(0xFFE8F5E9)
            : const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCorrect
              ? const Color(0xFF00A86B)
              : const Color(0xFFFF6B35),
        ),
      ),
      child: Row(children: [
        Icon(isCorrect ? Icons.verified : Icons.info_outline,
            color: isCorrect ? const Color(0xFF00A86B) : const Color(0xFFFF6B35),
            size: 22),
        const SizedBox(width: 10),
        Expanded(child: Text(
          isCorrect
              ? 'Kamu memvalidasi: hasil ini sudah benar ✓'
              : 'Kamu mengoreksi: ini adalah $_corrected ${_emojiMap[_corrected] ?? ''}',
          style: TextStyle(
              fontSize: 13, fontWeight: FontWeight.w600,
              color: isCorrect ? const Color(0xFF2E7D32) : const Color(0xFFE65100)),
        )),
      ]),
    );
  }

  Widget _statBox(String label, String value) {
    return Column(children: [
      Text(value, style: const TextStyle(color: Colors.white,
          fontSize: 14, fontWeight: FontWeight.bold)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ]);
  }

  void _showDetail(BuildContext context) {
    final serat   = widget.gizi?['serat']       ?? '-';
    final vitamin = widget.gizi?['vitamin']     ?? '-';
    final mineral = widget.gizi?['mineral']     ?? '-';
    final manfaat = (widget.gizi?['manfaat']    as List?)?.cast<String>() ?? ['-'];
    final waktu   = widget.gizi?['waktu_makan'] ?? '-';
    final olahan  = (widget.gizi?['olahan']     as List?)?.cast<String>() ?? ['-'];
    final cocok   = (widget.gizi?['cocok_untuk'] as List?)?.cast<String>() ?? ['-'];
    final simpan  = widget.gizi?['cara_simpan'] ?? '-';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85, minChildSize: 0.5, maxChildSize: 0.95,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: Color(0xFFF0FFF4),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4,
                decoration: BoxDecoration(color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 12),
            const Text('Info Lengkap', style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: ListView(controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  children: [
                _dCard('📊 Gizi Lengkap / 100g', [
                  _dRow('Serat', serat), _dRow('Vitamin', vitamin),
                  _dRow('Mineral', mineral),
                ]),
                _dCard('💚 Manfaat Kesehatan',
                    manfaat.map((m) => _bullet(m)).toList()),
                _dCard('⏰ Waktu Terbaik Makan', [Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(waktu, style: const TextStyle(
                        fontSize: 13, height: 1.6)))]),
                _dCard('🍳 Saran Olahan Sehat',
                    olahan.map((o) => _bullet(o)).toList()),
                _dCard('👥 Cocok untuk Siapa',
                    cocok.map((c) => _bullet(c)).toList()),
                _dCard('🧊 Cara Menyimpan', [Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(simpan, style: const TextStyle(
                        fontSize: 13, height: 1.6)))]),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _dCard(String title, List<Widget> children) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: const Color(0xFF00A86B).withValues(alpha: 0.06),
            blurRadius: 8)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(
          fontSize: 14, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      ...children,
    ]),
  );

  Widget _dRow(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Text(l, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      const Spacer(),
      Text(v, style: const TextStyle(
          fontSize: 13, fontWeight: FontWeight.w600)),
    ]),
  );

  Widget _bullet(String t) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('• ', style: TextStyle(
          color: Color(0xFF00A86B), fontWeight: FontWeight.bold)),
      Expanded(child: Text(t, style: const TextStyle(
          fontSize: 13, height: 1.5))),
    ]),
  );
}

// ─── Bottom sheet pilih buah koreksi ───
class _FruitPickerSheet extends StatelessWidget {
  final List<String> fruits;
  final Map<String, String> emojiMap;
  const _FruitPickerSheet({required this.fruits, required this.emojiMap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF0FFF4),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4,
            decoration: BoxDecoration(color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 14),
        const Text('Pilih Buah yang Benar',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Buah apa yang sebenarnya ada di foto?',
            style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 16),
        SizedBox(
          height: 300,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3, childAspectRatio: 1.6,
                crossAxisSpacing: 8, mainAxisSpacing: 8),
            itemCount: fruits.length,
            itemBuilder: (_, i) {
              final f = fruits[i];
              return GestureDetector(
                onTap: () => Navigator.pop(context, f),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [BoxShadow(
                        color: const Color(0xFF00A86B).withValues(alpha: 0.08),
                        blurRadius: 6)],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(emojiMap[f] ?? '🍎',
                          style: const TextStyle(fontSize: 24)),
                      const SizedBox(height: 2),
                      Text(f, style: const TextStyle(
                          fontSize: 11, fontWeight: FontWeight.w500),
                          textAlign: TextAlign.center),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

// ─── Dialog ucapan terima kasih ───
class _ThanksDialog extends StatelessWidget {
  final bool correct;
  final String? correctedLabel;
  final Map<String, String> emojiMap;
  const _ThanksDialog({required this.correct, this.correctedLabel,
      required this.emojiMap});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: correct
                  ? const Color(0xFFE8F5E9)
                  : const Color(0xFFFFF3E0),
              shape: BoxShape.circle,
            ),
            child: Text(correct ? '🎉' : '✏️',
                style: const TextStyle(fontSize: 40)),
          ),
          const SizedBox(height: 16),
          const Text('Terima Kasih!', style: TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A2E))),
          const SizedBox(height: 8),
          Text(
            correct
                ? 'Terima kasih atas validasimu!\nFeedback ini membantu meningkatkan akurasi sistem kami.'
                : 'Terima kasih atas koreksinya!\nFoto ini sekarang dikenali sebagai '
                  '${emojiMap[correctedLabel] ?? ''} $correctedLabel.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, height: 1.6, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00A86B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Oke, Mengerti!',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ]),
      ),
    );
  }
}