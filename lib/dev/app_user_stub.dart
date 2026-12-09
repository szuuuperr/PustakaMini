// SEMENTARA: dihapus saat integrasi; diganti kelas asli Orang 2/3.

/// Model pengguna sementara untuk pengembangan UI langkah 6.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  final String uid;
  final String name;
  final String email;
  final DateTime createdAt;
}
