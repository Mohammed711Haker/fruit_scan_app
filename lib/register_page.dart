import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';
import 'login_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameCtrl  = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  final _otpCtrl   = TextEditingController();
  bool _obscure    = true;
  bool _showOtp    = false;
  String _otp      = '';
  String _error    = '';
  bool _isLoading  = false;

  String _genOtp() =>
      List.generate(6, (_) => Random().nextInt(10)).join();

  Future<void> _next() async {
    final name  = _nameCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final pass  = _passCtrl.text.trim();

    if (name.isEmpty || phone.isEmpty || pass.isEmpty) {
      setState(() => _error = 'Semua kolom wajib diisi!');
      return;
    }
    if (phone.length < 10) {
      setState(() => _error = 'Nomor HP tidak valid!');
      return;
    }
    if (pass.length < 6) {
      setState(() => _error = 'Sandi minimal 6 karakter!');
      return;
    }

    // Cek nomor sudah terdaftar
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString('user_name_$phone');
    if (existing != null) {
      setState(() => _error = 'Nomor HP sudah terdaftar!');
      return;
    }

    _otp = _genOtp();
    setState(() { _showOtp = true; _error = ''; });
  }

  Future<void> _verify() async {
    if (_otpCtrl.text.trim() != _otp) {
      setState(() => _error = 'Kode OTP salah!');
      return;
    }
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final phone = _phoneCtrl.text.trim();

    // Simpan data per user (key-nya pakai nomor HP)
    await prefs.setString('user_name_$phone',     _nameCtrl.text.trim());
    await prefs.setString('user_phone_$phone',    phone);
    await prefs.setString('user_password_$phone', _passCtrl.text.trim());
    await prefs.setString('user_joined_$phone',
        DateTime.now().toIso8601String());

    if (!mounted) return;
    // Setelah daftar → ke halaman Login (BUKAN langsung ke app!)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(
          successMessage: '✅ Pendaftaran berhasil! Silakan masuk.',
        ),
      ),
      (_) => false,
    );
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
            const SizedBox(height: 32),
            Image.asset('assets/images/logo.png', height: 80,
                errorBuilder: (_, __, ___) =>
                    const Text('🍎', style: TextStyle(fontSize: 48))),
            const SizedBox(height: 8),
            const Text('FruitScan',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 24),
            Expanded(
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                decoration: const BoxDecoration(
                  color: Color(0xFFF0FFF4),
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(32)),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios,
                              color: Color(0xFF00A86B), size: 20),
                          padding: EdgeInsets.zero,
                        ),
                        const Text('Daftar Akun', style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A2E))),
                      ]),
                      const SizedBox(height: 4),
                      const Text('Buat akun FruitScan kamu sekarang',
                          style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 20),
                      if (!_showOtp) ...[
                        _field(_nameCtrl, 'Nama Lengkap', Icons.badge_outlined),
                        const SizedBox(height: 14),
                        _field(_phoneCtrl, 'Nomor HP (contoh: 08123456)',
                            Icons.phone_outlined,
                            type: TextInputType.phone),
                        const SizedBox(height: 14),
                        _field(_passCtrl, 'Sandi (min. 6 karakter)',
                            Icons.lock_outline, obscure: _obscure,
                            toggle: () =>
                                setState(() => _obscure = !_obscure)),
                      ] else ...[
                        // OTP Box
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF00A86B).withValues(alpha: 0.1),
                                const Color(0xFF004D40).withValues(alpha: 0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: const Color(0xFF00A86B).withValues(
                                    alpha: 0.3)),
                          ),
                          child: Column(children: [
                            const Icon(Icons.verified_outlined,
                                color: Color(0xFF00A86B), size: 32),
                            const SizedBox(height: 8),
                            const Text('Kode Verifikasi OTP',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A2E))),
                            const SizedBox(height: 8),
                            Text(_otp, style: const TextStyle(
                                fontSize: 36, fontWeight: FontWeight.bold,
                                letterSpacing: 10,
                                color: Color(0xFF00A86B))),
                            const SizedBox(height: 6),
                            Text(
                              'Masukkan kode ini di bawah\nuntuk verifikasi pendaftaran',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 12, color: Colors.grey[600]),
                            ),
                          ]),
                        ),
                        const SizedBox(height: 14),
                        _field(_otpCtrl, 'Masukkan Kode OTP',
                            Icons.pin_outlined,
                            type: TextInputType.number),
                      ],
                      if (_error.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _errBox(_error),
                      ],
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _isLoading
                              ? null
                              : (_showOtp ? _verify : _next),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00A86B),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: _isLoading
                              ? const SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : Text(
                                  _showOtp ? 'Verifikasi & Daftar'
                                           : 'Lanjut ke Verifikasi',
                                  style: const TextStyle(fontSize: 16,
                                      fontWeight: FontWeight.bold)),
                        ),
                      ),
                      if (_showOtp) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton(
                            onPressed: () =>
                                setState(() { _showOtp = false; _error = ''; }),
                            child: const Text('← Kembali ubah data',
                                style: TextStyle(color: Color(0xFF00A86B))),
                          ),
                        ),
                      ],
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
      {bool obscure = false, VoidCallback? toggle, TextInputType? type}) {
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
        Expanded(child: Text(msg,
            style: const TextStyle(fontSize: 13, color: Color(0xFFC62828)))),
      ]),
    );
  }
}