class UserModel {
  final String id;
  final String nama;
  final String role;

  UserModel({required this.id, required this.nama, required this.role});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      nama: json['nama'] as String,
      role: json['role'] as String,
    );
  }
}
