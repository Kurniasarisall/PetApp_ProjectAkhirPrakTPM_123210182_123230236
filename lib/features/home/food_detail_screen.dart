import 'package:flutter/material.dart';

class FoodDetailScreen extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final Color bgColor;

  const FoodDetailScreen({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.blue.shade400,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar/Icon Besar
            Center(
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 80, color: Colors.black87),
              ),
            ),
            const SizedBox(height: 24),
            
            // Judul
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            
            // Deskripsi Singkat
            Text(
              description,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),
            
            const Divider(),
            const SizedBox(height: 14),
            
            // Porsi Makan (Contoh Konten Tambahan)
            const Text(
              "Tips Pemberian Makanan 🍽️",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "1. Berikan makanan 2-3 kali sehari secara teratur.\n"
              "2. Pastikan air minum bersih selalu tersedia di dekatnya.\n"
              "3. Sesuaikan takaran dengan berat badan dan umur hewan.",
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}