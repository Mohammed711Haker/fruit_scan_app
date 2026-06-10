import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_page.dart';
 
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
 
class _ProfilePageState extends State<ProfilePage> {
  String _nama     = '';
  String _username = '';
  int    _totalScan = 0;
 
  @override
  void initState() {
    super.initState();
    _loadProfile();
  }
 
  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList('scan_history') ?? [];
    setState(() {
      _nama     = prefs.getString('user_name')     ?? 'Pengguna';
      _username = prefs.getString('user_username') ?? '-';
      _totalScan = history.length;
    });
  }
 
  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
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
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', false);
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const AuthPage()),
          (_) => false);
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FFF4),
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: const Color(0xFF00A86B),
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Column(children: [
 
          // Header profil
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF00A86B), Color(0xFF007A4D)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  _nama.isNotEmpty ? _nama[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 40,
                      fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              Text(_nama, style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold,
                  color: Colors.white)),
              const SizedBox(height: 4),
              Text('@$_username', style: const TextStyle(
                  fontSize: 13, color: Colors.white70)),
            ]),
          ),
 
          // Statistik
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.08),
                    blurRadius: 10, offset: const Offset(0, 3))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem('🔍', '$_totalScan', 'Total Scan'),
                  _divider(),
                  _statItem('🍎', '20', 'Jenis Buah'),
                  _divider(),
                  _statItem('🏆', _totalScan > 10 ? 'Aktif' : 'Pemula', 'Status'),
                ],
              ),
            ),
          ),
 
          // Menu
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(children: [
              _menuSection('Akun', [
                _menuItem(Icons.person_outline, 'Nama Lengkap', _nama),
                _menuItem(Icons.alternate_email, 'Username', '@$_username'),
              ]),
              const SizedBox(height: 12),
              _menuSection('Aplikasi', [
                _menuItem(Icons.info_outline, 'Versi Aplikasi', 'v1.0.0'),
                _menuItem(Icons.eco_outlined, 'Total Buah Didukung', '20 jenis'),
                _menuItem(Icons.psychology_outlined, 'Model AI',
                    'MobileNetV2 + Transfer Learning'),
              ]),
              const SizedBox(height: 16),
 
              // Tombol Logout
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _logout,
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar dari Akun',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red[400],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ]),
          ),
        ]),
      ),
    );
  }
 
  Widget _statItem(String emoji, String value, String label) {
    return Column(children: [
      Text(emoji, style: const TextStyle(fontSize: 24)),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(
          fontSize: 16, fontWeight: FontWeight.bold,
          color: Color(0xFF1A1A2E))),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
    ]);
  }
 
  Widget _divider() => Container(
      height: 40, width: 1, color: const Color(0xFFE0E0E0));
 
  Widget _menuSection(String title, List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.07),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Text(title, style: const TextStyle(
              fontSize: 12, fontWeight: FontWeight.bold,
              color: Color(0xFF00A86B), letterSpacing: 0.5)),
        ),
        ...items,
      ]),
    );
  }
 
  Widget _menuItem(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xFFF5F5F5))),
      ),
      child: Row(children: [
        Icon(icon, color: const Color(0xFF00A86B), size: 20),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(
            fontSize: 13, color: Color(0xFF1A1A2E))),
        const Spacer(),
        Text(value, style: const TextStyle(
            fontSize: 13, color: Colors.grey)),
      ]),
    );
  }
}
 