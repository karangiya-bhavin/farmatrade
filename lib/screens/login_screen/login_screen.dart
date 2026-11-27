import 'package:farmatrade/screens/create_account_flow/create_account.dart';
import 'package:farmatrade/screens/forgot_password_flow/forgot_password.dart';
import 'package:farmatrade/screens/user_flow/home_screen.dart';
import 'package:farmatrade/services/auth_service.dart';
import 'package:farmatrade/utils/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.authService});

  final AuthService? authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool obscurePassword = true;
  bool agreeToTerms = false;
  bool isSubmitting = false;
  bool _hasValidated = false;
  String? _emailError;
  String? _passwordError;
  String? _termsError;

  late final AuthService _authService =
      widget.authService ?? SupabaseAuthService();

  static const Color primaryColor = Color(0xFF292F37);
  static const Color textColor = Color(0xFF252B34);
  static const Color hintColor = Color(0xFF547BAF);
  static const Color borderColor = Color(0xFFD3E0F3);

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = emailController.text.trim();
    setState(() {
      _hasValidated = true;
      _emailError = isValidEmailAddress(email)
          ? null
          : 'Enter a valid email address';
      _passwordError = passwordController.text.isEmpty
          ? 'Enter your password'
          : null;
      _termsError = agreeToTerms ? null : 'Please accept the terms to continue';
    });
    if (_emailError != null || _passwordError != null || _termsError != null) {
      return;
    }

    setState(() => isSubmitting = true);
    try {
      await _authService.signIn(
        email: email,
        password: passwordController.text,
      );
      if (!mounted) return;
      showAuthFeedback(context, 'Logged in successfully', isSuccess: true);
      await Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
        (route) => false,
      );
    } on AuthException catch (error) {
      if (mounted) {
        showAuthFeedback(context, error.message, isSuccess: false);
      }
    } on Exception catch (error) {
      if (mounted) {
        showAuthFeedback(context, 'Unable to log in: $error', isSuccess: false);
      }
    } finally {
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  void _handleForgotPassword() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ForgotPasswordScreen(
          initialEmail: emailController.text.trim(),
          authService: _authService,
        ),
      ),
    );
  }

  void _validateEmail(String value) {
    if (_hasValidated) {
      setState(() {
        _emailError = isValidEmailAddress(value.trim())
            ? null
            : 'Enter a valid email address';
      });
    }
  }

  void _validatePassword(String value) {
    if (_hasValidated) {
      setState(() {
        _passwordError = value.isEmpty ? 'Enter your password' : null;
      });
    }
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

          // Login card
          Positioned(
            top: 378,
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

                    const SizedBox(height: 14),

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
                      onChanged: _validateEmail,
                    ),

                    const SizedBox(height: 24),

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

                    const SizedBox(height: 14),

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
                      onChanged: _validatePassword,
                    ),

                    const SizedBox(height: 12),

                    // Forgot password
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: isSubmitting ? null : _handleForgotPassword,
                        child: const Text(
                          'Forgot password?',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFF3298),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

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

                    // Login button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isSubmitting ? null : _handleLogin,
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
                                    'Log in',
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

                    const SizedBox(height: 16),

                    // OR divider
                    Row(
                      children: [
                        const Expanded(
                          child: Divider(
                            color: Color(0xFF91ACD8),
                            thickness: 1.5,
                          ),
                        ),
                        const SizedBox(width: 24),
                        const Text(
                          'OR',
                          style: TextStyle(
                            color: Color(0xFF233B60),
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(width: 24),
                        const Expanded(
                          child: Divider(
                            color: Color(0xFF91ACD8),
                            thickness: 1.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Google login
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () {
                          // Add Google sign-in here
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: textColor,
                          side: const BorderSide(color: Color(0xFF979DA5)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/login_screen/icons/google_icon.png',
                              width: 22,
                              height: 22,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.g_mobiledata,
                                  size: 28,
                                  color: Colors.blue,
                                );
                              },
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Continue with Google',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Create account
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CreateAccountScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: textColor,
                          side: const BorderSide(color: Color(0xFF979DA5)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/login_screen/icons/user_icon.png',
                              width: 24,
                              height: 24,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Create a new account',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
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

          // Welcome text over background
          Positioned(
            top: 126,
            left: 27,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back',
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
                  'Good to\nsee you again!',
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF142A4B),
                  ),
                ),

                const SizedBox(height: 14),

                const Text(
                  'Log in to your account and\n'
                  'continue your farming\n'
                  'journey.',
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
