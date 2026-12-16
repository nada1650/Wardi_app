class UserEntity {
  final String id;
  final String email;
  final String name;
  final String? photoUrl;
  final bool isGuest;
  final DateTime? createdAt;

  const UserEntity({
    required this.id,
    required this.email,
    required this.name,
    this.photoUrl,
    this.isGuest = false,
    this.createdAt,
  });

  @override
  String toString() => 'UserEntity(id: $id, email: $email, name: $name, isGuest: $isGuest)';
}
