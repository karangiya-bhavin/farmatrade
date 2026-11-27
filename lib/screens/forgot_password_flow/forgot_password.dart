import 'package:farmatrade/screens/forgot_password_flow/forgot_password_otp_sent.dart';
import 'package:farmatrade/screens/login_screen/login_screen.dart';
import 'package:farmatrade/services/auth_service.dart';
import 'package:farmatrade/utils/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPasswordScreen extends StatefulWidget {
  final String? initialEmail;
  final AuthService? authService;

  const ForgotPasswordScreen({super.key, this.initialEmail, this.authService});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const Color primaryButtonColor = Color(0xFF232A34);
  static const Color navyTextColor = Color(0xFF142A4B);
  static const Color subtitleBlueColor = Color(0xFF547BAF);
  static const Color borderColor = Color(0xFFD3E0F3);

  late final TextEditingController _emailController = TextEditingController(
    text: widget.initialEmail ?? '',
  );
  bool _isSubmitting = false;
  bool _hasValidated = false;
  String? _emailError;

  late final AuthService _authService =
      widget.authService ?? SupabaseAuthService();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSendOtp() async {
    final email = _emailController.text.trim();
    setState(() {
      _hasValidated = true;
      _emailError = isValidEmailAddress(email)
          ? null
          : 'Enter a valid email address';
    });
    if (_emailError != null) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _authService.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      showAuthFeedback(
        context,
        'Password reset code sent. Check your email.',
        isSuccess: true,
      );
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ForgotPasswordOtpSentScreen(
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
          'Unable to send reset email: $error',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _handleBackToLogin() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LoginScreen(authService: _authService),
        ),
      );
    }
  }

  void _onEmailChanged(String value) {
    if (_hasValidated) {
      setState(() {
        _emailError = isValidEmailAddress(value.trim())
            ? null
            : 'Enter a valid email address';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FCFF),
      body: Stack(
        children: [
          // Subtle top-right lavender accent
          Positioned(
            top: -45,
            right: -45,
            child: IgnorePointer(
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFEDE9FE).withValues(alpha: 0.75),
                ),
              ),
            ),
          ),

          // Bottom wave background image
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Image.asset(
                'assets/images/bottom_wave_images/wave_2.png',
                fit: BoxFit.fitWidth,
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top logo and wordmark
                Padding(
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

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 40, 22, 90),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Hero row: heading + forgot_password.png illustration
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'FORGOT PASSWORD',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.4,
                                      color: navyTextColor,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Container(
                                    width: 74,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFFFF35B7),
                                          Color(0xFF7554FF),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  const Text(
                                    'Reset Your',
                                    style: TextStyle(
                                      fontSize: 28,
                                      height: 1.15,
                                      fontWeight: FontWeight.w800,
                                      color: navyTextColor,
                                    ),
                                  ),

                                  ShaderMask(
                                    blendMode: BlendMode.srcIn,
                                    shaderCallback: (bounds) =>
                                        const LinearGradient(
                                          colors: [
                                            Color(0xFFFF6B3D),
                                            Color(0xFFFF2D92),
                                            Color(0xFF7029E8),
                                          ],
                                        ).createShader(bounds),
                                    child: const Text(
                                      'Password',
                                      style: TextStyle(
                                        fontSize: 29,
                                        height: 1.15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  const Text(
                                    'No worries! Enter your email\n'
                                    'address and we\'ll send you an\n'
                                    'OTP to reset your password.',
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.45,
                                      fontWeight: FontWeight.w500,
                                      color: subtitleBlueColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(width: 8),

                            Image.asset(
                              'assets/images/forgot_password_flow/forgot_password.png',
                              width: 135,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Main white card
                        Container(
                          padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                            boxShadow: [
                              BoxShadow(
                                color: navyTextColor.withValues(alpha: 0.08),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Text(
                                  'Email Address',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: navyTextColor,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              TextField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                onChanged: _onEmailChanged,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: navyTextColor,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Enter your email address',
                                  hintStyle: TextStyle(
                                    fontSize: 14,
                                    color: subtitleBlueColor.withValues(
                                      alpha: 0.85,
                                    ),
                                  ),
                                  prefixIcon: const Icon(
                                    Icons.mail_outline_rounded,
                                    color: Color(0xFF6B7280),
                                    size: 21,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 15,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: BorderSide(
                                      color: _emailError != null
                                          ? authErrorColor
                                          : _hasValidated &&
                                                _emailController.text.isNotEmpty
                                          ? authSuccessColor
                                          : borderColor,
                                      width: 1.2,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: Color(0xFF7029E8),
                                      width: 1.5,
                                    ),
                                  ),
                                  errorText: _emailError,
                                  errorStyle: const TextStyle(
                                    color: authErrorColor,
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: authErrorColor,
                                      width: 1.2,
                                    ),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                    borderSide: const BorderSide(
                                      color: authErrorColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  suffixIcon:
                                      _hasValidated &&
                                          _emailError == null &&
                                          _emailController.text.isNotEmpty
                                      ? const Icon(
                                          Icons.check_circle,
                                          color: authSuccessColor,
                                        )
                                      : null,
                                ),
                              ),

                              const SizedBox(height: 22),

                              // Send OTP button
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _handleSendOtp,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryButtonColor,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: _isSubmitting
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              'Send OTP',
                                              style: TextStyle(
                                                fontSize: 15.5,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(width: 10),
                                            Icon(Icons.arrow_forward, size: 20),
                                          ],
                                        ),
                                ),
                              ),

                              const SizedBox(height: 22),

                              // OR divider
                              const Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: Color(0xFF91ACD8),
                                      thickness: 1,
                                    ),
                                  ),
                                  SizedBox(width: 18),
                                  Text(
                                    'OR',
                                    style: TextStyle(
                                      color: navyTextColor,
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  SizedBox(width: 18),
                                  Expanded(
                                    child: Divider(
                                      color: Color(0xFF91ACD8),
                                      thickness: 1,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 22),

                              // Back to Login button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: OutlinedButton(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _handleBackToLogin,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: navyTextColor,
                                    side: const BorderSide(
                                      color: Color(0xFF6B7280),
                                      width: 1.2,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                  ),
                                  child: const Text(
                                    'Back to Login',
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Bottom security notice
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.verified_user_outlined,
                              size: 26,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 1,
                              height: 28,
                              color: const Color(0xFFCBD5E1),
                            ),
                            const SizedBox(width: 12),
                            const Flexible(
                              child: Text(
                                'Your information is safe and secure\n'
                                'with us.',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  height: 1.4,
                                  fontWeight: FontWeight.w500,
                                  color: subtitleBlueColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
