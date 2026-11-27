import 'package:farmatrade/screens/forgot_password_flow/forgot_password_updated_successfuly.dart';
import 'package:farmatrade/screens/login_screen/login_screen.dart';
import 'package:farmatrade/services/auth_service.dart';
import 'package:farmatrade/utils/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPasswordUpdateScreen extends StatefulWidget {
  final AuthService? authService;
  final VoidCallback? onPasswordUpdated;

  const ForgotPasswordUpdateScreen({
    super.key,
    this.authService,
    this.onPasswordUpdated,
  });

  @override
  State<ForgotPasswordUpdateScreen> createState() =>
      _ForgotPasswordUpdateScreenState();
}

class _ForgotPasswordUpdateScreenState
    extends State<ForgotPasswordUpdateScreen> {
  static const Color primaryButtonColor = Color(0xFF232A34);
  static const Color navyTextColor = Color(0xFF142A4B);
  static const Color subtitleBlueColor = Color(0xFF547BAF);
  static const Color borderColor = Color(0xFFD3E0F3);
  static const Color requirementGreenColor = Color(0xFF53A873);

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;
  bool _hasSubmitted = false;
  String? _passwordError;
  String? _confirmPasswordError;

  late final AuthService _authService =
      widget.authService ?? SupabaseAuthService();

  bool get _hasMinLength => _passwordController.text.length >= 8;
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_passwordController.text);
  bool get _hasLowercase => RegExp(r'[a-z]').hasMatch(_passwordController.text);
  bool get _hasDigit => RegExp(r'[0-9]').hasMatch(_passwordController.text);

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    setState(() {
      _hasSubmitted = true;
      _passwordError =
          !_hasMinLength || !_hasUppercase || !_hasLowercase || !_hasDigit
          ? 'Meet all password requirements'
          : null;
      _confirmPasswordError = _confirmPasswordController.text.isEmpty
          ? 'Confirm your password'
          : _passwordController.text != _confirmPasswordController.text
          ? 'Passwords do not match'
          : null;
    });
    if (_passwordError != null || _confirmPasswordError != null) {
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _authService.updatePassword(newPassword: _passwordController.text);
      if (!mounted) return;
      if (widget.onPasswordUpdated != null) {
        widget.onPasswordUpdated!();
      } else {
        await Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ForgotPasswordUpdatedSuccessScreen(authService: _authService),
          ),
        );
      }
    } on AuthException catch (error) {
      if (mounted) {
        showAuthFeedback(context, error.message, isSuccess: false);
      }
    } on Exception catch (error) {
      if (mounted) {
        showAuthFeedback(
          context,
          'Unable to update password: $error',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _handleBackToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => LoginScreen(authService: _authService),
      ),
      (route) => false,
    );
  }

  void _onPasswordChanged(String value) {
    setState(() {
      if (_hasSubmitted) {
        _passwordError =
            !_hasMinLength || !_hasUppercase || !_hasLowercase || !_hasDigit
            ? 'Meet all password requirements'
            : null;
        if (_confirmPasswordController.text.isNotEmpty) {
          _confirmPasswordError = _confirmPasswordController.text == value
              ? null
              : 'Passwords do not match';
        }
      }
    });
  }

  void _onConfirmPasswordChanged(String value) {
    setState(() {
      if (_hasSubmitted) {
        _confirmPasswordError = value.isEmpty
            ? 'Confirm your password'
            : value == _passwordController.text
            ? null
            : 'Passwords do not match';
      }
    });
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
                'assets/images/bottom_wave_images/wave_3.png',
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
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 84),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Hero row: heading + password_update.png
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'CREATE NEW PASSWORD',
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
                                    'Set a Strong',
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
                                    'Your new password should be\n'
                                    'strong, secure and easy for you\n'
                                    'to remember',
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
                              'assets/images/forgot_password_flow/password_update.png',
                              width: 135,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // Main white card
                        Container(
                          padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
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
                                  'New Password',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: navyTextColor,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              _buildPasswordField(
                                controller: _passwordController,
                                hintText: 'Enter your new password',
                                obscureText: _obscurePassword,
                                errorText: _passwordError,
                                isValid:
                                    _hasSubmitted &&
                                    _passwordError == null &&
                                    _passwordController.text.isNotEmpty,
                                onChanged: _onPasswordChanged,
                                onToggleVisibility: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),

                              const SizedBox(height: 18),

                              const Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: Text(
                                  'Confirm Password',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: navyTextColor,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 10),

                              _buildPasswordField(
                                controller: _confirmPasswordController,
                                hintText: 'Confirm your new password',
                                obscureText: _obscureConfirmPassword,
                                errorText: _confirmPasswordError,
                                isValid:
                                    _hasSubmitted &&
                                    _confirmPasswordError == null &&
                                    _confirmPasswordController.text.isNotEmpty,
                                onChanged: _onConfirmPasswordChanged,
                                onToggleVisibility: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),

                              const SizedBox(height: 18),

                              // Password requirements box
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3F7FD),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFDCE6F5),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Row(
                                      children: [
                                        Icon(
                                          Icons.verified_user_rounded,
                                          size: 20,
                                          color: requirementGreenColor,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          'Password must contain:',
                                          style: TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.w700,
                                            color: navyTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    _buildRequirementRow(
                                      'At least 8 characters',
                                      _hasMinLength,
                                    ),
                                    const SizedBox(height: 6),
                                    _buildRequirementRow(
                                      'One uppercase letter (A-Z)',
                                      _hasUppercase,
                                    ),
                                    const SizedBox(height: 6),
                                    _buildRequirementRow(
                                      'One lowercase letter (a-z)',
                                      _hasLowercase,
                                    ),
                                    const SizedBox(height: 6),
                                    _buildRequirementRow(
                                      'One number (0-9)',
                                      _hasDigit,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 22),

                              // Reset Password button
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _handleResetPassword,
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
                                              'Reset Password',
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

                              const SizedBox(height: 14),

                              // Back to Login button
                              SizedBox(
                                width: double.infinity,
                                height: 48,
                                child: OutlinedButton(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _handleBackToLogin,
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: navyTextColor,
                                    side: const BorderSide(
                                      color: Color(0xFFD3E0F3),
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

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hintText,
    required bool obscureText,
    required String? errorText,
    required bool isValid,
    required ValueChanged<String> onChanged,
    required VoidCallback onToggleVisibility,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14.5, color: navyTextColor),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          fontSize: 14,
          color: subtitleBlueColor.withValues(alpha: 0.85),
        ),
        prefixIcon: const Icon(
          Icons.lock_outline_rounded,
          color: Color(0xFF6B7280),
          size: 21,
        ),
        suffixIcon: IconButton(
          onPressed: onToggleVisibility,
          icon: Icon(
            obscureText
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: const Color(0xFF6B7280),
            size: 21,
          ),
        ),
        errorText: errorText,
        errorStyle: const TextStyle(color: authErrorColor),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: authErrorColor, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: authErrorColor, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(
            color: isValid ? authSuccessColor : borderColor,
            width: 1.2,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF7029E8), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildRequirementRow(String text, bool isMet) {
    final color = isMet ? requirementGreenColor : const Color(0xFF6B7280);
    return Padding(
      padding: const EdgeInsets.only(left: 28),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            size: 16,
            color: isMet ? requirementGreenColor : const Color(0xFF9CA3AF),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: isMet ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
