class DirectoryUser {
  const DirectoryUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.company,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String company;

  factory DirectoryUser.fromJson(Map<String, dynamic> json) {
    final company = json['company'] as Map<String, dynamic>?;
    return DirectoryUser(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      company: company?['name'] as String? ?? '',
    );
  }
}
