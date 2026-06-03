// ignore_for_file: deprecated_member_use, undefined_hidden_name

import 'package:flutter/material.dart';

import '../pet/pet_list_screen.dart';
import '../nearby/nearby_screen.dart';
import '../profile/profile_screen.dart';
import '../convert/currency_screen.dart' hide TimeScreen;
import '../convert/time_screen.dart';
import '../ai_chat/chat_screen.dart';
import '../sensor/pet_sensor_screen.dart';
import 'food_detail_screen.dart'; 
import '../game/pet_game.dart'; 

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int index;

  // Pemetaan index screens yang baru sesuaikan dengan Navbar:
  // 0: Home (Dashboard)
  // 1: AI Chat
  // 2: Pets (List)
  // 3: Game (PetGameScreen penuh)
  // 4: Profile
  late List<Widget> screens;

  @override
  void initState() {
    super.initState();
    index = widget.initialIndex;
    screens = [
      const SizedBox(), // Placeholder untuk Dashboard utama
      const ChatScreen(),
      const PetListScreen(),
      const PetGameScreen(), // <===== 2. GANTI PLACEHOLDER LAMA DENGAN WIDGET GAME FULL
      const ProfileScreen(),
      // Fitur sub-menu ditaruh di akhir list agar bisa dipanggil via indeks khusus jika dibutuhkan
      const NearbyScreen(),
      CurrencyScreen(),
      TimeScreen(),
      const PetSensorScreen(),
    ];
  }

  void goTo(int i) {
    setState(() {
      index = i;
    });
  }

  Widget buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ===== WELCOME CARD =====
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue.shade400, Colors.blue.shade300],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Selamat Datang 🐾",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "Kelola kebutuhan hewanmu dengan mudah hari ini!",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ===== MINI SUB MENU (Horizontal Scroll) =====
          const Text(
            "Fitur Tambahan",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 85,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                miniSubMenu(Icons.location_on, "Nearby", () => goTo(5)),
                miniSubMenu(
                  Icons.attach_money, 
                  "Currency", 
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CurrencyScreen()),
                    );
                  },
                ),
                miniSubMenu(Icons.access_time, "Time", () => goTo(7)),
                miniSubMenu(Icons.directions_walk, "Activity", () => goTo(8)),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ===== SCROLLABLE PET IMAGES =====
          const Text(
            "Peliharaan Lucu",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 140,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                petImageCard("https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=500", "Doggo"),
                petImageCard("https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?w=500", "Cattus"),
                petImageCard("https://images.unsplash.com/photo-1452857297128-d9c29adba80b?w=500", "Bunny"),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ===== FOOD RECOMMENDATIONS =====
          const Text(
            "Rekomendasi Makanan",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              foodRecommendationCard("Makanan Kucing", "Kaya Omega 3 & bagus untuk bulu halus.", Colors.orange.shade100, Icons.pets),
              foodRecommendationCard("Makanan Anjing", "Protein tinggi untuk energi ekstra seharian.", Colors.blue.shade100, Icons.kebab_dining),
              foodRecommendationCard("Makanan Burung", "Biji-bijian pilihan untuk kicau lebih nyaring.", Colors.green.shade100, Icons.flutter_dash),
            ],
          ),
        ],
      ),
    );
  }

  Widget miniSubMenu(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 80,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: Colors.blue.shade400),
            const SizedBox(height: 6),
            Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget petImageCard(String imageUrl, String petName) {
    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Image.network(
              imageUrl,
              height: 140,
              width: 130,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade300,
                  child: const Icon(Icons.broken_image, color: Colors.grey),
                );
              },
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                  ),
                ),
                child: Text(
                  petName,
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget foodRecommendationCard(String title, String subtitle, Color bgColor, IconData icon) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FoodDetailScreen(
              title: title,
              description: subtitle,
              icon: icon,
              bgColor: bgColor,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Colors.black87, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            // ===== HEADER =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "PetCare Assistant 🐾",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    index == 0 ? "Dashboard utama" : "Kelola fitur pet care kamu",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            // ===== CONTENT =====
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: index == 0 ? buildDashboard() : screens[index],
              ),
            ),
          ],
        ),
      ),

      // ===== FLOATING NAV (Hanya 5 Menu Utama) =====
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BottomNavigationBar(
            currentIndex: index > 4 ? 0 : index, // Jika buka sub menu, navbar tetap aktif di 'Home'
            onTap: (i) => goTo(i),
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.blue.shade400,
            unselectedItemColor: Colors.grey,
            showUnselectedLabels: true,
            elevation: 10,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
              BottomNavigationBarItem(icon: Icon(Icons.chat), label: "AI Chat"),
              BottomNavigationBarItem(icon: Icon(Icons.pets), label: "Pet"),
              BottomNavigationBarItem(icon: Icon(Icons.sports_esports), label: "Game"), // <===== Memanggil indeks ke-3 secara otomatis
              BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
            ],
          ),
        ),
      ),
    );
  }
}