import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weafrica_marketplace/src/core/errors/failures.dart';
import 'package:weafrica_marketplace/src/core/network/supabase_database_datasource.dart';
import 'package:weafrica_marketplace/src/core/storage/hive_boxes.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/datasources/auth_firebase_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final supabaseDatabaseDataSourceProvider = Provider<SupabaseDatabaseDataSource>((ref) {
  return SupabaseDatabaseDataSource(dio: Dio());
});

final authFirebaseDataSourceProvider = Provider<AuthFirebaseDataSource>((ref) {
  return AuthFirebaseDataSource(
    ref.watch(firebaseAuthProvider),
    ref.watch(supabaseDatabaseDataSourceProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    ref.watch(authFirebaseDataSourceProvider),
    Hive.box(HiveBoxes.authBox),
  );
});

final authStateProvider = StreamProvider<WeAfricaUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authStateProvider).valueOrNull != null;
});

final currentUserProvider = Provider<WeAfricaUser?>((ref) {
  return ref.watch(authStateProvider).valueOrNull;
});

final userRoleProvider = Provider<UserRole>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.role ?? UserRole.buyer;
});

final userCountryProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.countryCode ?? 'KE';
});

final userCurrencyProvider = Provider<String>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.currencyCode ?? 'MWK';
});

enum AuthState { initial, loading, codeSent, authenticated, error }

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;
  String? _phoneNumber;
  String? _errorMessage;

  AuthNotifier(this._repository) : super(AuthState.initial);

  String? get phoneNumber => _phoneNumber;
  String? get errorMessage => _errorMessage;

  Future<void> sendOTP(String phone) async {
    state = AuthState.loading;
    _errorMessage = null;
    try {
      await _repository.verifyPhoneNumber(phone);
      _phoneNumber = phone;
      state = AuthState.codeSent;
    } on Failure catch (e) {
      _errorMessage = e.message;
      state = AuthState.error;
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
    }
  }

  Future<WeAfricaUser?> verifyCode(String code) async {
    state = AuthState.loading;
    _errorMessage = null;
    try {
      final user = await _repository.verifyOTP(code);
      state = AuthState.authenticated;
      return user;
    } on Failure catch (e) {
      _errorMessage = e.message;
      state = AuthState.error;
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
    }
    return null;
  }

  Future<void> signOut() async {
    await _repository.signOut();
    state = AuthState.initial;
    _phoneNumber = null;
    _errorMessage = null;
  }

  void reset() {
    state = AuthState.initial;
    _phoneNumber = null;
    _errorMessage = null;
  }
}

final authNotifierProvider = StateNotifierProvider.autoDispose<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});