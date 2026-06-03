// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FB),
      appBar: AppBar(
        title: const Text("Saran & Kesan"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== HEADER =====
            const Text(
              "Kesan & Pesan 💬",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(
              "Berikut adalah kesan dan pesan untuk mata kuliah TPM",
              style: TextStyle(color: Colors.grey.shade600),
            ),

            const SizedBox(height: 24),

            // ===== KESAN =====
            buildSectionCard(
              title: "Kesan",
              icon: Icons.favorite_outline,
              content: """
Kesan saya terhadap mata kuliah TPM sangat positif. Dosen yang mengajar sangat kompeten dan selalu memberikan penjelasan yang jelas. Materi yang diajarkan juga sangat relevan dengan kebutuhan industri saat ini, terutama dalam pengembangan aplikasi mobile. Saya merasa mendapatkan banyak ilmu baru yang dapat langsung saya aplikasikan dalam proyek-proyek saya. Merasa tertantang untuk terus belajar dan mengembangkan kemampuan saya di bidang teknologi. Terima kasih banyak untuk pengalaman belajar yang luar biasa ini! Terimakasih banyak Pak Bagus!
""",
              color: Colors.blue,
            ),

            const SizedBox(height: 20),

            // ===== PESAN =====
            buildSectionCard(
              title: "Pesan",
              icon: Icons.chat_bubble_outline,
              content: """
Semoga mata kuliah TPM terus berkembang dan tetap relevan dengan perkembangan teknologi. Saya berharap di masa depan, materi yang diajarkan bisa lebih banyak lagi mencakup teknologi-teknologi terbaru seperti AI, machine learning, atau blockchain. Selain itu, mungkin bisa ditambahkan lebih banyak studi kasus atau proyek praktis yang dapat membantu mahasiswa untuk lebih memahami konsep-konsep yang diajarkan. Terimakasih banyak Pak Bagus!""",
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSectionCard({
    required String title,
    required IconData icon,
    required String content,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITLE
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // CONTENT
          Text(
            content,
            style: TextStyle(
              height: 1.6,
              color: Colors.grey.shade700,
              fontSize: 14.5,
            ),
          ),
        ],
      ),
    );
  }
}
