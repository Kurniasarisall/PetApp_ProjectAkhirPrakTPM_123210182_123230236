// ignore_for_file: unnecessary_import, deprecated_member_use
//register_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/db_helper.dart';
import '../../data/models/user_model.dart';
import '../../data/services/biometric_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/input_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool isLoading = false;
  bool enableBiometric = false;

  Future<void> register() async {
    if (name.text.trim().isEmpty ||
        email.text.trim().isEmpty ||
        password.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Lengkapi semua data")));
      return;
    }

    setState(() => isLoading = true);

    try {
      final exists = await DBHelper.instance.emailExists(email.text.trim());

      if (exists) {
        if (!mounted) return;
        setState(() => isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Email sudah terdaftar")));
        return;
      }

      final id = await DBHelper.instance.insertUser(
        UserModel(
          name: name.text.trim(),
          email: email.text.trim(),
          password: password.text.trim(),
          photo: '',
        ),
      );

      if (id <= 0) {
        if (!mounted) return;
        setState(() => isLoading = false);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan data")));
        return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', id);
      await prefs.setString('user_name', name.text.trim());
      await prefs.setString('user_email', email.text.trim());

      bool biometricEnabled = false;

      if (enableBiometric) {
        // ===== DEBUG LOG: cek di console VS Code / Android Studio =====
        debugPrint('>>> [BIOMETRIC] Mulai proses pendaftaran biometric');
        await BiometricService.debugBiometric();

        final available = await BiometricService.isAvailable();
        debugPrint('>>> [BIOMETRIC] isAvailable: $available');

        if (!available) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Sidik jari tidak tersedia. Pastikan fingerprint sudah didaftarkan di Pengaturan HP.",
              ),
              duration: Duration(seconds: 4),
            ),
          );
        } else {
          if (!mounted) return;
          debugPrint('>>> [BIOMETRIC] Memanggil authenticate()...');

          final ok = await BiometricService.authenticate(
            reason: 'Daftarkan sidik jari Anda untuk login lebih mudah',
          );

          debugPrint('>>> [BIOMETRIC] authenticate() result: $ok');

          if (ok) {
            biometricEnabled = true;
          } else {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Pendaftaran sidik jari dibatalkan"),
              ),
            );
          }
        }
      }

      await prefs.setBool('biometric_enabled', biometricEnabled);

      if (!mounted) return;
      setState(() => isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            biometricEnabled
                ? "Akun berhasil dibuat dengan sidik jari aktif!"
                : "Data berhasil tersimpan",
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint('>>> [BIOMETRIC] Exception: $e');
      if (!mounted) return;
      setState(() => isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Terjadi kesalahan: $e")));
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),
      appBar: AppBar(
        title: const Text("Register"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.pets_rounded, size: 54, color: Colors.blue),
                const SizedBox(height: 10),
                const Text(
                  "Buat akun baru",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                const Text(
                  "Daftar untuk mulai menggunakan PetPal",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 22),
                InputField(controller: name, hint: "Nama"),
                const SizedBox(height: 14),
                InputField(controller: email, hint: "Email"),
                const SizedBox(height: 14),
                InputField(
                  controller: password,
                  hint: "Password",
                  obscure: true,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xfff5f7fb),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: CheckboxListTile(
                    value: enableBiometric,
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    title: const Text(
                      "Aktifkan login biometrik",
                      style: TextStyle(fontSize: 14),
                    ),
                    subtitle: const Text(
                      "Fingerprint akan dipakai saat login",
                      style: TextStyle(fontSize: 12),
                    ),
                    onChanged: (value) {
                      setState(() => enableBiometric = value ?? false);
                    },
                  ),
                ),
                const SizedBox(height: 22),
                isLoading
                    ? const CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        child: CustomButton(
                          text: "Daftar",
                          onPressed: register,
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
