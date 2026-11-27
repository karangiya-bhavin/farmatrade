import 'package:farmatrade/screens/create_account_flow/create_account_otp_sent.dart';
import 'package:farmatrade/services/auth_service.dart';
import 'package:farmatrade/utils/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool agreeToTerms = false;
  bool isSubmitting = false;
  bool _hasValidated = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _confirmPasswordError;
  String? _termsError;

  late final AuthService _authService =
      widget.authService ?? SupabaseAuthService();

  static const Color primaryColor = Color(0xFF292F37);
  static const Color textColor = Color(0xFF252B34);
  static const Color hintColor = Color(0xFF547BAF);
  static const Color borderColor = Color(0xFFD3E0F3);

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateAccount() async {
    final email = emailController.text.trim();
    setState(() {
      _hasValidated = true;
      _nameError = _validateName(fullNameController.text);
      _emailError = isValidEmailAddress(email)
          ? null
          : 'Enter a valid email address';
      _passwordError = _validatePassword(passwordController.text);
      _confirmPasswordError = confirmPasswordController.text.isEmpty
          ? 'Confirm your password'
          : confirmPasswordController.text != passwordController.text
          ? 'Passwords do not match'
          : null;
      _termsError = agreeToTerms ? null : 'Please accept the terms to continue';
    });
    if (_nameError != null ||
        _emailError != null ||
        _passwordError != null ||
        _confirmPasswordError != null ||
        _termsError != null) {
      return;
    }

    setState(() => isSubmitting = true);
    try {
      final requiresEmailConfirmation = await _authService.signUp(
        fullName: fullNameController.text.trim(),
        email: email,
        password: passwordController.text,
      );
      if (!mounted) return;

      if (!requiresEmailConfirmation) {
        showAuthFeedback(
          context,
          'Account created. You can now log in.',
          isSuccess: true,
        );
        Navigator.pop(context);
        return;
      }

      showAuthFeedback(
        context,
        'Account created. Check your email for the verification code.',
        isSuccess: true,
      );
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CreateAccountOtpSentScreen(
            contactInfo: email,
            authService: _authService,
          ),
        ),
      );
    } on AuthException catch (error) {
      if (mounted) {
        showAuthFeedback(context, error.message, isSuccess: false);
      }
    } on Exception catch (error) {
      if (mounted) {
        showAuthFeedback(
          context,
          'Unable to create account: $error',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  String? _validateName(String value) {
    final name = value.trim();
    if (name.isEmpty) return 'Enter your full name';
    if (name.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _validatePassword(String value) {
    if (value.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'[a-z]').hasMatch(value) ||
        !RegExp(r'[0-9]').hasMatch(value)) {
      return 'Include uppercase, lowercase, and a number';
    }
    return null;
  }

  void _updateValidation(VoidCallback callback) {
    if (_hasValidated) setState(callback);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FCFF),
      body: Stack(
        children: [
          // Background hero image
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 415,
            child: Image.asset(
              'assets/images/login_screen/login_background.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          // Create account card
          Positioned(
            top: 355,
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.09),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(26, 28, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Full Name label
                    const Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Text(
                        'Full Name',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Full Name field
                    _buildInputField(
                      controller: fullNameController,
                      hintText: 'Enter your full name',
                      icon: Icons.person_outline,
                      keyboardType: TextInputType.name,
                      errorText: _nameError,
                      showValid:
                          _hasValidated &&
                          _nameError == null &&
                          fullNameController.text.trim().isNotEmpty,
                      onChanged: (_) => _updateValidation(() {
                        _nameError = _validateName(fullNameController.text);
                      }),
                    ),

                    const SizedBox(height: 18),

                    // Email label
                    const Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Text(
                        'Email',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Email field
                    _buildInputField(
                      controller: emailController,
                      hintText: 'Enter your email address',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      errorText: _emailError,
                      showValid:
                          _hasValidated &&
                          _emailError == null &&
                          emailController.text.isNotEmpty,
                      onChanged: (value) => _updateValidation(() {
                        _emailError = isValidEmailAddress(value.trim())
                            ? null
                            : 'Enter a valid email address';
                      }),
                    ),

                    const SizedBox(height: 18),

                    // Password label
                    const Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Text(
                        'Password',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Password field
                    _buildInputField(
                      controller: passwordController,
                      hintText: 'Enter your password',
                      icon: Icons.lock_outline,
                      obscureText: obscurePassword,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscurePassword = !obscurePassword;
                          });
                        },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: const Color(0xFF666666),
                          size: 23,
                        ),
                      ),
                      errorText: _passwordError,
                      showValid:
                          _hasValidated &&
                          _passwordError == null &&
                          passwordController.text.isNotEmpty,
                      onChanged: (_) => _updateValidation(() {
                        _passwordError = _validatePassword(
                          passwordController.text,
                        );
                        if (confirmPasswordController.text.isNotEmpty) {
                          _confirmPasswordError =
                              confirmPasswordController.text ==
                                  passwordController.text
                              ? null
                              : 'Passwords do not match';
                        }
                      }),
                    ),

                    const SizedBox(height: 18),

                    // Confirm Password label
                    const Padding(
                      padding: EdgeInsets.only(left: 10),
                      child: Text(
                        'Confirm Password',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: textColor,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Confirm Password field
                    _buildInputField(
                      controller: confirmPasswordController,
                      hintText: 'Enter your password',
                      icon: Icons.lock_outline,
                      obscureText: obscureConfirmPassword,
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            obscureConfirmPassword = !obscureConfirmPassword;
                          });
                        },
                        icon: Icon(
                          obscureConfirmPassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: const Color(0xFF666666),
                          size: 23,
                        ),
                      ),
                      errorText: _confirmPasswordError,
                      showValid:
                          _hasValidated &&
                          _confirmPasswordError == null &&
                          confirmPasswordController.text.isNotEmpty,
                      onChanged: (_) => _updateValidation(() {
                        _confirmPasswordError =
                            confirmPasswordController.text.isEmpty
                            ? 'Confirm your password'
                            : confirmPasswordController.text ==
                                  passwordController.text
                            ? null
                            : 'Passwords do not match';
                      }),
                    ),

                    const SizedBox(height: 16),

                    // Terms and conditions
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 30,
                          height: 30,
                          child: Checkbox(
                            value: agreeToTerms,
                            onChanged: (value) {
                              setState(() {
                                agreeToTerms = value ?? false;
                                if (agreeToTerms) _termsError = null;
                              });
                            },
                            activeColor: const Color(0xFF8B35FF),
                            side: const BorderSide(
                              color: Color(0xFF8B35FF),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF333333),
                              ),
                              children: [
                                TextSpan(text: 'I agree to the '),
                                TextSpan(
                                  text: 'Terms & Conditions',
                                  style: TextStyle(color: Color(0xFF8736FF)),
                                ),
                                TextSpan(text: ' and '),
                                TextSpan(
                                  text: 'Privacy Policy',
                                  style: TextStyle(color: Color(0xFF8736FF)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_termsError != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 40, top: 4),
                        child: Text(
                          _termsError!,
                          style: const TextStyle(
                            color: authErrorColor,
                            fontSize: 12,
                          ),
                        ),
                      ),

                    const SizedBox(height: 18),

                    // Create Account button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : _handleCreateAccount,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Create Account',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Icon(Icons.arrow_forward, size: 23),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Top logo and wordmark
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(left: 26, right: 30, top: 12),
              child: Align(
                alignment: Alignment.topLeft,
                child: Image.asset(
                  'assets/images/logo_with_word_mark/logo_with_word_mark.png',
                  height: 50,
                  fit: BoxFit.contain,
                  alignment: Alignment.centerLeft,
                ),
              ),
            ),
          ),

          // Join FarmaTrade text over background
          Positioned(
            top: 126,
            left: 27,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'JOIN FARMATRADE',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF17385E),
                  ),
                ),

                const SizedBox(height: 8),

                Container(
                  width: 76,
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF35B7), Color(0xFF7554FF)],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Create Your\nAccount',
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF142A4B),
                  ),
                ),

                const SizedBox(height: 14),

                const Text(
                  'Start your journey with us\n'
                  'and be part of a growing\n'
                  'farming community.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.45,
                    color: Color(0xFF547BAF),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
    String? errorText,
    bool showValid = false,
    ValueChanged<String>? onChanged,
  }) {
    final fieldColor = errorText != null
        ? authErrorColor
        : showValid
        ? authSuccessColor
        : borderColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 47,
          decoration: BoxDecoration(
            border: Border.all(color: fieldColor),
            borderRadius: BorderRadius.circular(15),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            obscureText: obscureText,
            onChanged: onChanged,
            style: const TextStyle(fontSize: 13, color: textColor),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: const TextStyle(fontSize: 12, color: hintColor),
              prefixIcon: Icon(icon, size: 24, color: const Color(0xFF666666)),
              suffixIcon:
                  suffixIcon ??
                  (showValid
                      ? const Icon(Icons.check_circle, color: authSuccessColor)
                      : null),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                vertical: 14,
                horizontal: 8,
              ),
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 5),
            child: Text(
              errorText,
              style: const TextStyle(color: authErrorColor, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
