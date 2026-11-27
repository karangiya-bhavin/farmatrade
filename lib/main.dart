import 'package:farmatrade/screens/create_account_flow/create_account.dart';
import 'package:farmatrade/screens/create_account_flow/create_account_otp_incorect.dart';
import 'package:farmatrade/screens/create_account_flow/create_account_otp_sent.dart';
import 'package:farmatrade/screens/create_account_flow/create_account_otp_successfull_and_account_created.dart';
import 'package:farmatrade/screens/forgot_password_flow/forgot_password.dart';
import 'package:farmatrade/screens/forgot_password_flow/forgot_password_otp_incorect.dart';
import 'package:farmatrade/screens/forgot_password_flow/forgot_password_otp_sent.dart';
import 'package:farmatrade/screens/forgot_password_flow/forgot_password_otp_verified_successfully.dart';
import 'package:farmatrade/screens/forgot_password_flow/forgot_password_update.dart';
import 'package:farmatrade/screens/forgot_password_flow/forgot_password_updated_successfuly.dart';
import 'package:farmatrade/screens/login_screen/login_screen.dart';
import 'package:farmatrade/screens/onboarding_screen/onboarding_1.dart';
import 'package:farmatrade/screens/onboarding_screen/onboarding_2.dart';
import 'package:farmatrade/screens/onboarding_screen/onboarding_3.dart';
import 'package:farmatrade/screens/splash_screen/splash_screen.dart';
import 'package:farmatrade/screens/user_flow/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://ufmgllzasybjwcentafi.supabase.co',
  );
  const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_CVjUstul3Ge6jvO2k6EUrQ_vLwJJR54',
  );
  final isSupabaseConfigured =
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;

  if (isSupabaseConfigured) {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    );
  }

  runApp(MainApp(isSupabaseConfigured: isSupabaseConfigured));
}

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.isSupabaseConfigured = false});

  final bool isSupabaseConfigured;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: isSupabaseConfigured
          ? const SplashScreen()
          : const SupabaseConfigurationScreen(),
      routes: {
        '/onboarding1': (context) => const Onboarding1(),
        '/onboarding2': (context) => const Onboarding2(),
        '/onboarding3': (context) => const Onboarding3(),
        '/login': (context) => const LoginScreen(),
        '/create_account': (context) => const CreateAccountScreen(),
        '/create_account_otp_sent': (context) =>
            const CreateAccountOtpSentScreen(),
        '/create_account_otp_incorrect': (context) =>
            const CreateAccountOtpIncorrectScreen(),
        '/create_account_otp_success': (context) =>
            const CreateAccountOtpSuccessScreen(),
        '/forgot_password': (context) => const ForgotPasswordScreen(),
        '/forgot_password_otp_sent': (context) =>
            const ForgotPasswordOtpSentScreen(),
        '/forgot_password_otp_incorrect': (context) =>
            const ForgotPasswordOtpIncorrectScreen(),
        '/forgot_password_otp_verified': (context) =>
            const ForgotPasswordOtpVerifiedScreen(),
        '/forgot_password_update': (context) =>
            const ForgotPasswordUpdateScreen(),
        '/forgot_password_updated_successfully': (context) =>
            const ForgotPasswordUpdatedSuccessScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}

class SupabaseConfigurationScreen extends StatelessWidget {
  const SupabaseConfigurationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off_outlined, size: 48),
                SizedBox(height: 16),
                Text(
                  'Supabase is not configured',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 12),
                Text(
                  'Run the app with SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY '
                  'dart-defines. See README.md for setup instructions.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
