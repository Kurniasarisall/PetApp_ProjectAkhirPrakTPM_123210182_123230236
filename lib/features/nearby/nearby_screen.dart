// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/services/location_service.dart';

class NearbyScreen extends StatefulWidget {
  const NearbyScreen({super.key});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  final search = TextEditingController();
  String locationText = "Belum mendeteksi lokasi";
  bool isLoading = false;

  Future<void> openNearby() async {
    setState(() {
      isLoading = true;
    });

    final position = await LocationService.getCurrentLocation();

    setState(() {
      isLoading = false;
    });

    if (position == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Gagal mengambil lokasi. Pastikan GPS aktif! 📍"),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final query = search.text.trim().isEmpty ? "pet shop" : search.text.trim();
    final lat = position.latitude;
    final lng = position.longitude;

    setState(() {
      locationText = "$lat, $lng";
    });

    // Melakukan query pencarian dinamis berdasarkan input user
    final googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$query&center=$lat,$lng';

    await launchUrl(Uri.parse(googleMapsUrl), mode: LaunchMode.externalApplication);
  }

  void quickSearch(String text) {
    search.text = text;
    openNearby();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Colors.blue.shade400;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      
      // ===== DI SINI PERUBAHAN UTAMANYA =====
      // Menggunakan AppBar resmi bawaan Flutter agar panah back muncul otomatis
      appBar: AppBar(
        title: const Text(
          "Cari Layanan Terdekat",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.blue.shade400,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                ),
              ),
            ),
        ],
      ),
      
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // CARD INFO
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue.shade700, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Temukan fasilitas penunjang hewan peliharaan di sekitar lokasimu saat ini via Google Maps.",
                      style: TextStyle(color: Colors.blue.shade900, fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),

            // PANEL PENCARIAN
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Kata Kunci Pencarian",
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: search,
                    decoration: InputDecoration(
                      hintText: "Contoh: Pet Shop, Klinik Hewan...",
                      prefixIcon: Icon(Icons.search, color: primaryColor),
                      filled: true,
                      fillColor: Colors.grey.shade50,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: primaryColor, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isLoading ? null : openNearby,
                      icon: const Icon(Icons.map_rounded, color: Colors.white),
                      label: Text(
                        isLoading ? "Mencari Lokasi..." : "Buka Peta Terdekat",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // PENCARIAN CEPAT
            Text(
              "Pencarian Cepat",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                buildChip("Pet Shop", Icons.local_mall, "pet shop", Colors.orange),
                buildChip("Klinik Hewan", Icons.local_hospital, "pet clinic", Colors.red),
                buildChip("Grooming", Icons.content_cut, "pet grooming", Colors.purple),
                buildChip("Hotel Hewan", Icons.hotel, "pet hotel", Colors.teal),
              ],
            ),

            const SizedBox(height: 28),

            // LIVE STATUS KOORDINAT
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.my_location, color: primaryColor, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Koordinat GPS Terakhir",
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          locationText,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontFamily: 'Courier',
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildChip(String label, IconData icon, String query, Color accentColor) {
    return GestureDetector(
      onTap: () => quickSearch(query),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: accentColor),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}