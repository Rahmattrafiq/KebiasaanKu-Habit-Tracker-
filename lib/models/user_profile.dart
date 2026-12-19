class UserProfile {
  final String name;
  final String email;
  final String? uid;

  // Foto lokal di perangkat
  final String? photoPath;

  // Foto yang tersimpan di Firebase
  final String? photoUrl;

  const UserProfile({
    required this.name,
    required this.email,
    this.uid,
    this.photoPath,
    this.photoUrl,
  });

  UserProfile copyWith({
    String? name,
    String? photoPath,
    String? photoUrl,
    bool clearPhoto = false,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email,
      uid: uid,
      photoPath: clearPhoto ? null : (photoPath ?? this.photoPath),
      photoUrl: clearPhoto ? null : (photoUrl ?? this.photoUrl),
    );
  }

  String get initial =>
      name.isEmpty ? '?' : name[0].toUpperCase();

  Map<String, Object?> toMap() => {
        'name': name,
        'email': email,
        'uid': uid,
        'photo_path': photoPath,
        'photo_url': photoUrl,
      };

  factory UserProfile.fromMap(Map<String, Object?> map) {
    return UserProfile(
      name: map['name'] as String,
      email: map['email'] as String,
      uid: map['uid'] as String?,
      photoPath: map['photo_path'] as String?,
      photoUrl: map['photo_url'] as String?,
    );
  }
}
