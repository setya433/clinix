class AppUser {
  final String uid;
  final String email;
  final String role;
  final String? clinicId;

  AppUser({
    required this.uid,
    required this.email,
    required this.role,
    this.clinicId,
  });

  factory AppUser.fromMap(Map<String, dynamic> data) {
    return AppUser(
      uid: data['uid'],
      email: data['email'],
      role: data['role'] ?? 'patient',
      clinicId: data['clinicId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'role': role,
      'clinicId': clinicId,
    };
  }
}
