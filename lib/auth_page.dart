import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'main_nav.dart';
 
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}
 
class _AuthPageState extends State<AuthPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  // Login
  final _loginUserCtrl = TextEditingController();
  final _loginPassCtrl = TextEditingController();
  // Register
  final _regNameCtrl  = TextEditingController();
  final _regUserCtrl  = TextEditingController();
  final _regPassCtrl  = TextEditingController();
  final _otpCtrl      = TextEditingController();
  bool _showOtp       = false;
  bool _obscureLogin  = true;
  bool _obscureReg    = true;
  String _generatedOtp = '';
  String _loginErr    = '';
  String _regErr      = '';
 
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }
 
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
 
  String _generateOtp() {
    final r = Random();
    return List.generate(6, (_) => r.nextInt(10)).join();
  }
 
  Future<void> _doRegister() async {
    if (_regNameCtrl.text.trim().isEmpty ||
        _regUserCtrl.text.trim().isEmpty ||
        _regPassCtrl.text.trim().isEmpty) {
      setState(() => _regErr = 'Semua kolom wajib diisi!');
      return;
    }
    if (_regPassCtrl.text.length < 6) {
      setState(() => _regErr = 'Sandi minimal 6 karakter!');
      return;
    }
    if (!_showOtp) {
      _generatedOtp = _generateOtp();
      setState(() { _showOtp = true; _regErr = ''; });
      return;
    }
    if (_otpCtrl.text.trim() != _generatedOtp) {
      setState(() => _regErr = 'Kode OTP salah! Coba lagi.');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name',     _regNameCtrl.text.trim());
    await prefs.setString('user_username', _regUserCtrl.text.trim());
    await prefs.setString('user_password', _regPassCtrl.text.trim());
    await prefs.setBool('is_logged_in', true);
    if (!mounted) return;
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => const MainNav()));
  }
 
  Future<void> _doLogin() async {
    if (_loginUserCtrl.text.trim().isEmpty || _loginPassCtrl.text.trim().isEmpty) {
      setState(() => _loginErr = 'Username dan sandi wajib diisi!');
      return;
    }
    final prefs    = await SharedPreferences.getInstance();
    final savedU   = prefs.getString('user_username') ?? '';
    final savedP   = prefs.getString('user_password') ?? '';
    if (_loginUserCtrl.text.trim() == savedU &&
        _loginPassCtrl.text.trim() == savedP) {
      await prefs.setBool('is_logged_in', true);
      if (!mounted) return;
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const MainNav()));
    } else {
      setState(() => _loginErr = 'Username atau sandi salah!');
    }
  }
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF00A86B), Color(0xFF007A4D)],
            begin: Alignment.topCenter,
            end: Alignment.center,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 32),
              // Logo
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('🍎', style: TextStyle(fontSize: 48)),
              ),
              const SizedBox(height: 12),
              const Text('FruitScan',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold,
                      color: Colors.white)),
              const Text('Deteksi Buah & Info Gizi',
                  style: TextStyle(fontSize: 13, color: Colors.white70)),
              const SizedBox(height: 24),
              // Card
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0FFF4),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      // Tab bar
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFB2DFDB)),
                          ),
                          child: TabBar(
                            controller: _tabController,
                            labelColor: Colors.white,
                            unselectedLabelColor: const Color(0xFF00A86B),
                            indicator: BoxDecoration(
                              color: const Color(0xFF00A86B),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            tabs: const [
                              Tab(text: 'Masuk'),
                              Tab(text: 'Daftar'),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildLogin(),
                            _buildRegister(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
 
  Widget _buildLogin() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _field(_loginUserCtrl, 'Username', Icons.person_outline),
          const SizedBox(height: 14),
          _field(_loginPassCtrl, 'Sandi', Icons.lock_outline,
              obscure: _obscureLogin, toggle: () =>
                  setState(() => _obscureLogin = !_obscureLogin)),
          if (_loginErr.isNotEmpty) ...[
            const SizedBox(height: 10),
            _errBox(_loginErr),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _doLogin,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF00A86B),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Masuk', style: TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => _tabController.animateTo(1),
            child: const Text('Belum punya akun? Daftar dulu',
                style: TextStyle(color: Color(0xFF00A86B))),
          ),
        ],
      ),
    );
  }
 
  Widget _buildRegister() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          _field(_regNameCtrl, 'Nama Lengkap', Icons.badge_outlined),
          const SizedBox(height: 14),
          _field(_regUserCtrl, 'Username', Icons.person_outline),
          const SizedBox(height: 14),
          _field(_regPassCtrl, 'Sandi (min. 6 karakter)', Icons.lock_outline,
              obscure: _obscureReg, toggle: () =>
                  setState(() => _obscureReg = !_obscureReg)),
          if (_showOtp) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF9C4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF9A825)),
              ),
              child: Column(
                children: [
                  const Text('Kode OTP kamu:', style: TextStyle(
                      fontSize: 13, color: Color(0xFF5D4037))),
                  const SizedBox(height: 6),
                  Text(_generatedOtp, style: const TextStyle(
                      fontSize: 32, fontWeight: FontWeight.bold,
                      letterSpacing: 8, color: Color(0xFFE65100))),
                  const SizedBox(height: 4),
                  const Text('Masukkan kode ini di bawah untuk verifikasi',
                      style: TextStyle(fontSize: 11, color: Color(0xFF5D4037))),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _field(_otpCtrl, 'Masukkan Kode OTP', Icons.verified_outlined,
                keyboardType: TextInputType.number),
          ],
          if (_regErr.isNotEmpty) ...[
            const SizedBox(height: 10),
            _errBox(_regErr),
          ],
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _doRegister,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: const Color(0xFF00A86B),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(_showOtp ? 'Verifikasi & Daftar' : 'Lanjut ke OTP',
                  style: const TextStyle(fontSize: 16,
                      fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
 
  Widget _field(TextEditingController ctrl, String hint, IconData icon,
      {bool obscure = false, VoidCallback? toggle,
        TextInputType? keyboardType}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.green.withOpacity(0.08),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: TextField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
          prefixIcon: Icon(icon, color: const Color(0xFF00A86B), size: 20),
          suffixIcon: toggle != null
              ? IconButton(
                  icon: Icon(obscure ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey[400], size: 20),
                  onPressed: toggle)
              : null,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }
 
  Widget _errBox(String msg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFCDD2)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline, color: Color(0xFFC62828), size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(msg, style: const TextStyle(
            fontSize: 13, color: Color(0xFFC62828)))),
      ]),
    );
  }
}