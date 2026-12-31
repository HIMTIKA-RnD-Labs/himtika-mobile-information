import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remote;
  AuthRepositoryImpl(this.remote);

  static const Duration _cacheTtl = Duration(seconds: 60);
  User? _cachedUser;
  String? _cachedAuthId;
  DateTime? _cachedAt;
  Future<User?>? _inFlightUser;
  int _cacheGeneration = 0;

  void invalidateUserCache() {
    _cacheGeneration++;
    _cachedUser = null;
    _cachedAuthId = null;
    _cachedAt = null;
    _inFlightUser = null;
  }

  void _invalidateUserCache() => invalidateUserCache();

  @override
  Future<User?> getCurrentUser() async {
    final authUser = remote.getCurrentAuthUser();
    if (authUser == null) {
      _invalidateUserCache();
      return null;
    }

    if (_cachedAuthId != null && _cachedAuthId != authUser.id) {
      _invalidateUserCache();
    }

    final now = DateTime.now();
    if (_cachedUser != null &&
        _cachedAuthId == authUser.id &&
        _cachedAt != null &&
        now.difference(_cachedAt!) < _cacheTtl) {
      return _cachedUser;
    }

    if (_inFlightUser != null && _cachedAuthId == authUser.id) {
      return _inFlightUser!;
    }

    final int requestGen = _cacheGeneration;
    final String requestAuthId = authUser.id;
    _cachedAuthId = requestAuthId;

    late final Future<User?> request;
    request = remote.getUserByAuthId(requestAuthId).then((model) {
      if (requestGen == _cacheGeneration &&
          remote.getCurrentAuthUser()?.id == requestAuthId) {
        _cachedUser = model;
        _cachedAt = model != null ? DateTime.now() : null;
      }
      return model;
    }).whenComplete(() {
      if (identical(_inFlightUser, request)) {
        _inFlightUser = null;
      }
    });
    _inFlightUser = request;
    return request;
  }

  @override
  Future<User?> getUserByAuthId(String authId) async {
    return await remote.getUserByAuthId(authId);
  }

  @override
  Future<supabase.AuthResponse> signUp(String email, String password) async {
    _invalidateUserCache();
    return remote.signUpWithEmail(email, password);
  }

  @override
  Future<supabase.AuthResponse> signIn(String email, String password) async {
    _invalidateUserCache();
    return remote.signInWithEmail(email, password);
  }

  @override
  Future<void> signInWithGoogle() async {
    _invalidateUserCache();
    return remote.signInWithGoogle();
  }

  @override
  Future<void> signOut() async {
    _invalidateUserCache();
    return remote.signOut();
  }

  @override
  Future<void> updateProfile(String authId, Map<String, dynamic> changes) async {
    await remote.updateUserProfile(authId, changes);
    _invalidateUserCache();
  }

  @override
  Future<void> verifyOtp(String email, String token) {
    return remote.verifyOtp(email, token);
  }

  @override
  Future<void> resendSignUpOtp(String email) {
    return remote.resendSignUpOtp(email);
  }

  @override
  Future<void> sendPasswordResetOtp(String email) {
    return remote.sendPasswordResetOtp(email);
  }

  @override
  Future<void> verifyPasswordResetOtp(String email, String token) {
    return remote.verifyPasswordResetOtp(email, token);
  }

  @override
  Future<void> updateUserPassword(String newPassword) {
    return remote.updateUserPassword(newPassword);
  }

  @override
  Future<void> updateFcmToken(String token) {
    return remote.updateFcmToken(token);
  }
}