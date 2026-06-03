import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/database/db_helper.dart';
import '../../data/models/pet_model.dart';
import 'add_pet_dialog.dart';

//pet_list_screen.dart

class PetListScreen extends StatefulWidget {
  const PetListScreen({super.key});

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> {
  final db = DBHelper.instance;

  List<PetModel> pets = [];

  @override
  void initState() {
    super.initState();
    loadPets();
  }

  Future<void> loadPets() async {
    // Ambil userId dari SharedPreferences agar hanya tampil pet milik user ini
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id') ?? 0;

    final result = await db.getPets(userId);

    if (!mounted) return;

    setState(() {
      pets = result;
    });
  }

  Future<void> addPet() async {
    await showDialog(context: context, builder: (_) => AddPetDialog(db));
    await loadPets();
  }

  // ===== DETAIL POPUP =====
  void showPetDetail(PetModel pet) {
    // Null-safe: pakai ?? untuk field nullable
    final petType = pet.type ?? '-';
    final petAge = pet.age ?? 0;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // HANDLE BAR
              Container(
                width: 40,
                height: 5,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              // FOTO BESAR
              CircleAvatar(
                radius: 60,
                backgroundImage: pet.imagePath != null
                    ? FileImage(File(pet.imagePath!))
                    : null,
                child: pet.imagePath == null
                    ? const Icon(Icons.pets, size: 50)
                    : null,
              ),

              const SizedBox(height: 16),

              // NAMA
              Text(
                pet.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                petType, // fix error 3: String? → String via ?? '-'
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              ),

              const SizedBox(height: 20),

              // INFO CARD
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  buildInfo("Umur", "$petAge tahun"),
                  buildInfo("Jenis", petType), // fix error 4
                ],
              ),

              const SizedBox(height: 20),

              // CLOSE BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text("Tutup"),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildInfo(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey.shade600)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: addPet,
        child: const Icon(Icons.add),
      ),

      body: pets.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.pets, size: 60, color: Colors.grey),
                  SizedBox(height: 10),
                  Text("Belum ada data peliharaan"),
                ],
              ),
            )
          : ListView.builder(
              itemCount: pets.length,
              itemBuilder: (context, index) {
                final pet = pets[index];
                final petType = pet.type ?? '-';
                final petAge = pet.age ?? 0;

                return GestureDetector(
                  onTap: () => showPetDetail(pet),
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 2,
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: CircleAvatar(
                        radius: 28,
                        backgroundImage: pet.imagePath != null
                            ? FileImage(File(pet.imagePath!))
                            : null,
                        child: pet.imagePath == null
                            ? const Icon(Icons.pets)
                            : null,
                      ),
                      title: Text(
                        pet.name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text("$petType • $petAge tahun"),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
