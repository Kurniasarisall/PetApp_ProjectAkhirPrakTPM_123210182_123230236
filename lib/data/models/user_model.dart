class UserModel {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String? photo;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    this.photo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'photo': photo,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
      photo: map['photo'],
    );
  }
}