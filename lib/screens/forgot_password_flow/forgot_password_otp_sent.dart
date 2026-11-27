import 'dart:async';

import 'package:farmatrade/screens/forgot_password_flow/forgot_password_otp_incorect.dart';
import 'package:farmatrade/screens/forgot_password_flow/forgot_password_otp_verified_successfully.dart';
import 'package:farmatrade/screens/login_screen/login_screen.dart';
import 'package:farmatrade/services/auth_service.dart';
import 'package:farmatrade/utils/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ForgotPasswordOtpSentScreen extends StatefulWidget {
  final String contactInfo;
  final AuthService? authService;

  const ForgotPasswordOtpSentScreen({
    super.key,
    this.contactInfo = 'your email address',
    this.authService,
  });

  @override
  State<ForgotPasswordOtpSentScreen> createState() =>
      _ForgotPasswordOtpSentScreenState();
}

class _ForgotPasswordOtpSentScreenState
    extends State<ForgotPasswordOtpSentScreen> {
  static const Color primaryButtonColor = Color(0xFF232A34);
  static const Color navyTextColor = Color(0xFF142A4B);
  static const Color subtitleBlueColor = Color(0xFF547BAF);
  static const Color purpleColor = Color(0xFF7029E8);

  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  int _secondsRemaining = 45;
  Timer? _countdownTimer;
  bool _isSubmitting = false;

  late final AuthService _authService =
      widget.authService ?? SupabaseAuthService();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _countdownTimer?.cancel();
    setState(() {
      _secondsRemaining = 45;
    });
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    for (final controller in _otpControllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  String get _formattedTimer {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get _otpCode => _otpControllers.map((c) => c.text).join();

  Future<void> _handleResendOtp() async {
    if (_secondsRemaining > 0 || _isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await _authService.sendPasswordResetEmail(email: widget.contactInfo);
      if (!mounted) return;
      _startTimer();
      showAuthFeedback(
        context,
        'A new password reset code was sent to your email.',
        isSuccess: true,
      );
    } on AuthException catch (error) {
      if (mounted) {
        showAuthFeedback(context, error.message, isSuccess: false);
      }
    } on Exception catch (error) {
      if (mounted) {
        showAuthFeedback(
          context,
          'Unable to resend reset OTP: $error',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _handleVerifyAndContinue() async {
    if (_otpCode.length < 6) {
      showAuthFeedback(
        context,
        'Enter all 6 digits of the verification code.',
        isSuccess: false,
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await _authService.verifyRecoveryOtp(
        email: widget.contactInfo,
        token: _otpCode,
      );
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ForgotPasswordOtpVerifiedScreen(authService: _authService),
        ),
      );
    } on AuthException catch (_) {
      if (!mounted) return;
      await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ForgotPasswordOtpIncorrectScreen(authService: _authService),
        ),
      );
      if (!mounted) return;
      for (final controller in _otpControllers) {
        controller.clear();
      }
      _focusNodes.first.requestFocus();
    } on Exception catch (error) {
      if (mounted) {
        showAuthFeedback(
          context,
          'Unable to verify OTP: $error',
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
                        // Hero row: heading + forgot_password_otp_sent.png
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'OTP VERIFICATION',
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
                                    'Enter the',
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
                                      'OTP Code',
                                      style: TextStyle(
                                        fontSize: 29,
                                        height: 1.15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 12),

                                  const Text(
                                    'We\'ve sent a 6-digit OTP to\n'
                                    'your email address',
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.45,
                                      fontWeight: FontWeight.w500,
                                      color: subtitleBlueColor,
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

                            Image.asset(
                              'assets/images/forgot_password_flow/forgot_password_otp_sent.png',
                              width: 135,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Main white OTP card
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
                                  'Enter OTP',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: navyTextColor,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // 6-digit OTP boxes
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(6, (index) {
                                  return Expanded(
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                        left: index == 0 ? 0 : 4,
                                        right: index == 5 ? 0 : 4,
                                      ),
                                      child: _buildOtpBox(index),
                                    ),
                                  );
                                }),
                              ),

                              const SizedBox(height: 24),

                              // Timer and Resend OTP
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.access_time,
                                    size: 21,
                                    color: purpleColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _formattedTimer,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: navyTextColor,
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  GestureDetector(
                                    onTap:
                                        _secondsRemaining == 0 && !_isSubmitting
                                        ? _handleResendOtp
                                        : null,
                                    child: Text(
                                      'Resend OTP',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: _secondsRemaining == 0
                                            ? purpleColor
                                            : purpleColor.withValues(
                                                alpha: 0.75,
                                              ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              // Verify & Continue button
                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton(
                                  onPressed: _isSubmitting
                                      ? null
                                      : _handleVerifyAndContinue,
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
                                              'Verify & Continue',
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

  Widget _buildOtpBox(int index) {
    return SizedBox(
      height: 52,
      child: TextField(
        controller: _otpControllers[index],
        focusNode: _focusNodes[index],
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: navyTextColor,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: '${index + 1}',
          hintStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF9CA3AF),
          ),
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF8C929C), width: 1.2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: purpleColor, width: 1.6),
          ),
        ),
        onChanged: (value) {
          if (value.isNotEmpty && index < 5) {
            _focusNodes[index + 1].requestFocus();
          } else if (value.isEmpty && index > 0) {
            _focusNodes[index - 1].requestFocus();
          }
        },
      ),
    );
  }
}
