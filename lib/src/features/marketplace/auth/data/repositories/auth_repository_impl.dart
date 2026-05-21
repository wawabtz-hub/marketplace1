import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weafrica_marketplace/src/core/errors/exceptions.dart';
import 'package:weafrica_marketplace/src/core/storage/hive_boxes.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_firebase_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthFirebaseDataSource _firebaseDataSource;
  final Box _authBox;

  StreamController<WeAfricaUser?>? _userController;
  StreamSubscription? _firebaseSubscription;

  AuthRepositoryImpl(this._firebaseDataSource, this._authBox);

  @override
  Stream<WeAfricaUser?> get authStateChanges {
    _userController ??= StreamController<WeAfricaUser?>.broadcast(
      onListen: () {
        _loadCachedUser().then((user) {
          if (user != null && !_userController!.isClosed) {
            _userController!.add(user);
          }
        });

        _firebaseSubscription = _firebaseDataSource.authStateChanges
            .asyncMap((firebaseUser) async {
          if (firebaseUser == null) {
            await _authBox.clear();
            return null;
          }
          try {
            final userDoc = await _firebaseDataSource.getUserDocument(firebaseUser.uid);
            final user = _firebaseDataSource.mapToUser(userDoc);
            await _cacheUser(user);
            return user;
          } catch (e) {
            return _loadCachedUser();
          }
        }).listen((user) {
          if (!_userController!.isClosed) {
            _userController!.add(user);
          }
        });
      },
      onCancel: () {
        _firebaseSubscription?.cancel();
      },
    );

    return _userController!.stream;
  }

  @override
  Future<WeAfricaUser> signInWithEmail(String email, String password) async {
    throw const AuthException(message: 'Email sign-in not yet implemented. Use phone verification.', code: 'not-implemented');
  }

  @override
  Future<WeAfricaUser> signUpWithEmail(String email, String password, String name) async {
    throw const AuthException(message: 'Email sign-up not yet implemented. Use phone verification.', code: 'not-implemented');
  }

  @override
  Future<void> verifyPhoneNumber(String phoneNumber) async {
    await _firebaseDataSource.verifyPhoneNumber(phoneNumber);
  }

  @override
  Future<WeAfricaUser> verifyOTP(String smsCode) async {
    try {
      await _firebaseDataSource.verifyOTP(smsCode);
      final user = _firebaseDataSource.currentUser;
      if (user == null) {
        throw const AuthException(message: 'Failed to authenticate. Please try again.', code: 'sign-in-failed');
      }
      final userDoc = await _firebaseDataSource.getUserDocument(user.uid);
      final weAfricaUser = _firebaseDataSource.mapToUser(userDoc);
      await _cacheUser(weAfricaUser);
      return weAfricaUser;
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException(message: e.toString(), code: 'unknown');
    }
  }

  @override
  Future<void> signOut() async {
    await _firebaseDataSource.signOut();
    await _authBox.clear();
  }

  @override
  Future<WeAfricaUser?> getCurrentUser() async {
    final firebaseUser = _firebaseDataSource.currentUser;
    if (firebaseUser == null) {
      return _loadCachedUser();
    }
    try {
      final userDoc = await _firebaseDataSource.getUserDocument(firebaseUser.uid);
      return _firebaseDataSource.mapToUser(userDoc);
    } catch (_) {
      return _loadCachedUser();
    }
  }

  @override
  Future<WeAfricaUser> updateProfile({
    String? displayName,
    String? photoUrl,
    String? email,
    String? countryCode,
    String? currencyCode,
  }) async {
    final firebaseUser = _firebaseDataSource.currentUser;
    if (firebaseUser == null) {
      throw const AuthException(message: 'You must be logged in to update your profile.', code: 'not-authenticated');
    }
    final updateData = <String, dynamic>{};
    if (displayName != null) updateData['display_name'] = displayName;
    if (photoUrl != null) updateData['photo_url'] = photoUrl;
    if (email != null) updateData['email'] = email;
    if (countryCode != null) updateData['country_code'] = countryCode;
    if (currencyCode != null) updateData['currency_code'] = currencyCode;
    await _firebaseDataSource.updateUserProfile(firebaseUser.uid, updateData);
    final userDoc = await _firebaseDataSource.getUserDocument(firebaseUser.uid);
    final user = _firebaseDataSource.mapToUser(userDoc);
    await _cacheUser(user);
    return user;
  }

  @override
  Future<void> updateFcmToken(String token) async {
    final firebaseUser = _firebaseDataSource.currentUser;
    if (firebaseUser == null) return;
    await _firebaseDataSource.updateFcmToken(firebaseUser.uid, token);
  }

  @override
  Future<bool> isPhoneRegistered(String phoneNumber) async {
    return _firebaseDataSource.isPhoneRegistered(phoneNumber);
  }

  @override
  Future<WeAfricaUser> refreshUser() async {
    final firebaseUser = _firebaseDataSource.currentUser;
    if (firebaseUser == null) {
      throw const AuthException(message: 'You must be logged in to refresh your profile.', code: 'not-authenticated');
    }
    final userDoc = await _firebaseDataSource.getUserDocument(firebaseUser.uid);
    final user = _firebaseDataSource.mapToUser(userDoc);
    await _cacheUser(user);
    return user;
  }

  Future<void> _cacheUser(WeAfricaUser user) async {
    await _authBox.put('currentUser', user.toJson());
  }

  // ─── Role Activation ────────────────────────────────────
  @override
  Future<void> activateRole(String role, {Map<String, dynamic>? profileData}) async {
    final firebaseUser = _firebaseDataSource.currentUser;
    if (firebaseUser == null) throw const AuthException(message: 'Not authenticated', code: 'not-authenticated');
    final uid = firebaseUser.uid;
    await _firebaseDataSource.insertUserRole(uid, role);
    if (profileData != null && profileData.isNotEmpty) {
      await _firebaseDataSource.createRoleProfile(uid, role, profileData);
    }
  }

  @override
  Future<bool> hasRole(String role) async {
    final firebaseUser = _firebaseDataSource.currentUser;
    if (firebaseUser == null) return false;
    return _firebaseDataSource.userHasRole(firebaseUser.uid, role);
  }

  @override
  Future<List<String>> getUserRoles() async {
    final firebaseUser = _firebaseDataSource.currentUser;
    if (firebaseUser == null) return ['buyer'];
    return _firebaseDataSource.getUserRoles(firebaseUser.uid);
  }

  @override
  Future<void> requestRoleApproval(String role) async {
    final firebaseUser = _firebaseDataSource.currentUser;
    if (firebaseUser == null) throw const AuthException(message: 'Not authenticated', code: 'not-authenticated');
    await _firebaseDataSource.insertRoleApproval(firebaseUser.uid, role);
  }

  Future<WeAfricaUser?> _loadCachedUser() async {
    final cached = _authBox.get('currentUser');
    if (cached != null && cached is Map) {
      try {
        return WeAfricaUser.fromJson(Map<String, dynamic>.from(cached));
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}