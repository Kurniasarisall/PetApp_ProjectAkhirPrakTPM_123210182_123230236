// ignore_for_file: use_build_context_synchronously, deprecated_member_use
//login_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/db_helper.dart';
import '../../data/services/biometric_service.dart';
import '../../widgets/custom_button.dart';
import '../home/home_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool isLoading = false;

  Future<void> login() async {
    if (email.text.trim().isEmpty || password.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Isi email dan password")));
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = await DBHelper.instance.login(
        email.text.trim(),
        password.text.trim(),
      );

      if (!mounted) return;

      setState(() => isLoading = false);

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Email atau password salah")),
        );
        return;
      }

      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt('user_id', user.id!);
      await prefs.setString('user_name', user.name);
      await prefs.setString('user_email', user.email);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Login error: $e")));
    }
  }

  Future<void> biometricLogin() async {
    final prefs = await SharedPreferences.getInstance();

    final biometricEnabled = prefs.getBool('biometric_enabled') ?? false;
    final userId = prefs.getInt('user_id');

    // Validasi: biometric harus sudah diaktifkan dan ada user yang tersimpan
    if (!biometricEnabled || userId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Belum ada akun biometric terdaftar. Silakan register terlebih dahulu.",
          ),
        ),
      );
      return;
    }

    // Cek apakah biometric tersedia di perangkat saat ini
    final available = await BiometricService.isAvailable();

    if (!available) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Biometrik tidak tersedia. Pastikan sidik jari sudah didaftarkan di perangkat.",
          ),
        ),
      );
      return;
    }

    // Tampilkan popup fingerprint
    final ok = await BiometricService.authenticate(
      reason: 'Gunakan sidik jari Anda untuk masuk ke PetPal',
    );

    if (!ok) {
      // User membatalkan atau gagal autentikasi — tidak perlu snackbar,
      // sistem sudah menampilkan pesan error dari OS
      return;
    }

    if (!mounted) return;

    // Autentikasi berhasil — ambil data user dari DB untuk memastikan session valid
    final user = await DBHelper.instance.getUserById(userId);

    if (!mounted) return;

    if (user == null) {
      // Data user tidak ditemukan di DB (misalnya setelah uninstall-reinstall)
      // Reset biometric preference
      await prefs.setBool('biometric_enabled', false);
      await prefs.remove('user_id');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Sesi tidak valid. Silakan login dengan email & password.",
          ),
        ),
      );
      return;
    }

    // Perbarui data session di SharedPreferences
    await prefs.setInt('user_id', user.id!);
    await prefs.setString('user_name', user.name);
    await prefs.setString('user_email', user.email);

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.pets_rounded,
                      size: 40,
                      color: Colors.blue.shade700,
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    "Welcome Back",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Masuk untuk melanjutkan ke PetCare",
                    style: TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                  ),

                  const SizedBox(height: 28),

                  TextField(
                    controller: email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: "Email",
                      prefixIcon: const Icon(Icons.mail_outline),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: InputDecoration(
                      hintText: "Password",
                      prefixIcon: const Icon(Icons.lock_outline),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 22),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton(
                            onPressed: login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              "Login",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),

                  const SizedBox(height: 14),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: biometricLogin,
                      icon: const Icon(Icons.fingerprint),
                      label: const Text("Login dengan Biometrik"),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      "Belum punya akun? Register",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
