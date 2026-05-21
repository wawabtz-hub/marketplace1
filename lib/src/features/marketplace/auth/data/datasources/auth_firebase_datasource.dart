import 'package:firebase_auth/firebase_auth.dart';
import 'package:weafrica_marketplace/src/core/errors/exceptions.dart';
import 'package:weafrica_marketplace/src/core/network/supabase_database_datasource.dart';
import '../../domain/entities/user.dart';

class AuthFirebaseDataSource {
  final FirebaseAuth _firebaseAuth;
  final SupabaseDatabaseDataSource _supabase;

  String? _verificationId;
  int? _resendToken;

  AuthFirebaseDataSource(this._firebaseAuth, this._supabase);

  static const String _usersTable = 'users';

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<void> verifyPhoneNumber(String phoneNumber) async {
    try {
      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _firebaseAuth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          throw AuthException(message: _getAuthErrorMessage(e.code), code: e.code);
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _resendToken = resendToken;
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(seconds: 60),
        forceResendingToken: _resendToken,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _getAuthErrorMessage(e.code), code: e.code);
    }
  }

  Future<UserCredential> verifyOTP(String smsCode) async {
    if (_verificationId == null) {
      throw const AuthException(message: 'No verification in progress. Please request a new code.', code: 'no-verification-id');
    }
    try {
      final credential = PhoneAuthProvider.credential(verificationId: _verificationId!, smsCode: smsCode);
      return await _firebaseAuth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: _getAuthErrorMessage(e.code), code: e.code);
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    _verificationId = null;
    _resendToken = null;
  }

  User? get currentUser => _firebaseAuth.currentUser;

  Future<Map<String, dynamic>> getUserDocument(String uid) async {
    try {
      final existing = await _supabase.fetchOne(_usersTable, uid);
      if (existing != null) return existing;

      final userDoc = {
        'id': uid,
        'phone_number': _firebaseAuth.currentUser?.phoneNumber ?? '',
        'display_name': _firebaseAuth.currentUser?.displayName,
        'photo_url': _firebaseAuth.currentUser?.photoURL,
        'email': _firebaseAuth.currentUser?.email,
        'role': 'buyer',
        'country_code': 'KE',
        'currency_code': 'MWK',
        'created_at': DateTime.now().toIso8601String(),
        'last_login_at': DateTime.now().toIso8601String(),
        'is_verified': true,
      };

      await _supabase.insert(_usersTable, userDoc);
      return userDoc;
    } catch (e) {
      throw const ServerException(message: 'Failed to create user record');
    }
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _supabase.update(_usersTable, uid, {
        ...data,
        'last_login_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw const ServerException(message: 'Failed to update profile');
    }
  }

  Future<void> updateFcmToken(String uid, String token) async {
    try {
      await _supabase.update(_usersTable, uid, {
        'fcm_token': token,
        'fcm_token_updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw const ServerException(message: 'Failed to update FCM token');
    }
  }

  Future<bool> isPhoneRegistered(String phoneNumber) async {
    try {
      final rows = await _supabase.fetch(_usersTable, filters: {'phone_number': 'eq.$phoneNumber'}, limit: 1);
      return rows.isNotEmpty;
    } catch (e) {
      throw const ServerException(message: 'Failed to check phone registration');
    }
  }

  WeAfricaUser mapToUser(Map<String, dynamic> row) {
    final firebaseUser = _firebaseAuth.currentUser;
    return WeAfricaUser(
      uid: row['id'] as String,
      phoneNumber: row['phone_number'] as String? ?? firebaseUser?.phoneNumber ?? '',
      displayName: row['display_name'] as String? ?? firebaseUser?.displayName,
      photoUrl: row['photo_url'] as String? ?? firebaseUser?.photoURL,
      email: row['email'] as String? ?? firebaseUser?.email,
      role: UserRole.fromString(row['role'] as String? ?? 'buyer'),
      countryCode: row['country_code'] as String? ?? 'KE',
      currencyCode: row['currency_code'] as String? ?? 'MWK',
      createdAt: row['created_at'] != null ? DateTime.parse(row['created_at'] as String) : DateTime.now(),
      lastLoginAt: row['last_login_at'] != null ? DateTime.parse(row['last_login_at'] as String) : null,
      isVerified: row['is_verified'] as bool? ?? true,
      fcmToken: row['fcm_token'] as String?,
    );
  }

  // ─── Role Activation ────────────────────────────────────
  Future<void> insertUserRole(String uid, String role) async {
    await _supabase.insert('user_roles', {
      'user_id': uid,
      'role': role,
      'status': 'active',
    });
  }

  Future<bool> userHasRole(String uid, String role) async {
    final rows = await _supabase.fetch('user_roles', filters: {'user_id': 'eq.$uid', 'role': 'eq.$role'}, limit: 1);
    return rows.isNotEmpty;
  }

  Future<List<String>> getUserRoles(String uid) async {
    final rows = await _supabase.fetch('user_roles', filters: {'user_id': 'eq.$uid', 'status': 'eq.active'});
    return rows.map((r) => r['role'] as String).toList();
  }

  Future<void> insertRoleApproval(String uid, String role) async {
    await _supabase.insert('role_approval_queue', {
      'user_id': uid,
      'requested_role': role,
      'status': 'pending',
    });
  }

  Future<void> createRoleProfile(String uid, String role, Map<String, dynamic> data) async {
    switch (role) {
      case 'seller':
        await _supabase.update('users', uid, {'shop_name': data['shop_name'] ?? '', 'business_type': data['business_type'] ?? ''});
        await _supabase.insert('user_roles', {'user_id': uid, 'role': 'seller', 'status': 'active'});
        break;
      case 'job_seeker':
        await _supabase.insert('job_seeker_profiles', {
          'user_id': uid,
          'display_name': data['display_name'] ?? '',
          'headline': data['headline'] ?? '',
          'location': data['location'] ?? '',
          'skills': data['skills'] ?? [],
          'country_code': data['country_code'] ?? 'KE',
        });
        break;
      case 'employer':
        await _supabase.update('users', uid, {
          'company_name': data['company_name'] ?? '',
          'company_industry': data['industry'] ?? '',
          'company_website': data['website'] ?? '',
        });
        break;
      case 'service_provider':
        await _supabase.insert('service_profiles', {
          'user_id': uid,
          'service_type': data['service_type'] ?? '',
          'business_name': data['business_name'] ?? '',
          'location': data['location'] ?? '',
          'country_code': data['country_code'] ?? 'KE',
        });
        break;
      case 'driver':
        await _supabase.update('users', uid, {'role': 'driver'});
        break;
      case 'creator':
        await _supabase.insert('creator_storefronts', {
          'seller_id': uid,
          'bio': data['bio'] ?? '',
          'category': data['category'] ?? 'general',
        });
        break;
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'invalid-phone-number': return 'The phone number is invalid. Please check the format.';
      case 'too-many-requests': return 'Too many attempts. Please try again later.';
      case 'quota-exceeded': return 'SMS quota exceeded. Please contact support.';
      case 'invalid-verification-code': return 'The verification code is incorrect. Please try again.';
      case 'session-expired': return 'The verification session expired. Please request a new code.';
      case 'provider-already-linked': return 'This phone number is already linked to another account.';
      case 'credential-already-in-use': return 'This credential is already in use.';
      default: return 'An unexpected error occurred. Please try again.';
    }
  }
}