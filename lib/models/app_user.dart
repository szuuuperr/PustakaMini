/// Model pengguna PustakaMini.
///
/// Disimpan pada dokumen Firestore `users/{uid}`. Parsing tanggal menerima
/// [DateTime], milidetik (`int`), string ISO-8601, atau `Timestamp` Firestore.
class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  /// Membuat [AppUser] dari dokumen Firestore `users/{uid}`.
  ///
  /// [uid] dapat diberikan eksplisit karena biasanya berasal dari ID dokumen,
  /// bukan dari isi field.
  factory AppUser.fromJson(Map<String, dynamic> json, {String? uid}) {
    return AppUser(
      uid: uid ?? _readString(json['uid']) ?? '',
      name: _readString(json['name']) ?? '',
      email: _readString(json['email']) ?? '',
      createdAt: _readDate(json['createdAt']) ?? DateTime.now(),
    );
  }

  /// Alias [AppUser.fromJson] untuk pemetaan data lokal.
  factory AppUser.fromMap(Map<String, dynamic> map, {String? uid}) =>
      AppUser.fromJson(map, uid: uid);

  final String uid;
  final String name;
  final String email;
  final DateTime createdAt;

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Peta data untuk dokumen Firestore `users/{uid}`.
  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'createdAt': createdAt,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppUser &&
        other.uid == uid &&
        other.name == name &&
        other.email == email &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(uid, name, email, createdAt);

  @override
  String toString() => 'AppUser(uid: $uid, name: $name, email: $email)';
}

String? _readString(Object? value) {
  if (value == null) return null;
  if (value is String) return value;
  return value.toString();
}

DateTime? _readDate(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  if (value is String) return DateTime.tryParse(value);
  try {
    final dynamic timestamp = value;
    final dynamic date = timestamp.toDate();
    if (date is DateTime) return date;
  } catch (_) {
    // Nilai bukan Timestamp yang dikenal; abaikan.
  }
  return null;
}
