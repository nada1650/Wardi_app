import 'package:firebase_auth/firebase_auth.dart' as fb;
import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.email,
    required super.name,
    super.photoUrl,
    super.isGuest = false,
    super.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      name: json['name'] as String? ?? '',
      photoUrl: json['photo_url'] as String?,
      isGuest: json['is_guest'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'photo_url': photoUrl,
      'is_guest': isGuest,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  factory UserModel.fromFirebaseUser(fb.User user, {String? displayName}) {
    return UserModel(
      id: user.uid,
      email: user.email ?? '',
      name: displayName ?? user.displayName ?? (user.email?.split('@').first ?? 'WARDI Stylist'),
      photoUrl: user.photoURL,
      isGuest: user.isAnonymous,
      createdAt: user.metadata.creationTime,
    );
  }

  factory UserModel.guest() {
    return UserModel(
      id: 'guest_${DateTime.now().millisecondsSinceEpoch}',
      email: 'guest@WARDI.app',
      name: 'WARDI Guest',
      isGuest: true,
      createdAt: DateTime.now(),
    );
  }
}
