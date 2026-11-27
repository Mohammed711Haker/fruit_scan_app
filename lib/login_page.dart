import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'register_page.dart';
import 'main_nav.dart';

class LoginPage extends StatefulWidget {
  final String? successMessage;
  const LoginPage({super.key, this.successMessage});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _phoneCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure = true;
  String _error = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.successMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(widget.successMessage!),
          backgroundColor: const Color(0xFF00A86B),
          duration: const Duration(seconds: 3),
        ));
      });
    }
  }

  Future<void> _login() async {
    final phone = _phoneCtrl.text.trim();
    final pass  = _passCtrl.text.trim();
    if (phone.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Nomor HP dan sandi wajib diisi!');
      return;
    }
    setState(() { _isLoading = true; _error = ''; });
    final prefs    = await SharedPreferences.getInstance();
    final savedP   = prefs.getString('user_password_$phone') ?? '';
    final savedName = prefs.getString('user_name_$phone') ?? '';

    if (savedP.isEmpty) {
      setState(() { _isLoading = false; _error = 'Nomor HP tidak terdaftar!'; });
      return;
    }
    if (pass != savedP) {
      setState(() { _isLoading = false; _error = 'Sandi salah!'; });
      return;
    }
    // Login berhasil
    await prefs.setBool('is_logged_in', true);
    await prefs.setString('current_user_phone', phone);
    await prefs.setString('current_user_name', savedName);
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) => const MainNav()), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF00A86B), Color(0xFF004D40)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(children: [
            const SizedBox(height: 40),
            // Logo
            Image.asset('assets/images/logo.png', height: 100,
                errorBuilder: (_, __, ___) => Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Text('🍎', style: TextStyle(fontSize: 48)),
                )),
            const SizedBox(height: 12),
            const Text('FruitScan',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold,
                    color: Colors.white, letterSpacing: 1)),
            const SizedBox(height: 4),
            const Text('Deteksi Buah & Info Gizi',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 32),
            // Card
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                decoration: const BoxDecoration(
                  color: Color(0xFFF0FFF4),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Masuk', style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A2E))),
                      const SizedBox(height: 4),
                      const Text('Selamat datang kembali!',
                          style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 24),
                      _field(_phoneCtrl, 'Nomor HP', Icons.phone_outlined,
                          type: TextInputType.phone),
                      const SizedBox(height: 14),
                      _field(_passCtrl, 'Sandi', Icons.lock_outline,
                          obscure: _obscure,
                          toggle: () => setState(() => _obscure = !_obscure)),
                      if (_error.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _errBox(_error),
                      ],
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A86B),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                            elevation: 2,
                          ),
                          child: _isLoading
                              ? const SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : const Text('Masuk',
                                  style: TextStyle(fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(children: [
                        Expanded(child: Divider(color: Colors.grey[300])),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text('atau', style: TextStyle(
                              color: Colors.grey[500], fontSize: 13)),
                        ),
                        Expanded(child: Divider(color: Colors.grey[300])),
                      ]),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => Navigator.push(context,
                              MaterialPageRoute(
                                  builder: (_) => const RegisterPage())),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF00A86B),
                            side: const BorderSide(
                                color: Color(0xFF00A86B), width: 1.5),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Daftar Akun Baru',
                              style: TextStyle(fontSize: 16,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _field(TextEditingController ctrl, String hint, IconData icon,
      {bool obscure = false, VoidCallback? toggle,
        TextInputType? type}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(
            color: const Color(0xFF00A86B).withValues(alpha: 0.08),
            blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: TextField(
        controller: ctrl, obscureText: obscure, keyboardType: type,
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
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none),
          filled: true, fillColor: Colors.white,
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