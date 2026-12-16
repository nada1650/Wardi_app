import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final user = await remoteDataSource.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    await localDataSource.cacheUser(user);
    return user;
  }

  @override
  Future<UserEntity> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String password,
  }) async {
    final user = await remoteDataSource.signUpWithEmailAndPassword(
      name: name,
      email: email,
      password: password,
    );
    await localDataSource.cacheUser(user);
    return user;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    await remoteDataSource.sendPasswordResetEmail(email: email);
  }

  @override
  Future<void> signOut() async {
    await remoteDataSource.signOut();
    await localDataSource.clearCachedUser();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final cached = await localDataSource.getCachedUser();
    if (cached != null) {
      return cached;
    }
    final remote = await remoteDataSource.getCurrentUser();
    if (remote != null) {
      await localDataSource.cacheUser(remote);
      return remote;
    }
    return null;
  }

  @override
  Future<UserEntity> signInAsGuest() async {
    final user = await remoteDataSource.signInAsGuest();
    await localDataSource.cacheUser(user);
    return user;
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    final user = await remoteDataSource.signInWithGoogle();
    await localDataSource.cacheUser(user);
    return user;
  }
}
