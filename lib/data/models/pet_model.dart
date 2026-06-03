class PetModel {
  final int? id;
  final int userId; // relasi ke user yang memiliki pet ini
  final String name;
  final String? type;
  final int? age;
  final String? imagePath;

  PetModel({
    this.id,
    required this.userId,
    required this.name,
    this.type,
    this.age,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'type': type ?? '',
      'age': age ?? 0,
      'imagePath': imagePath ?? '',
    };
  }

  factory PetModel.fromMap(Map<String, dynamic> map) {
    return PetModel(
      id: map['id'] as int?,
      userId: map['userId'] as int? ?? 0,
      name: map['name'] as String,
      type: map['type'] as String?,
      age: map['age'] as int?,
      imagePath: map['imagePath'] as String?,
    );
  }
}
