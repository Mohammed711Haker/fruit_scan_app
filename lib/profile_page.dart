import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';
import 'about_page.dart';
import 'faq_page.dart';
import 'privacy_page.dart';
import 'terms_page.dart';
import 'stats_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _nama      = '';
  String _phone     = '';
  String _joined    = '';
  String _photoPath = '';
  int    _totalScan = 0;
  int    _correct   = 0;
  int    _incorrect = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs   = await SharedPreferences.getInstance();
    final phone   = prefs.getString('current_user_phone') ?? '';
    final history = prefs.getStringList('scan_history_$phone') ?? [];

    int correct = 0, incorrect = 0;
    for (final raw in history) {
      try {
        final item = Map<String, dynamic>.from(
            jsonDecode(raw) as Map);
        final fb = item['feedback'] as String?;
        if (fb == 'correct')   correct++;
        if (fb == 'incorrect') incorrect++;
      } catch (_) {}
    }

    String joined = '-';
    final raw = prefs.getString('user_joined_$phone') ?? '';
    if (raw.isNotEmpty) {
      try {
        final dt = DateTime.parse(raw).toLocal();
        joined = '${dt.day}/${dt.month}/${dt.year}';
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() {
      _nama      = prefs.getString('user_name_$phone') ?? 'Pengguna';
      _phone     = phone;
      _joined    = joined;
      _totalScan = history.length;
      _correct   = correct;
      _incorrect = incorrect;
      _photoPath = prefs.getString('profile_photo_$phone') ?? '';
    });
  }

  // ── Hitung kepercayaan AI ──
  String get _trustLabel {
    final validated = _correct + _incorrect;
    if (validated == 0) return '-';
    final pct = (_correct / validated) * 100;
    if (pct >= 80) return '${pct.toStringAsFixed(0)}% 🟢';
    if (pct >= 60) return '${pct.toStringAsFixed(0)}% 🟡';
    return '${pct.toStringAsFixed(0)}% 🔴';
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final src = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          const Text('Pilih Foto Profil',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ListTile(
            leading: Container(padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9), shape: BoxShape.circle),
                child: const Icon(Icons.camera_alt,
                    color: Color(0xFF00A86B))),
            title: const Text('Ambil Foto'),
            onTap: () => Navigator.pop(context, ImageSource.camera),
          ),
          ListTile(
            leading: Container(padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: const Color(0xFFE8F5E9), shape: BoxShape.circle),
                child: const Icon(Icons.photo_library,
                    color: Color(0xFF00A86B))),
            title: const Text('Pilih dari Galeri'),
            onTap: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ]),
      ),
    );
    if (src == null) return;
    final picked = await picker.pickImage(source: src, imageQuality: 80);
    if (picked == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_photo_$_phone', picked.path);
    if (!mounted) return;
    setState(() => _photoPath = picked.path);
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Keluar dari Akun?'),
        content: const Text('Kamu akan keluar dari FruitScan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', false);
    await prefs.remove('current_user_phone');
    await prefs.remove('current_user_name');
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
  }

  void _showFruitList() {
    final fruits = [
      '🍌 Pisang','🥭 Mangga','🧡 Pepaya','🍍 Nanas','🥥 Kelapa',
      '🍈 Jambu Biji','🐍 Salak','🔴 Rambutan','🍎 Apel','🥑 Alpukat',
      '🥝 Kiwi','🍑 Persik','🍊 Jeruk','🍋 Lemon','🟣 Manggis',
      '🍓 Stroberi','🍇 Anggur','🟤 Kurma','🐉 Buah Naga','🍉 Semangka',
    ];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6, maxChildSize: 0.85, minChildSize: 0.4,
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
            const Text('20 Buah yang Didukung',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: GridView.builder(
                controller: ctrl,
                padding: const EdgeInsets.all(16),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, childAspectRatio: 3.5,
                  crossAxisSpacing: 10, mainAxisSpacing: 10,
                ),
                itemCount: fruits.length,
                itemBuilder: (_, i) => Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [BoxShadow(
                        color: const Color(0xFF00A86B).withValues(alpha: 0.08),
                        blurRadius: 6)],
                  ),
                  child: Text(fruits[i], style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500)),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  void _showVersionInfo() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('Informasi Versi'),
        content: Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start, children: [
          _vRow('Versi Aplikasi', 'v1.0.0'),
          _vRow('Build', '2025.06'),
          _vRow('Platform', 'Android'),
          _vRow('Model AI', 'MobileNetV2 + Transfer Learning'),
          _vRow('Akurasi Model', '86.73%'),
          _vRow('Jumlah Kelas', '20 jenis buah'),
        ]),
        actions: [TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'))],
      ),
    );
  }

  Widget _vRow(String l, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
      Text(l, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      Text(v, style: const TextStyle(
          fontWeight: FontWeight.w600, fontSize: 13)),
    ]),
  );

  String _levelLabel() {
    if (_totalScan == 0)  return 'Baru';
    if (_totalScan < 10)  return 'Pemula';
    if (_totalScan < 50)  return 'Aktif';
    return 'Expert 🏆';
  }

  Color _levelColor() {
    if (_totalScan < 10)  return const Color(0xFF78909C);
    if (_totalScan < 50)  return const Color(0xFF00A86B);
    return const Color(0xFFFF6B35);
  }

  @override
  Widget build(BuildContext context) {
    final initial    = _nama.isNotEmpty ? _nama[0].toUpperCase() : '?';
    final photoExists =
        _photoPath.isNotEmpty && File(_photoPath).existsSync();

    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: const Color(0xFF00A86B),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        color: const Color(0xFF00A86B),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(children: [

            // ── Header ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                  vertical: 28, horizontal: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF00A86B), Color(0xFF004D40)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(children: [
                Stack(alignment: Alignment.bottomRight, children: [
                  Container(
                    width: 88, height: 88,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                    child: ClipOval(
                      child: photoExists
                          ? Image.file(File(_photoPath), fit: BoxFit.cover)
                          : Center(child: Text(initial,
                              style: const TextStyle(fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white))),
                    ),
                  ),
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: Container(
                      width: 28, height: 28,
                      decoration: const BoxDecoration(
                          color: Color(0xFFFF6B35),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.camera_alt,
                          color: Colors.white, size: 16),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                Text(_nama, style: const TextStyle(fontSize: 20,
                    fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 4),
                Text(_phone, style: const TextStyle(
                    fontSize: 13, color: Colors.white70)),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: _levelColor().withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white30),
                  ),
                  child: Text(_levelLabel(), style: const TextStyle(
                      fontSize: 12, color: Colors.white,
                      fontWeight: FontWeight.w600)),
                ),
              ]),
            ),

            // ── Stats mini ──
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [BoxShadow(
                      color: const Color(0xFF00A86B).withValues(alpha: 0.08),
                      blurRadius: 10, offset: const Offset(0, 3))],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statBox('🔍', '$_totalScan', 'Total Scan', null),
                    Container(height: 40, width: 1,
                        color: const Color(0xFFE0E0E0)),
                    _statBox('🍎', '20', 'Jenis Buah', _showFruitList),
                    Container(height: 40, width: 1,
                        color: const Color(0xFFE0E0E0)),
                    _statBox('📅', _joined, 'Bergabung', null),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(children: [

                // ── Akun ──
                _section('Akun', [
                  _item(Icons.person_outline, 'Nama Lengkap', _nama),
                  _item(Icons.phone_outlined, 'Nomor HP', _phone),
                ]),
                const SizedBox(height: 12),

                // ── Statistik ──
                _section('Statistik & AI', [
                  _itemNav(Icons.bar_chart, 'Statistik Scan',
                      () async {
                        await Navigator.push(context,
                            MaterialPageRoute(
                                builder: (_) => const StatsPage()));
                        _load(); // refresh setelah kembali
                      },
                      trailing: Text('$_totalScan scan',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey[600]))),
                  _itemNav(Icons.verified_outlined, 'Kepercayaan AI',
                      () async {
                        await Navigator.push(context,
                            MaterialPageRoute(
                                builder: (_) => const StatsPage()));
                        _load();
                      },
                      trailing: Text(_trustLabel,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600))),
                ]),
                const SizedBox(height: 12),

                // ── Aplikasi ──
                _section('Aplikasi', [
                  _itemTap(Icons.info_outline, 'Versi Aplikasi', 'v1.0.0',
                      _showVersionInfo),
                  _itemTap(Icons.eco_outlined, 'Buah yang Didukung',
                      '20 jenis', _showFruitList),
                ]),
                const SizedBox(height: 12),

                // ── Bantuan ──
                _section('Bantuan & Info', [
                  _itemNav(Icons.help_outline, 'Bantuan & FAQ',
                      () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => const FaqPage()))),
                  _itemNav(Icons.privacy_tip_outlined, 'Kebijakan Privasi',
                      () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => const PrivacyPage()))),
                  _itemNav(Icons.description_outlined, 'Syarat & Ketentuan',
                      () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => const TermsPage()))),
                  _itemNav(Icons.info_outline, 'Tentang Aplikasi',
                      () => Navigator.push(context, MaterialPageRoute(
                          builder: (_) => const AboutPage()))),
                ]),
                const SizedBox(height: 16),

                // ── Logout ──
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Keluar dari Akun',
                        style: TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[400],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _statBox(String emoji, String val, String label,
      VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(val, style: const TextStyle(fontSize: 14,
            fontWeight: FontWeight.bold, color: Color(0xFF1A1A2E))),
        Text(label,
            style: const TextStyle(fontSize: 10, color: Colors.grey)),
        if (onTap != null)
          const Text('ketuk ›',
              style: TextStyle(fontSize: 9, color: Color(0xFF00A86B))),
      ]),
    );
  }

  Widget _section(String title, List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: const Color(0xFF00A86B).withValues(alpha: 0.06),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(title, style: const TextStyle(
              fontSize: 11, fontWeight: FontWeight.bold,
              color: Color(0xFF00A86B), letterSpacing: 0.5)),
        ),
        ...items,
      ]),
    );
  }

  Widget _item(IconData icon, String label, String val) =>
      _buildItem(icon, label,
          trailing: Text(val, style: TextStyle(
              fontSize: 13, color: Colors.grey[600])));

  Widget _itemTap(IconData icon, String label, String val,
      VoidCallback onTap) =>
      _buildItem(icon, label,
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(val, style: TextStyle(
                fontSize: 13, color: Colors.grey[600])),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right,
                color: Colors.grey, size: 18),
          ]), onTap: onTap);

  Widget _itemNav(IconData icon, String label, VoidCallback onTap,
      {Widget? trailing}) =>
      _buildItem(icon, label,
          trailing: trailing ??
              const Icon(Icons.chevron_right,
                  color: Colors.grey, size: 18),
          onTap: onTap);

  Widget _buildItem(IconData icon, String label,
      {Widget? trailing, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 13),
        decoration: const BoxDecoration(
            border: Border(
                top: BorderSide(color: Color(0xFFF5F5F5)))),
        child: Row(children: [
          Icon(icon, color: const Color(0xFF00A86B), size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(label, style: const TextStyle(
              fontSize: 13, color: Color(0xFF1A1A2E)))),
          if (trailing != null) trailing,
        ]),
      ),
    );
  }
}