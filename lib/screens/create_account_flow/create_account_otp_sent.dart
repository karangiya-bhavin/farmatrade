import 'dart:async';

import 'package:farmatrade/screens/create_account_flow/create_account_otp_incorect.dart';
import 'package:farmatrade/screens/create_account_flow/create_account_otp_successfull_and_account_created.dart';
import 'package:farmatrade/services/auth_service.dart';
import 'package:farmatrade/utils/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CreateAccountOtpSentScreen extends StatefulWidget {
  final String contactInfo;
  final AuthService? authService;

  const CreateAccountOtpSentScreen({
    super.key,
    this.contactInfo = 'your email address',
    this.authService,
  });

  @override
  State<CreateAccountOtpSentScreen> createState() =>
      _CreateAccountOtpSentScreenState();
}

class _CreateAccountOtpSentScreenState
    extends State<CreateAccountOtpSentScreen> {
  static const Color primaryColor = Color(0xFF292F37);
  static const Color textColor = Color(0xFF252B34);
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
      await _authService.resendSignupOtp(email: widget.contactInfo);
      if (!mounted) return;
      _startTimer();
      showAuthFeedback(
        context,
        'A new verification code was sent to your email.',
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
          'Unable to resend verification email: $error',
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
      await _authService.verifySignupOtp(
        email: widget.contactInfo,
        token: _otpCode,
      );
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) =>
              CreateAccountOtpSuccessScreen(contactInfo: widget.contactInfo),
        ),
      );
    } on AuthException catch (_) {
      if (!mounted) return;
      final didResend = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => CreateAccountOtpIncorrectScreen(
            contactInfo: widget.contactInfo,
            authService: _authService,
          ),
        ),
      );
      if (!mounted) return;
      for (final controller in _otpControllers) {
        controller.clear();
      }
      _focusNodes.first.requestFocus();
      if (didResend == true) {
        _startTimer();
      }
    } on Exception catch (error) {
      if (mounted) {
        showAuthFeedback(
          context,
          'Unable to verify email: $error',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FCFF),
      body: Stack(
        children: [
          // Bottom wave background image
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Image.asset(
              'assets/images/bottom_wave_images/wave_1.png',
              fit: BoxFit.fitWidth,
            ),
          ),

          // Right side farmer image
          Positioned(
            top: 155,
            right: 0,
            width: 175,
            child: Image.asset(
              'assets/images/create_account_flow/create_account_otp_sent_side_image.png',
              fit: BoxFit.contain,
            ),
          ),

          // Top logo and wordmark (same position as onboarding & login)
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

          // Hero text section
          Positioned(
            top: 122,
            left: 27,
            right: 175,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'OTP VERIFICATION',
                  style: TextStyle(
                    fontSize: 15,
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

                const SizedBox(height: 18),

                const Text(
                  'Verify Your\nAccount',
                  style: TextStyle(
                    fontSize: 30,
                    height: 1.18,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF142A4B),
                  ),
                ),

                const SizedBox(height: 14),

                const Text(
                  'We’ve sent a 6-digit verification\n'
                  'code to your email address',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: Color(0xFF547BAF),
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [
                    const Icon(
                      Icons.mail_outline,
                      size: 20,
                      color: Color(0xFF17385E),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.contactInfo,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF142A4B),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Main OTP white card
          Positioned(
            top: 372,
            left: 16,
            right: 16,
            bottom: 68,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
                child: Column(
                  children: [
                    const Text(
                      'Enter the 6-digit code sent to your email',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF7C828B),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // 6-digit OTP boxes
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

                    const SizedBox(height: 26),

                    // Timer and Resend OTP
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 21,
                          color: Colors.black87,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _formattedTimer,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(width: 14),
                        GestureDetector(
                          onTap: _secondsRemaining == 0 && !_isSubmitting
                              ? _handleResendOtp
                              : null,
                          child: Text(
                            'Resend OTP',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _secondsRemaining == 0
                                  ? purpleColor
                                  : purpleColor.withValues(alpha: 0.75),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // OR divider
                    const Row(
                      children: [
                        Expanded(
                          child: Divider(
                            color: Color(0xFF91ACD8),
                            thickness: 1.2,
                          ),
                        ),
                        SizedBox(width: 24),
                        Text(
                          'OR',
                          style: TextStyle(
                            color: Color(0xFF233B60),
                            fontSize: 13,
                          ),
                        ),
                        SizedBox(width: 24),
                        Expanded(
                          child: Divider(
                            color: Color(0xFF91ACD8),
                            thickness: 1.2,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    // Change email button
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: double.infinity,
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF4FB),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.mail_outline,
                              size: 20,
                              color: textColor,
                            ),
                            SizedBox(width: 14),
                            Text(
                              'Change email address',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w500,
                                color: textColor,
                              ),
                            ),
                            Spacer(),
                            Icon(
                              Icons.chevron_right,
                              size: 22,
                              color: textColor,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // Verify & Continue button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : _handleVerifyAndContinue,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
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
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Verify & Continue',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Icon(Icons.arrow_forward, size: 22),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOtpBox(int index) {
    return SizedBox(
      height: 54,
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
          color: textColor,
        ),
        decoration: InputDecoration(
          counterText: '',
          hintText: '${index + 1}',
          hintStyle: const TextStyle(
            fontSize: 16,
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
