import 'package:farmatrade/screens/login_screen/login_screen.dart';
import 'package:flutter/material.dart';

class CreateAccountOtpSuccessScreen extends StatelessWidget {
  final String contactInfo;

  const CreateAccountOtpSuccessScreen({
    super.key,
    this.contactInfo = 'your email address',
  });

  static const Color primaryButtonColor = Color(0xFF232A34);
  static const Color navyTextColor = Color(0xFF142A4B);
  static const Color verifiedGreenColor = Color(0xFF2E9D60);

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
                              'assets/images/create_account_flow/verified.png',
                              height: 150,
                              fit: BoxFit.contain,
                            ),

                            const SizedBox(height: 18),

                            const Text(
                              'Account',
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
                                'Verified!',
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
                              'Your email address has been\n'
                              'successfully verified.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.5,
                                fontWeight: FontWeight.w600,
                                color: navyTextColor,
                              ),
                            ),

                            const SizedBox(height: 28),

                            _buildSuccessDetailsCard(),

                            const SizedBox(height: 28),

                            // Continue To FarmaTrade button
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                    (route) => false,
                                  );
                                },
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
                                      'Continue To FarmaTrade',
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

  Widget _buildSuccessDetailsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FDF9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD1FAE5)),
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
              color: Color(0xFFDDF5E8),
            ),
            padding: const EdgeInsets.all(5),
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF3FA46A),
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
                          color: const Color(0xFF3FA46A),
                          width: 1.2,
                        ),
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 8.5,
                        color: Color(0xFF3FA46A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Container(width: 1, height: 40, color: const Color(0xFFBBE7CE)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Email Verified',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: navyTextColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  contactInfo,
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
              color: const Color(0xFFE2F7EA),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle, size: 14, color: verifiedGreenColor),
                SizedBox(width: 5),
                Text(
                  'Verified',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: verifiedGreenColor,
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
