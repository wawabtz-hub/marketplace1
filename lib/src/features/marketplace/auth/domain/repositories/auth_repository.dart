import '../entities/user.dart';

/// Abstract repository for authentication operations
abstract class AuthRepository {
  /// Stream of auth state changes (logged in user or null)
  Stream<WeAfricaUser?> get authStateChanges;

  /// Sign in with email and password
  Future<WeAfricaUser> signInWithEmail(String email, String password);

  /// Create account with email and password
  Future<WeAfricaUser> signUpWithEmail(String email, String password, String name);

  /// Verify phone number and send OTP
  Future<void> verifyPhoneNumber(String phoneNumber);

  /// Verify the OTP code sent to the phone number
  Future<WeAfricaUser> verifyOTP(String smsCode);

  /// Sign out the current user
  Future<void> signOut();

  /// Get the currently authenticated user, if any
  Future<WeAfricaUser?> getCurrentUser();

  /// Update user profile information
  Future<WeAfricaUser> updateProfile({
    String? displayName,
    String? photoUrl,
    String? email,
    String? countryCode,
    String? currencyCode,
  });

  /// Update FCM token for push notifications
  Future<void> updateFcmToken(String token);

  /// Check if phone number is already registered
  Future<bool> isPhoneRegistered(String phoneNumber);

  /// Refresh user data from the server
  Future<WeAfricaUser> refreshUser();

  // ─── Role Activation ────────────────────────────────────
  /// Activate a role for the current user
  /// Creates user_roles entry and role-specific profile
  Future<void> activateRole(String role, {Map<String, dynamic>? profileData});

  /// Check if user has a specific role active
  Future<bool> hasRole(String role);

  /// Get all active roles for the current user
  Future<List<String>> getUserRoles();

  /// Request a role that requires admin approval
  Future<void> requestRoleApproval(String role);
}