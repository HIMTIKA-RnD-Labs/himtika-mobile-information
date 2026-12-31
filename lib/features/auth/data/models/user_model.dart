import '../../domain/entities/user.dart';

class UserModel extends User {
  const UserModel({
    required super.id,
    required super.authId,
    required super.username,
    required super.fullName,
    required super.email,
    super.phoneNumber,
    super.dateOfBirth,
    super.profileUrl,
    super.bio,
    super.interests = const [],
    super.npm,
    super.nomorMahasiswa,
    required super.isEmailVerified,
    required super.isFromUnsika,
    required super.createdAt,
    super.password,
    super.verifiedAt,
  });

  factory UserModel.fromMap(Map<String, dynamic> m) {
    final rawInterests = m['interests'];
    final List<String> parsedInterests = rawInterests is List
        ? rawInterests
            .map((e) => e?.toString().trim() ?? '')
            .where((e) => e.isNotEmpty)
            .toList()
        : const [];

    return UserModel(
      id: (m['id'] ?? '').toString(),
      authId: (m['auth_id'] ?? '').toString(),
      username: (m['username'] ?? '').toString(),
      fullName: (m['full_name'] ?? '').toString(),
      email: (m['email'] ?? '').toString(),
      phoneNumber: m['phone_number']?.toString(),
      dateOfBirth: m['date_of_birth'] != null
          ? DateTime.tryParse(m['date_of_birth'].toString())
          : null,
      profileUrl: m['profile_url']?.toString(),
      bio: m['bio']?.toString(),
      interests: parsedInterests,
      npm: m['npm']?.toString(),
      nomorMahasiswa: m['nomor_mahasiswa']?.toString(),
      isEmailVerified: m['is_email_verified'] == true,
      isFromUnsika: m['is_from_unsika'] == true,
      createdAt: (m['created_at'] != null
              ? DateTime.tryParse(m['created_at'].toString())
              : null) ??
          DateTime.now(),
      password: m['password']?.toString(),
      verifiedAt: m['verified_at'] != null
          ? DateTime.tryParse(m['verified_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'auth_id': authId,
      'username': username,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'date_of_birth': dateOfBirth?.toIso8601String(),
      'profile_url': profileUrl,
      'bio': bio,
      'interests': interests,
      'npm': npm,
      'nomor_mahasiswa': nomorMahasiswa,
      'is_email_verified': isEmailVerified,
      'is_from_unsika': isFromUnsika,
      'created_at': createdAt.toIso8601String(),
      'password': password,
      'verified_at': verifiedAt?.toIso8601String(),
    };
  }
}