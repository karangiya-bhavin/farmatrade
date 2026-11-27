import 'package:farmatrade/services/auth_service.dart';
import 'package:farmatrade/utils/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateAccountOtpIncorrectScreen extends StatefulWidget {
  final String contactInfo;
  final AuthService? authService;

  const CreateAccountOtpIncorrectScreen({
    super.key,
    this.contactInfo = 'your email address',
    this.authService,
  });

  @override
  State<CreateAccountOtpIncorrectScreen> createState() =>
      _CreateAccountOtpIncorrectScreenState();
}

class _CreateAccountOtpIncorrectScreenState
    extends State<CreateAccountOtpIncorrectScreen> {
  static const Color primaryButtonColor = Color(0xFF232A34);
  static const Color navyTextColor = Color(0xFF142A4B);
  static const Color linkBlueColor = Color(0xFF547BAF);
  static const Color errorRoseColor = Color(0xFFE11D48);

  bool _isResending = false;

  late final AuthService _authService =
      widget.authService ?? SupabaseAuthService();

  Future<void> _handleResendOtp() async {
    if (_isResending) return;
    setState(() => _isResending = true);
    try {
      await _authService.resendSignupOtp(email: widget.contactInfo);
      if (!mounted) return;
      showAuthFeedback(
        context,
        'A new verification code was sent to your email.',
        isSuccess: true,
      );
      Navigator.pop(context, true);
    } on AuthException catch (error) {
      if (mounted) {
        showAuthFeedback(context, error.message, isSuccess: false);
      }
    } on Exception catch (error) {
      if (mounted) {
        showAuthFeedback(
          context,
          'Unable to resend verification email: $error',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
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
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 90),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 110).clamp(
                            0,
                            double.infinity,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Image.asset(
                              'assets/images/create_account_flow/otp_incorrect.png',
                              height: 150,
                              fit: BoxFit.contain,
                            ),

                            const SizedBox(height: 18),

                            const Text(
                              'Incorrect',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 34,
                                height: 1.12,
                                fontWeight: FontWeight.w800,
                                color: navyTextColor,
                              ),
                            ),

                            ShaderMask(
                              blendMode: BlendMode.srcIn,
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [
                                  Color(0xFFFF6B3D),
                                  Color(0xFFFF2D92),
                                  Color(0xFF7029E8),
                                ],
                              ).createShader(bounds),
                              child: const Text(
                                'OTP!',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 36,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            const Text(
                              'The OTP you entered is incorrect.\n'
                              'Please check and try again',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.5,
                                fontWeight: FontWeight.w600,
                                color: navyTextColor,
                              ),
                            ),

                            const SizedBox(height: 28),

                            _buildFailureDetailsCard(),

                            const SizedBox(height: 28),

                            // Try Again button
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _isResending
                                    ? null
                                    : () => Navigator.pop(context, false),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryButtonColor,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Try Again',
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Icon(Icons.refresh, size: 20),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // Resend OTP link
                            TextButton(
                              onPressed: _isResending ? null : _handleResendOtp,
                              style: TextButton.styleFrom(
                                foregroundColor: linkBlueColor,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                              ),
                              child: _isResending
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: linkBlueColor,
                                      ),
                                    )
                                  : const Text(
                                      'Resend OTP',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: linkBlueColor,
                                        decoration: TextDecoration.underline,
                                        decorationColor: linkBlueColor,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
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

  Widget _buildFailureDetailsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8FA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFCE7F3)),
        boxShadow: [
          BoxShadow(
            color: navyTextColor.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFFDE8EF),
            ),
            padding: const EdgeInsets.all(5),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFFE91E5A),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.mail_outline_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  Positioned(
                    right: 7,
                    bottom: 7,
                    child: Container(
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFE91E5A),
                          width: 1.2,
                        ),
                      ),
                      child: const Icon(
                        Icons.close,
                        size: 8.5,
                        color: Color(0xFFE91E5A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Container(width: 1, height: 40, color: const Color(0xFFF3CEDB)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Email Verification',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: navyTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.contactInfo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: navyTextColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFDE8EF),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cancel, size: 14, color: errorRoseColor),
                SizedBox(width: 5),
                Text(
                  'OTP Failed',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: errorRoseColor,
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
