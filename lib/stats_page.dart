import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});
  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage>
    with SingleTickerProviderStateMixin {
  int _total       = 0;
  int _correct     = 0;
  int _incorrect   = 0;
  int _unvalidated = 0;
  bool _isLoading  = true;
  Map<String, int> _fruitFreq = {};

  late AnimationController _animCtrl;
  late Animation<double>    _anim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        duration: const Duration(milliseconds: 1200), vsync: this);
    _anim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _load();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final prefs   = await SharedPreferences.getInstance();
    final phone   = prefs.getString('current_user_phone') ?? '';
    final raw     = prefs.getStringList('scan_history_$phone') ?? [];
    final history = raw.map((e) =>
        json.decode(e) as Map<String, dynamic>).toList();

    int correct = 0, incorrect = 0, unvalidated = 0;
    final Map<String, int> freq = {};

    for (final item in history) {
      final fb   = item['feedback'] as String?;
      final nama = item['correctedLabel'] as String?
          ?? item['nama'] as String? ?? '-';

      if (fb == 'correct')        correct++;
      else if (fb == 'incorrect') incorrect++;
      else                        unvalidated++;

      freq[nama] = (freq[nama] ?? 0) + 1;
    }

    final sorted = Map.fromEntries(
        freq.entries.toList()..sort((a, b) => b.value.compareTo(a.value)));

    if (!mounted) return;
    setState(() {
      _total       = history.length;
      _correct     = correct;
      _incorrect   = incorrect;
      _unvalidated = unvalidated;
      _fruitFreq   = sorted;
      _isLoading   = false;
    });
    _animCtrl.forward(from: 0);
  }

  double get _trustPercent {
    final v = _correct + _incorrect;
    if (v == 0) return 0;
    return (_correct / v) * 100;
  }

  bool get _hasValidated => (_correct + _incorrect) > 0;

  Color _trustColor(double p) {
    if (p >= 80) return const Color(0xFF00A86B);
    if (p >= 60) return const Color(0xFFF9A825);
    return const Color(0xFFE53935);
  }

  String _trustLabel(double p) {
    if (!_hasValidated) return 'Belum ada data';
    if (p >= 80) return 'Sangat Baik';
    if (p >= 60) return 'Cukup';
    return 'Perlu Peningkatan';
  }

  static const _emojiMap = {
    'Pisang':'🍌','Mangga':'🥭','Pepaya':'🧡','Nanas':'🍍',
    'Kelapa':'🥥','Jambu Biji':'🍈','Salak':'🐍','Rambutan':'🔴',
    'Apel':'🍎','Alpukat':'🥑','Kiwi':'🥝','Persik':'🍑',
    'Jeruk':'🍊','Lemon':'🍋','Manggis':'🟣','Stroberi':'🍓',
    'Anggur':'🍇','Kurma':'🟤','Buah Naga':'🐉','Semangka':'🍉',
  };

  @override
  Widget build(BuildContext context) {
    final trust  = _trustPercent;
    final tColor = _trustColor(trust);
    final tLabel = _trustLabel(trust);
    final top5   = _fruitFreq.entries.take(5).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      appBar: AppBar(
        title: const Text('Statistik Scan'),
        backgroundColor: const Color(0xFF00A86B),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(
              color: Color(0xFF00A86B)))
          : RefreshIndicator(
              onRefresh: _load,
              color: const Color(0xFF00A86B),
              child: _total == 0 ? _empty() : _content(trust, tColor, tLabel, top5),
            ),
    );
  }

  Widget _empty() => ListView(children: [
    SizedBox(
      height: MediaQuery.of(context).size.height * 0.75,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
              color: Color(0xFFE8F5E9), shape: BoxShape.circle),
          child: const Icon(Icons.bar_chart, size: 56,
              color: Color(0xFF00A86B)),
        ),
        const SizedBox(height: 16),
        const Text('Belum ada data statistik',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        const Text('Scan buah dan lakukan validasi\nuntuk melihat statistik di sini',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey)),
      ]),
    ),
  ]);

  Widget _content(double trust, Color tColor, String tLabel,
      List<MapEntry<String, int>> top5) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        // ── Gauge kepercayaan AI ──
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF00A86B), Color(0xFF004D40)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(children: [
            const Text('Kepercayaan terhadap AI',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 16),
            AnimatedBuilder(
              animation: _anim,
              builder: (_, __) => CustomPaint(
                size: const Size(150, 150),
                painter: _GaugePainter(
                  value: _hasValidated ? (trust / 100) * _anim.value : 0,
                  color: tColor,
                  hasData: _hasValidated,
                ),
                child: SizedBox(
                  width: 150, height: 150,
                  child: Center(child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _hasValidated
                            ? '${(trust * _anim.value).toStringAsFixed(1)}%'
                            : '-',
                        style: TextStyle(fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: _hasValidated ? tColor : Colors.white38),
                      ),
                      Text(tLabel, style: TextStyle(fontSize: 12,
                          color: _hasValidated ? tColor : Colors.white38,
                          fontWeight: FontWeight.w600)),
                    ],
                  )),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              !_hasValidated
                  ? 'Validasi hasil scan untuk menghitung kepercayaan AI'
                  : _correct + _incorrect == 1
                      ? 'Berdasarkan 1 validasi'
                      : 'Berdasarkan ${_correct + _incorrect} validasi',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ]),
        ),
        const SizedBox(height: 14),

        // ── 4 kartu ringkasan — FIX overflow ──
        Row(children: [
          Expanded(child: _statCard('Total Scan', '$_total',
              Icons.qr_code_scanner,
              const Color(0xFF1565C0), const Color(0xFFE3F2FD))),
          const SizedBox(width: 10),
          Expanded(child: _statCard('Benar', '$_correct',
              Icons.check_circle,
              const Color(0xFF00A86B), const Color(0xFFE8F5E9))),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _statCard('Salah', '$_incorrect',
              Icons.cancel,
              const Color(0xFFE53935), const Color(0xFFFFEBEE))),
          const SizedBox(width: 10),
          Expanded(child: _statCard('Belum\nDivalidasi', '$_unvalidated',
              Icons.help_outline,
              const Color(0xFF757575), const Color(0xFFF5F5F5))),
        ]),
        const SizedBox(height: 14),

        // ── Progress bar distribusi ──
        if (_total > 0) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: const Color(0xFF00A86B).withValues(alpha: 0.07),
                  blurRadius: 8)],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              const Text('Distribusi Validasi',
                  style: TextStyle(fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E))),
              const SizedBox(height: 12),
              _progressBar('✅ Benar', _correct, _total,
                  const Color(0xFF00A86B)),
              const SizedBox(height: 8),
              _progressBar('❌ Salah', _incorrect, _total,
                  const Color(0xFFE53935)),
              const SizedBox(height: 8),
              _progressBar('⏳ Belum', _unvalidated, _total,
                  const Color(0xFF9E9E9E)),
            ]),
          ),
          const SizedBox(height: 14),
        ],

        // ── Top 5 buah ──
        if (top5.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(
                  color: const Color(0xFF00A86B).withValues(alpha: 0.07),
                  blurRadius: 8)],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              const Text('Buah Paling Sering Discan',
                  style: TextStyle(fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A2E))),
              const SizedBox(height: 12),
              ...top5.asMap().entries.map((e) {
                final rank  = e.key + 1;
                final nama  = e.value.key;
                final count = e.value.value;
                final pct   = _total > 0
                    ? (count / _total * 100).toStringAsFixed(0) : '0';
                final emoji = _emojiMap[nama] ?? '🍎';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(children: [
                    Container(
                      width: 26, height: 26,
                      decoration: BoxDecoration(
                        color: rank == 1
                            ? const Color(0xFFFFD700).withValues(alpha: 0.2)
                            : const Color(0xFFE8F5E9),
                        shape: BoxShape.circle,
                      ),
                      child: Center(child: Text('$rank',
                          style: TextStyle(fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: rank == 1
                                  ? const Color(0xFFB8860B)
                                  : const Color(0xFF00A86B)))),
                    ),
                    const SizedBox(width: 8),
                    Text(emoji, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 6),
                    Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(nama, style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 3),
                      AnimatedBuilder(
                        animation: _anim,
                        builder: (_, __) => ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: (count / _total) * _anim.value,
                            minHeight: 6,
                            backgroundColor: const Color(0xFFE8F5E9),
                            valueColor: const AlwaysStoppedAnimation(
                                Color(0xFF00A86B)),
                          ),
                        ),
                      ),
                    ])),
                    const SizedBox(width: 8),
                    Text('$count\n$pct%',
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                            fontSize: 10, color: Colors.grey)),
                  ]),
                );
              }),
            ]),
          ),
          const SizedBox(height: 14),
        ],

        // ── Info bawah ──
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F5E9),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(children: [
            Icon(Icons.info_outline, color: Color(0xFF00A86B), size: 18),
            SizedBox(width: 10),
            Expanded(child: Text(
              'Statistik dihitung dari riwayat scanmu. '
              'Jika riwayat dihapus, statistik otomatis berubah.',
              style: TextStyle(fontSize: 12, color: Color(0xFF2E7D32),
                  height: 1.5),
            )),
          ]),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  // ── FIX: Gunakan Row+Column bukan GridView ──
  Widget _statCard(String label, String value, IconData icon,
      Color iconColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: iconColor.withValues(alpha: 0.1),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _anim,
              builder: (_, __) {
                final n = int.tryParse(value) ?? 0;
                return Text(
                  '${(n * _anim.value).round()}',
                  style: TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold,
                      color: iconColor),
                );
              },
            ),
            Text(label, style: const TextStyle(
                fontSize: 11, color: Colors.grey, height: 1.3)),
          ],
        )),
      ]),
    );
  }

  Widget _progressBar(String label, int val, int total, Color color) {
    final ratio = total > 0 ? val / total : 0.0;
    final pct   = (ratio * 100).toStringAsFixed(1);
    return Row(children: [
      SizedBox(width: 70,
          child: Text(label, style: const TextStyle(
              fontSize: 12, color: Colors.grey))),
      Expanded(
        child: AnimatedBuilder(
          animation: _anim,
          builder: (_, __) => ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio * _anim.value,
              minHeight: 10,
              backgroundColor: const Color(0xFFF5F5F5),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ),
      ),
      const SizedBox(width: 8),
      SizedBox(width: 60,
          child: Text('$val ($pct%)',
              style: const TextStyle(fontSize: 10, color: Colors.grey),
              textAlign: TextAlign.right)),
    ]);
  }
}

// ── Custom gauge painter ──
class _GaugePainter extends CustomPainter {
  final double value;
  final Color color;
  final bool hasData;
  _GaugePainter({required this.value, required this.color,
      required this.hasData});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r  = min(cx, cy) - 12;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);
    final trackPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -pi * 0.75, pi * 1.5, false, trackPaint);
    if (hasData && value > 0) {
      canvas.drawArc(rect, -pi * 0.75, pi * 1.5 * value, false,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 14
            ..strokeCap = StrokeCap.round);
    }
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) =>
      old.value != value || old.color != color;
}