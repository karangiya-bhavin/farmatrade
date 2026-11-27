import 'package:farmatrade/screens/login_screen/login_screen.dart';
import 'package:farmatrade/screens/onboarding_screen/onboarding_3.dart';
import 'package:flutter/material.dart';

class Onboarding2 extends StatelessWidget {
  const Onboarding2({super.key});

  static const Color backgroundColor = Color(0xFFFBFCFF);
  static const Color primaryColor = Color(0xFF292F37);
  static const Color purpleColor = Color(0xFF7029E8);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ---------------- TOP HEADER ----------------
            Padding(
              padding: const EdgeInsets.only(left: 26, right: 30, top: 12),
              child: Row(
                children: [
                  // Logo + Wordmark
                  Expanded(
                    child: Image.asset(
                      'assets/images/logo_with_word_mark/logo_with_word_mark.png',
                      height: 50,
                      alignment: Alignment.centerLeft,
                      fit: BoxFit.contain,
                    ),
                  ),

                  // Skip Button
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 24,
                        color: Color(0xFF898D95),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---------------- MAIN CONTENT ----------------
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 28),

                    // Center Hero Image
                    Center(
                      child: Container(
                        width: screenWidth,
                        height: screenWidth,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(32),
                          child: Image.asset(
                            'assets/images/onboarding_screen/hero_2.png',
                            width: screenWidth,
                            height: screenWidth,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Heading
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 38),
                      child: Text(
                        'Your harvest.\nMore opportunities.',
                        style: TextStyle(
                          fontSize: 29,
                          height: 1.22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF252B34),
                          letterSpacing: -0.7,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Description
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 44),
                      child: Text(
                        'List your crops, connect with buyers, and find'
                        'better opportunities for your harvest.',
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.35,
                          color: Color(0xFF7C828B),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),

                    const SizedBox(height: 42),

                    // Fresh - Direct - Trusted
                    Center(
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 16,
                        children: const [
                          Text(
                            'LIST',
                            style: TextStyle(
                              color: Color(0xFFFF741C),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '•',
                            style: TextStyle(
                              color: Color(0xFFFF2E91),
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'CONNECT',
                            style: TextStyle(
                              color: Color(0xFFE12AE8),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '•',
                            style: TextStyle(
                              color: Color(0xFF7029E8),
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'GROW',
                            style: TextStyle(
                              color: Color(0xFF5948FF),
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // ---------------- BOTTOM SECTION ----------------
            Padding(
              padding: const EdgeInsets.only(left: 34, right: 34, bottom: 30),
              child: Column(
                children: [
                  // Next Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Onboarding3(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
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
                            'Next',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 12),
                          Icon(Icons.arrow_forward, size: 23),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Page Indicators
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildInactiveIndicator(),
                      const SizedBox(width: 10),
                      _buildActiveIndicator(),
                      const SizedBox(width: 10),
                      _buildInactiveIndicator(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveIndicator() {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF40B8), Color(0xFF7029E8)],
        ),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildInactiveIndicator() {
    return Container(
      width: 10,
      height: 10,
      decoration: const BoxDecoration(
        color: Color(0xFFDADCE0),
        shape: BoxShape.circle,
      ),
    );
  }
}
