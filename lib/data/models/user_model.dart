class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final String? organization;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role = 'relawan',
    this.organization,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id_user'] ?? json['id'];
    return UserModel(
      id: rawId is int ? rawId : int.tryParse('$rawId') ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'relawan',
      organization: json['organization'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_user': id,
      'name': name,
      'email': email,
      'role': role,
      'organization': organization,
    };
  }
}