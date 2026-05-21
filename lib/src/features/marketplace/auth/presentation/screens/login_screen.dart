import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weafrica_marketplace/src/core/constants/app_constants.dart';
import 'package:weafrica_marketplace/src/core/utils/phone_validator.dart';
import 'package:weafrica_marketplace/src/shared_widgets/loading_button.dart';
import 'package:weafrica_marketplace/src/features/marketplace/buyer/presentation/screens/buyer_home_screen.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String _selectedCountry = 'KE';
  String _loginMode = 'phone'; // 'phone' or 'email'
  bool _isOtpSent = false;
  bool _isLoading = false;
  String? _errorMessage;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final theme = Theme.of(context);

    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (next == AuthState.authenticated) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const BuyerHomeScreen()),
        );
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.eco_rounded, size: 72, color: theme.colorScheme.primary),
                  const SizedBox(height: 16),
                  Text(AppConstants.appName, textAlign: TextAlign.center,
                      style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold, color: theme.colorScheme.primary)),
                  const SizedBox(height: 4),
                  Text(AppConstants.appTagline, textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 32),

                  // Login mode toggle
                  Row(
                    children: [
                      Expanded(
                        child: _buildModeButton('Phone', 'phone', theme),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildModeButton('Email', 'email', theme),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  if (_loginMode == 'phone') ...[
                    _buildCountrySelector(theme),
                    const SizedBox(height: 16),
                    _buildPhoneInput(theme),
                    const SizedBox(height: 24),
                    if (!_isOtpSent) ...[
                      LoadingButton(isLoading: authState == AuthState.loading, onPressed: _sendOtp, label: 'Send Verification Code', icon: Icons.send_rounded),
                    ] else ...[
                      _buildOtpInput(theme),
                      const SizedBox(height: 24),
                      LoadingButton(isLoading: authState == AuthState.loading, onPressed: _verifyOtp, label: 'Verify & Login', icon: Icons.login_rounded),
                      const SizedBox(height: 12),
                      TextButton.icon(
                        onPressed: authState == AuthState.loading ? null : () { _otpController.clear(); _sendOtp(); },
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Resend Code'),
                      ),
                    ],
                  ] else ...[
                    // Email login
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        hintText: 'you@example.com',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Email is required';
                        if (!value.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: '••••••••',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
                          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                        ),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Password is required';
                        if (value.length < 6) return 'Minimum 6 characters';
                        return null;
                      },
                      onFieldSubmitted: (_) => _emailLogin(),
                    ),
                    const SizedBox(height: 24),
                    LoadingButton(isLoading: _isLoading, onPressed: _emailLogin, label: 'Sign In with Email', icon: Icons.login_rounded),
                  ],

                  if (authNotifier.errorMessage != null || _errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: theme.colorScheme.errorContainer, borderRadius: BorderRadius.circular(12)),
                      child: Row(children: [
                        Icon(Icons.error_outline, color: theme.colorScheme.error),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_errorMessage ?? authNotifier.errorMessage!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error))),
                      ]),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Signup link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account?", style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      TextButton(
                        onPressed: () => context.go('/signup'),
                        child: const Text('Sign Up'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Row(children: [const Expanded(child: Divider()), Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('Secure login', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant))), const Expanded(child: Divider())]),
                  const SizedBox(height: 8),
                  Icon(Icons.lock_outline, size: 16, color: theme.colorScheme.onSurfaceVariant),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton(String label, String mode, ThemeData theme) {
    final isSelected = _loginMode == mode;
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _loginMode = mode;
          _isOtpSent = false;
          _errorMessage = null;
        });
      },
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? theme.colorScheme.primaryContainer : null,
        foregroundColor: isSelected ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onSurface,
        side: BorderSide(color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline),
      ),
      child: Text(label),
    );
  }

  Widget _buildCountrySelector(ThemeData theme) {
    return DropdownButtonFormField<String>(
      value: _selectedCountry,
      decoration: InputDecoration(labelText: 'Country', prefixIcon: const Icon(Icons.public), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
      items: AppConstants.countries.entries.map((entry) => DropdownMenuItem(value: entry.key, child: Text('${entry.value} (${AppConstants.countryPhonePrefix[entry.key]})'))).toList(),
      onChanged: (value) { if (value != null) setState(() => _selectedCountry = value); },
    );
  }

  Widget _buildPhoneInput(ThemeData theme) {
    final prefix = AppConstants.countryPhonePrefix[_selectedCountry] ?? '+254';
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      maxLength: 12,
      decoration: InputDecoration(labelText: 'Phone Number', hintText: '712 345 678', prefixText: '$prefix ', prefixIcon: const Icon(Icons.phone_android), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), counterText: ''),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter your phone number';
        final fullPhone = '$prefix$value';
        if (!PhoneValidator.isValid(fullPhone, _selectedCountry)) return 'Please enter a valid ${AppConstants.countries[_selectedCountry]} phone number';
        return null;
      },
    );
  }

  Widget _buildOtpInput(ThemeData theme) {
    return TextFormField(
      controller: _otpController,
      keyboardType: TextInputType.number,
      maxLength: 6,
      decoration: InputDecoration(
        labelText: 'Verification Code', hintText: '000000', prefixIcon: const Icon(Icons.pin),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)), counterText: '',
        helperText: 'Sent to ${AppConstants.countryPhonePrefix[_selectedCountry]} ${_phoneController.text}',
      ),
      validator: (value) {
        if (value == null || value.isEmpty) return 'Please enter the verification code';
        if (value.length != 6) return 'Please enter a 6-digit code';
        return null;
      },
      onChanged: (value) { if (value.length == 6) _verifyOtp(); },
    );
  }

  void _sendOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      final prefix = AppConstants.countryPhonePrefix[_selectedCountry] ?? '+254';
      final fullPhone = PhoneValidator.normalize('$prefix${_phoneController.text}', _selectedCountry);
      ref.read(authNotifierProvider.notifier).sendOTP(fullPhone).then((_) {
        if (ref.read(authNotifierProvider) == AuthState.codeSent) {
          setState(() => _isOtpSent = true);
        }
      });
    }
  }

  void _verifyOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      ref.read(authNotifierProvider.notifier).verifyCode(_otpController.text);
    }
  }

  Future<void> _emailLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null && mounted) {
        context.go('/');
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        _isLoading = false;
        if (e.code == 'user-not-found') {
          _errorMessage = 'No account found with this email. Please sign up.';
        } else if (e.code == 'wrong-password') {
          _errorMessage = 'Incorrect password. Please try again.';
        } else if (e.code == 'invalid-email') {
          _errorMessage = 'Please enter a valid email address.';
        } else if (e.code == 'user-disabled') {
          _errorMessage = 'This account has been disabled.';
        } else {
          _errorMessage = 'Login failed. Please try again.';
        }
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'An unexpected error occurred. Please try again.';
      });
    }
  }
}