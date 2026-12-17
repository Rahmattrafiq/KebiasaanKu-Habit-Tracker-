class UserProfile {
  final String name;
  final String email;

  const UserProfile({required this.name, required this.email});

  UserProfile copyWith({String? name}) {
    return UserProfile(name: name ?? this.name, email: email);
  }

  String get initial => name.isEmpty ? '?' : name[0].toUpperCase();

  Map<String, Object?> toMap() => {'name': name, 'email': email};

  factory UserProfile.fromMap(Map<String, Object?> map) => UserProfile(
        name: map['name'] as String,
        email: map['email'] as String,
      );
}