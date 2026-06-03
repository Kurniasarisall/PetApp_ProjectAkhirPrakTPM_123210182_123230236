// ignore_for_file: deprecated_member_use

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

class PetGameScreen extends StatefulWidget {
  const PetGameScreen({super.key});

  @override
  State<PetGameScreen> createState() => _PetGameScreenState();
}

class _PetGameScreenState extends State<PetGameScreen> {
  // --- STATE SELEKSI KARAKTER ---
  String? selectedPet; // 'cat' atau 'dog'
  String petEmoji = "";

  // --- STATE GAMEPLAY ---
  bool isPlaying = false;
  int score = 0;
  int highScore = 0;
  double playerX = 0.0; // Posisi horizontal Player (-1.0 paling kiri, 1.0 paling kanan)
  
  // Posisi Makanan yang jatuh
  double foodX = 0.0;
  double foodY = -1.0; // -1.0 paling atas, 1.0 paling bawah
  String currentFoodEmoji = "🐟";
  
  Timer? gameTimer;
  final Random random = Random();

  void selectCharacter(String pet) {
    setState(() {
      selectedPet = pet;
      petEmoji = pet == 'cat' ? "🐱" : "🐶";
    });
  }

  void startGame() {
    setState(() {
      isPlaying = true;
      score = 0;
      playerX = 0.0;
      resetFood();
    });

    // Game loop berjalan setiap 30 milidetik (sekitar 30-60 FPS)
    gameTimer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      setState(() {
        foodY += 0.05; // Kecepatan jatuh makanan
      });

      // Cek apakah makanan menyentuh tanah / melewati player
      if (foodY >= 0.85) {
        // Cek deteksi tabrakan (Collision Detection)
        // Jarak toleransi antara posisi horizontal player dan makanan
        if ((foodX - playerX).abs() < 0.25) {
          setState(() {
            score += 10;
            if (score > highScore) highScore = score;
          });
          resetFood();
        } 
        // Jika meleset dan jatuh ke bawah layar
        else if (foodY >= 1.1) {
          gameOver();
        }
      }
    });
  }

  void resetFood() {
    foodY = -1.0; // Kembali ke atas langit
    foodX = (random.nextDouble() * 1.6) - 0.8; // Acak posisi X dari -0.8 sampai 0.8
    
    // Sesuaikan makanan dengan jenis hewan yang dipilih
    if (selectedPet == 'cat') {
      List<String> catFoods = ["🐟", "🐭", "🥛", "🍗"];
      currentFoodEmoji = catFoods[random.nextInt(catFoods.length)];
    } else {
      List<String> dogFoods = ["🦴", "🥩", "🧀", "🍗"];
      currentFoodEmoji = dogFoods[random.nextInt(dogFoods.length)];
    }
  }

  void moveLeft() {
    if (!isPlaying) return;
    setState(() {
      if (playerX > -0.85) playerX -= 0.15;
    });
  }

  void moveRight() {
    if (!isPlaying) return;
    setState(() {
      if (playerX < 0.85) playerX += 0.15;
    });
  }

  void gameOver() {
    gameTimer?.cancel();
    setState(() {
      isPlaying = false;
    });
    
    // Tampilkan dialog skor akhir
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text("Game Over! 😭", style: TextStyle(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
        content: Text(
          "Yah, makanannya jatuh ke tanah!\n\nSkor Kamu: $score 🪙",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade400,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Main Lagi", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 1. TAMPILAN PILIH KARAKTER (Jika belum memilih hewan)
    if (selectedPet == null) {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            const Text(
              "Pilih Peliharaanmu! 🐾",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Pilih karakter yang ingin kamu mainkan hari ini",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                // Kartu Kucing
                Expanded(
                  child: GestureDetector(
                    onTap: () => selectCharacter('cat'),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.orange.shade200, width: 2),
                      ),
                      child: const Column(
                        children: [
                          Text("🐱", style: TextStyle(fontSize: 60)),
                          SizedBox(height: 10),
                          Text("Si Meong", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Kartu Anjing
                Expanded(
                  child: GestureDetector(
                    onTap: () => selectCharacter('dog'),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: Colors.blue.shade200, width: 2),
                      ),
                      child: const Column(
                        children: [
                          Text("🐶", style: TextStyle(fontSize: 60)),
                          SizedBox(height: 10),
                          Text("Si Guguk", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }

    // 2. TAMPILAN UTAMA GAMEPLAY (Setelah memilih karakter)
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Bar Skor Atas
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Skor: $score 🪙", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text("Tertinggi: $highScore 🏆", style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.red),
                onPressed: () {
                  gameTimer?.cancel();
                  setState(() {
                    selectedPet = null;
                    isPlaying = false;
                  });
                },
                tooltip: "Ganti Karakter",
              )
            ],
          ),
          const SizedBox(height: 10),

          // AREA ARENA GAMEPLAY (Langit & Bumi)
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue.shade100, Colors.blue.shade50],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: isPlaying
                  ? Stack(
                      children: [
                        // Objek Makanan Jatuh
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 0),
                          alignment: Alignment(foodX, foodY),
                          child: Text(currentFoodEmoji, style: const TextStyle(fontSize: 32)),
                        ),

                        // Objek Player (Kucing/Anjing) di bawah tanah
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 0),
                          alignment: Alignment(playerX, 0.9),
                          child: Text(petEmoji, style: const TextStyle(fontSize: 50)),
                        ),
                      ],
                    )
                  : Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(petEmoji, style: const TextStyle(fontSize: 70)),
                          const SizedBox(height: 14),
                          const Text(
                            "Tangkap Makanan Jatuh!",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                          ),
                          const SizedBox(height: 14),
                          ElevatedButton.icon(
                            onPressed: startGame,
                            icon: const Icon(Icons.play_arrow, color: Colors.white),
                            label: const Text("MULAI GAME", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // TOMBOL NAVIGASI / KONTROL GERAKAN KANAN KIRI
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Tombol Kiri
              InkWell(
                onTap: moveLeft,
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade400,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white, size: 30),
                ),
              ),
              
              const Text("KONTROL GERAKAN", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),

              // Tombol Kanan
              InkWell(
                onTap: moveRight,
                borderRadius: BorderRadius.circular(50),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade400,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_forward, color: Colors.white, size: 30),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}