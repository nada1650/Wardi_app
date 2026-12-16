import 'dart:developer' as developer;
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';
import '../../core/services/firebase_service.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<UserModel> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail({required String email});

  Future<void> signOut();

  Future<UserModel?> getCurrentUser();

  Future<UserModel> signInAsGuest();

  Future<UserModel> signInWithGoogle();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseService _firebaseService;
  static bool _googleSignInInitialized = false;

  AuthRemoteDataSourceImpl(this._firebaseService);

  bool get _canUseFirebase => _firebaseService.isFirebaseInitialized;

  @override
  Future<UserModel> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (_canUseFirebase) {
      try {
        final credential = await fb.FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user;
        if (user == null) {
          throw Exception('User not found after sign in.');
        }
        return UserModel.fromFirebaseUser(user);
      } catch (e) {
        developer.log('Firebase Auth Error: $e', name: 'AuthRemoteDataSource');
        rethrow;
      }
    } else {
      // Mock / Offline mode for instant testing before Firebase config is added
      await Future.delayed(const Duration(milliseconds: 600));
      return UserModel(
        id: 'user_${email.hashCode.abs()}',
        email: email,
        name: email.split('@').first,
        createdAt: DateTime.now(),
      );
    }
  }

  @override
  Future<UserModel> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_canUseFirebase) {
      try {
        final credential = await fb.FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        final user = credential.user;
        if (user == null) {
          throw Exception('Failed to create account.');
        }
        await user.updateDisplayName(name);
        return UserModel.fromFirebaseUser(user, displayName: name);
      } catch (e) {
        developer.log('Firebase SignUp Error: $e', name: 'AuthRemoteDataSource');
        rethrow;
      }
    } else {
      // Mock / Offline mode
      await Future.delayed(const Duration(milliseconds: 600));
      return UserModel(
        id: 'user_${email.hashCode.abs()}',
        email: email,
        name: name,
        createdAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    if (_canUseFirebase) {
      await fb.FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
    } else {
      await Future.delayed(const Duration(milliseconds: 500));
    }
  }

  @override
  Future<void> signOut() async {
    if (_googleSignInInitialized) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    if (_canUseFirebase) {
      await fb.FirebaseAuth.instance.signOut();
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    if (_canUseFirebase) {
      final user = fb.FirebaseAuth.instance.currentUser;
      if (user != null) {
        return UserModel.fromFirebaseUser(user);
      }
      return null;
    }
    return null;
  }

  @override
  Future<UserModel> signInAsGuest() async {
    if (_canUseFirebase) {
      try {
        final credential = await fb.FirebaseAuth.instance.signInAnonymously();
        final user = credential.user;
        if (user != null) {
          return UserModel.fromFirebaseUser(user, displayName: 'Guest Stylist');
        }
      } catch (e) {
        developer.log('Anonymous auth not enabled, falling back to mock guest', name: 'Auth');
      }
    }
    await Future.delayed(const Duration(milliseconds: 300));
    return UserModel.guest();
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    if (_canUseFirebase) {
      try {
        if (!_googleSignInInitialized) {
          await GoogleSignIn.instance.initialize(
            serverClientId: '471258697669-b1sh55sddgb8l37aejjv6ekedb09p2v1.apps.googleusercontent.com',
          );
          _googleSignInInitialized = true;
        }
        final GoogleSignInAccount googleUser = await GoogleSignIn.instance.authenticate();
        final GoogleSignInAuthentication googleAuth = googleUser.authentication;
        final GoogleSignInClientAuthorization? authz =
            await googleUser.authorizationClient.authorizationForScopes(const ['email']);

        final fb.AuthCredential credential = fb.GoogleAuthProvider.credential(
          accessToken: authz?.accessToken,
          idToken: googleAuth.idToken,
        );

        final userCredential = await fb.FirebaseAuth.instance.signInWithCredential(credential);
        final user = userCredential.user;
        if (user == null) {
          throw Exception('Failed to sign in with Google');
        }
        return UserModel.fromFirebaseUser(user);
      } on GoogleSignInException catch (e) {
        developer.log('Google Sign-In Exception: ${e.code} - ${e.description}', name: 'AuthRemoteDataSource');
        if (e.code == GoogleSignInExceptionCode.canceled) {
          throw Exception('Google sign in cancelled / تم إلغاء تسجيل الدخول');
        }
        throw Exception('Google sign in failed (${e.code.name}): ${e.description ?? ''}');
      } catch (e) {
        developer.log('Google Sign-In Error: $e', name: 'AuthRemoteDataSource');
        rethrow;
      }
    } else {
      await Future.delayed(const Duration(milliseconds: 600));
      return UserModel(
        id: 'google_user_${DateTime.now().millisecondsSinceEpoch}',
        email: 'google.stylist@wardi.app',
        name: 'WARDI Google User',
        createdAt: DateTime.now(),
      );
    }
  }
}
