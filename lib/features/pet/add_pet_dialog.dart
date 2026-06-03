import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/database/db_helper.dart';
import '../../data/models/pet_model.dart';

class AddPetDialog extends StatefulWidget {
  final DBHelper db;

  const AddPetDialog(this.db, {super.key});

  @override
  State<AddPetDialog> createState() => _AddPetDialogState();
}

class _AddPetDialogState extends State<AddPetDialog> {
  final name = TextEditingController();
  final type = TextEditingController();
  final age = TextEditingController();

  String? imagePath;

  Future<void> pickImage() async {
    final picker = ImagePicker();

    final file = await picker.pickImage(source: ImageSource.gallery);

    if (file == null) return;

    setState(() {
      imagePath = file.path;
    });
  }

  Future<void> savePet() async {
    if (name.text.isEmpty || type.text.isEmpty || age.text.isEmpty) {
      return;
    }

    // Ambil userId dari SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id') ?? 0;

    await widget.db.insertPet(
      PetModel(
        userId: userId,
        name: name.text,
        type: type.text,
        age: int.tryParse(age.text) ?? 0,
        imagePath: imagePath,
      ),
    );

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    name.dispose();
    type.dispose();
    age.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Tambah Pet"),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: type,
              decoration: const InputDecoration(labelText: "Jenis"),
            ),
            TextField(
              controller: age,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Umur"),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: pickImage,
              child: const Text("Pilih Foto"),
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: savePet, child: const Text("Simpan"))],
    );
  }
}
