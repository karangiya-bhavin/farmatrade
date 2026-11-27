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
import 'package:farmatrade/screens/user_flow/home_screen.dart';
import 'package:farmatrade/services/auth_service.dart';
import 'package:farmatrade/utils/auth_feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _FakeAuthService implements AuthService {
  String? signedUpEmail;
  String? signedUpFullName;
  String? signedInEmail;
  String? resetEmail;
  String? verifiedEmail;
  String? verifiedToken;
  String? verifiedRecoveryEmail;
  String? verifiedRecoveryToken;
  String? updatedPassword;
  String? resentEmail;
  bool didSignOut = false;
  bool requiresEmailConfirmation = true;
  AuthException? verifyOtpError;

  @override
  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    signedUpFullName = fullName;
    signedUpEmail = email;
    return requiresEmailConfirmation;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    signedInEmail = email;
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    resetEmail = email;
  }

  @override
  Future<void> verifySignupOtp({
    required String email,
    required String token,
  }) async {
    verifiedEmail = email;
    verifiedToken = token;
    if (verifyOtpError != null) {
      throw verifyOtpError!;
    }
  }

  @override
  Future<void> verifyRecoveryOtp({
    required String email,
    required String token,
  }) async {
    verifiedRecoveryEmail = email;
    verifiedRecoveryToken = token;
    if (verifyOtpError != null) {
      throw verifyOtpError!;
    }
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    updatedPassword = newPassword;
  }

  @override
  Future<void> signOut() async {
    didSignOut = true;
  }

  @override
  Future<void> resendSignupOtp({required String email}) async {
    resentEmail = email;
  }
}

void main() {
  testWidgets('Auth feedback snackbar is floating and rounded', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () => showAuthFeedback(
                  context,
                  'Logged in successfully',
                  isSuccess: true,
                ),
                child: const Text('Show feedback'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show feedback'));
    await tester.pumpAndSettle();

    final snackbar = tester.widget<SnackBar>(find.byType(SnackBar));
    expect(snackbar.behavior, SnackBarBehavior.floating);
    expect(snackbar.backgroundColor, authSuccessColor);
    expect(snackbar.shape, isA<RoundedRectangleBorder>());
    expect(
      (snackbar.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(16),
    );
  });

  testWidgets(
    'LoginScreen navigates to CreateAccountScreen and pops back cleanly',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(CreateAccountScreen), findsNothing);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Email or Mobile Number'), findsNothing);

      // Scroll down if needed to make sure 'Create a new account' button is visible
      final createAccountButton = find.widgetWithText(
        OutlinedButton,
        'Create a new account',
      );
      await tester.ensureVisible(createAccountButton);
      await tester.tap(createAccountButton);
      await tester.pumpAndSettle();

      // Verify CreateAccountScreen is displayed with all fields
      expect(find.byType(CreateAccountScreen), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
      expect(find.text('JOIN FARMATRADE'), findsOneWidget);
      expect(find.text('Create Your\nAccount'), findsOneWidget);
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email'), findsOneWidget);
      expect(find.text('Enter your email address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Confirm Password'), findsOneWidget);
      expect(
        find.widgetWithText(ElevatedButton, 'Create Account'),
        findsOneWidget,
      );

      // Navigate back to LoginScreen
      final NavigatorState navigator = tester.state(find.byType(Navigator));
      navigator.pop();
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(CreateAccountScreen), findsNothing);
    },
  );

  testWidgets(
    'CreateAccountOtpSentScreen renders email OTP UI and pops on Change email address',
    (WidgetTester tester) async {
      final authService = _FakeAuthService();
      await tester.pumpWidget(
        MaterialApp(home: CreateAccountScreen(authService: authService)),
      );

      // Fill form fields
      await tester.enterText(find.byType(TextField).at(0), 'Ramesh Kumar');
      await tester.enterText(
        find.byType(TextField).at(1),
        'ramesh@example.com',
      );
      await tester.enterText(find.byType(TextField).at(2), 'Secret123');
      await tester.enterText(find.byType(TextField).at(3), 'Secret123');

      // Agree to terms
      final checkbox = find.byType(Checkbox);
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pump();

      // Submit Create Account
      final submitButton = find.widgetWithText(
        ElevatedButton,
        'Create Account',
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      // Verify CreateAccountOtpSentScreen is displayed
      expect(find.byType(CreateAccountOtpSentScreen), findsOneWidget);
      expect(authService.signedUpFullName, 'Ramesh Kumar');
      expect(authService.signedUpEmail, 'ramesh@example.com');
      expect(find.text('OTP VERIFICATION'), findsOneWidget);
      expect(find.text('Verify Your\nAccount'), findsOneWidget);
      expect(find.text('ramesh@example.com'), findsOneWidget);
      expect(find.textContaining('code to your email address'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(6));
      expect(find.text('00:45'), findsOneWidget);
      expect(find.text('Resend OTP'), findsOneWidget);
      expect(find.text('Change email address'), findsOneWidget);
      expect(find.textContaining('mobile'), findsNothing);
      expect(
        find.widgetWithText(ElevatedButton, 'Verify & Continue'),
        findsOneWidget,
      );

      await tester.pump(const Duration(seconds: 46));
      final resendOtp = find.text('Resend OTP');
      await tester.ensureVisible(resendOtp);
      await tester.tap(resendOtp);
      await tester.pumpAndSettle();
      expect(authService.resentEmail, 'ramesh@example.com');

      for (var index = 0; index < 6; index++) {
        await tester.enterText(
          find.byType(TextField).at(index),
          '${index + 1}',
        );
      }
      final verifyButton = find.widgetWithText(
        ElevatedButton,
        'Verify & Continue',
      );
      await tester.ensureVisible(verifyButton);
      await tester.tap(verifyButton);
      await tester.pumpAndSettle();
      expect(authService.verifiedEmail, 'ramesh@example.com');
      expect(authService.verifiedToken, '123456');

      // Verify CreateAccountOtpSuccessScreen is displayed with expected UI and assets
      expect(find.byType(CreateAccountOtpSuccessScreen), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Verified!'), findsOneWidget);
      expect(
        find.text('Your email address has been\nsuccessfully verified.'),
        findsOneWidget,
      );
      expect(find.text('Email Verified'), findsOneWidget);
      expect(find.text('ramesh@example.com'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      expect(
        find.image(
          const AssetImage('assets/images/create_account_flow/verified.png'),
        ),
        findsOneWidget,
      );
      expect(
        find.image(
          const AssetImage('assets/images/bottom_wave_images/wave_2.png'),
        ),
        findsOneWidget,
      );

      // Tap 'Continue To FarmaTrade' -> navigates to LoginScreen
      final continueButton = find.widgetWithText(
        ElevatedButton,
        'Continue To FarmaTrade',
      );
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(CreateAccountOtpSuccessScreen), findsNothing);
    },
  );

  testWidgets(
    'CreateAccountOtpSentScreen pops back to CreateAccountScreen on Change email address',
    (WidgetTester tester) async {
      final authService = _FakeAuthService();
      await tester.pumpWidget(
        MaterialApp(home: CreateAccountScreen(authService: authService)),
      );

      await tester.enterText(find.byType(TextField).at(0), 'Ramesh Kumar');
      await tester.enterText(
        find.byType(TextField).at(1),
        'ramesh@example.com',
      );
      await tester.enterText(find.byType(TextField).at(2), 'Secret123');
      await tester.enterText(find.byType(TextField).at(3), 'Secret123');

      final checkbox = find.byType(Checkbox);
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pump();

      final submitButton = find.widgetWithText(
        ElevatedButton,
        'Create Account',
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      expect(find.byType(CreateAccountOtpSentScreen), findsOneWidget);

      final changeEmail = find.text('Change email address');
      await tester.ensureVisible(changeEmail);
      await tester.tap(changeEmail);
      await tester.pumpAndSettle();

      expect(find.byType(CreateAccountScreen), findsOneWidget);
      expect(find.byType(CreateAccountOtpSentScreen), findsNothing);
    },
  );

  testWidgets('CreateAccountScreen rejects a mobile number as the email', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CreateAccountScreen()));

    await tester.enterText(find.byType(TextField).at(0), 'Ramesh Kumar');
    await tester.enterText(find.byType(TextField).at(1), '9876543210');
    await tester.enterText(find.byType(TextField).at(2), 'secret123');
    await tester.enterText(find.byType(TextField).at(3), 'secret123');

    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();

    final submitButton = find.widgetWithText(ElevatedButton, 'Create Account');
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.byType(CreateAccountOtpSentScreen), findsNothing);
  });

  testWidgets('LoginScreen shows red inline validation before authentication', (
    WidgetTester tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authService: authService)),
    );

    final loginButton = find.widgetWithText(ElevatedButton, 'Log in');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Enter your password'), findsNWidgets(2));
    expect(find.text('Please accept the terms to continue'), findsOneWidget);
    expect(authService.signedInEmail, isNull);
    expect(
      find.text('Enter a valid email address').evaluate().last.widget,
      isA<Text>().having(
        (text) => text.style?.color,
        'error text color',
        authErrorColor,
      ),
    );
  });

  testWidgets(
    'CreateAccountScreen validates strong password and confirmation',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: CreateAccountScreen()));

      await tester.enterText(find.byType(TextField).at(0), 'Ramesh Kumar');
      await tester.enterText(
        find.byType(TextField).at(1),
        'ramesh@example.com',
      );
      await tester.enterText(find.byType(TextField).at(2), 'weakpass');
      await tester.enterText(find.byType(TextField).at(3), 'different');
      final checkbox = find.byType(Checkbox);
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pump();

      final submitButton = find.widgetWithText(
        ElevatedButton,
        'Create Account',
      );
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pump();

      expect(
        find.text('Include uppercase, lowercase, and a number'),
        findsOneWidget,
      );
      expect(find.text('Passwords do not match'), findsOneWidget);
      expect(find.byType(CreateAccountOtpSentScreen), findsNothing);
    },
  );

  testWidgets('ForgotPasswordScreen shows email errors in red', (
    WidgetTester tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: ForgotPasswordScreen(authService: authService)),
    );

    await tester.enterText(find.byType(TextField), 'not-an-email');
    final sendOtpButton = find.widgetWithText(ElevatedButton, 'Send OTP');
    await tester.ensureVisible(sendOtpButton);
    await tester.tap(sendOtpButton);
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(authService.resetEmail, isNull);
    expect(
      find.text('Enter a valid email address').evaluate().single.widget,
      isA<Text>().having(
        (text) => text.style?.color,
        'error text color',
        authErrorColor,
      ),
    );
  });

  testWidgets('LoginScreen signs in with Supabase email credentials', (
    WidgetTester tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: LoginScreen(authService: authService)),
    );

    await tester.enterText(find.byType(TextField).at(0), 'ramesh@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');

    final checkbox = find.byType(Checkbox);
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pump();

    final loginButton = find.widgetWithText(ElevatedButton, 'Log in');
    await tester.ensureVisible(loginButton);
    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    expect(authService.signedInEmail, 'ramesh@example.com');
    expect(find.byType(HomeScreen), findsOneWidget);
    // HomeScreen shows logo + notification button (clean home, no content yet)
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets(
    'CreateAccountOtpSentScreen navigates to CreateAccountOtpIncorrectScreen on AuthException and handles Try Again & Resend OTP',
    (WidgetTester tester) async {
      final authService = _FakeAuthService()
        ..verifyOtpError = const AuthException(
          'Token has expired or is invalid',
        );

      await tester.pumpWidget(
        MaterialApp(
          home: CreateAccountOtpSentScreen(
            contactInfo: 'ramesh@example.com',
            authService: authService,
          ),
        ),
      );

      for (var index = 0; index < 6; index++) {
        await tester.enterText(
          find.byType(TextField).at(index),
          '${index + 1}',
        );
      }

      final verifyButton = find.widgetWithText(
        ElevatedButton,
        'Verify & Continue',
      );
      await tester.ensureVisible(verifyButton);
      await tester.tap(verifyButton);
      await tester.pumpAndSettle();

      // Verify CreateAccountOtpIncorrectScreen is shown with expected UI and assets
      expect(find.byType(CreateAccountOtpIncorrectScreen), findsOneWidget);
      expect(find.text('Incorrect'), findsOneWidget);
      expect(find.text('OTP!'), findsOneWidget);
      expect(
        find.text(
          'The OTP you entered is incorrect.\nPlease check and try again',
        ),
        findsOneWidget,
      );
      expect(find.text('ramesh@example.com'), findsOneWidget);
      expect(find.text('OTP Failed'), findsOneWidget);
      expect(
        find.image(
          const AssetImage(
            'assets/images/create_account_flow/otp_incorrect.png',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.image(
          const AssetImage('assets/images/bottom_wave_images/wave_2.png'),
        ),
        findsOneWidget,
      );

      // Tap Try Again -> pops back to CreateAccountOtpSentScreen and clears OTP
      final tryAgainButton = find.widgetWithText(ElevatedButton, 'Try Again');
      await tester.ensureVisible(tryAgainButton);
      await tester.tap(tryAgainButton);
      await tester.pumpAndSettle();

      expect(find.byType(CreateAccountOtpSentScreen), findsOneWidget);
      expect(find.byType(CreateAccountOtpIncorrectScreen), findsNothing);
      for (var index = 0; index < 6; index++) {
        final field = tester.widget<TextField>(
          find.byType(TextField).at(index),
        );
        expect(field.controller?.text, isEmpty);
      }

      // Trigger incorrect OTP again and tap Resend OTP
      for (var index = 0; index < 6; index++) {
        await tester.enterText(
          find.byType(TextField).at(index),
          '${index + 1}',
        );
      }
      await tester.ensureVisible(verifyButton);
      await tester.tap(verifyButton);
      await tester.pumpAndSettle();
      expect(find.byType(CreateAccountOtpIncorrectScreen), findsOneWidget);

      final resendButton = find.widgetWithText(TextButton, 'Resend OTP');
      await tester.ensureVisible(resendButton);
      await tester.tap(resendButton);
      await tester.pumpAndSettle();

      expect(authService.resentEmail, 'ramesh@example.com');
      expect(find.byType(CreateAccountOtpSentScreen), findsOneWidget);
      expect(find.byType(CreateAccountOtpIncorrectScreen), findsNothing);
    },
  );

  testWidgets(
    'ForgotPassword flow navigates through OTP sent, incorrect OTP, and verified screens',
    (WidgetTester tester) async {
      final authService = _FakeAuthService()
        ..verifyOtpError = const AuthException(
          'Token has expired or is invalid',
        );

      await tester.pumpWidget(
        MaterialApp(home: LoginScreen(authService: authService)),
      );

      final forgotPasswordLink = find.text('Forgot password?');
      await tester.ensureVisible(forgotPasswordLink);
      await tester.tap(forgotPasswordLink);
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordScreen), findsOneWidget);
      expect(find.text('FORGOT PASSWORD'), findsOneWidget);
      expect(
        find.image(
          const AssetImage(
            'assets/images/forgot_password_flow/forgot_password.png',
          ),
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField), 'ramesh@example.com');
      final sendOtpButton = find.widgetWithText(ElevatedButton, 'Send OTP');
      await tester.ensureVisible(sendOtpButton);
      await tester.tap(sendOtpButton);
      await tester.pumpAndSettle();

      expect(authService.resetEmail, 'ramesh@example.com');
      expect(find.byType(ForgotPasswordOtpSentScreen), findsOneWidget);
      expect(find.text('OTP VERIFICATION'), findsOneWidget);
      expect(find.text('Enter the'), findsOneWidget);
      expect(find.text('OTP Code'), findsOneWidget);
      expect(find.text('ramesh@example.com'), findsOneWidget);
      expect(
        find.image(
          const AssetImage(
            'assets/images/forgot_password_flow/forgot_password_otp_sent.png',
          ),
        ),
        findsOneWidget,
      );

      // Enter incorrect OTP -> navigates to ForgotPasswordOtpIncorrectScreen
      for (var index = 0; index < 6; index++) {
        await tester.enterText(
          find.byType(TextField).at(index),
          '${index + 1}',
        );
      }
      final verifyButton = find.widgetWithText(
        ElevatedButton,
        'Verify & Continue',
      );
      await tester.ensureVisible(verifyButton);
      await tester.tap(verifyButton);
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordOtpIncorrectScreen), findsOneWidget);
      expect(find.text('Incorrect OTP!'), findsOneWidget);
      expect(
        find.image(
          const AssetImage(
            'assets/images/forgot_password_flow/forgot_password_otp_incorect.png',
          ),
        ),
        findsOneWidget,
      );

      // Tap Try Again -> returns to ForgotPasswordOtpSentScreen and clears OTP
      final tryAgainButton = find.widgetWithText(ElevatedButton, 'Try Again');
      await tester.ensureVisible(tryAgainButton);
      await tester.tap(tryAgainButton);
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordOtpSentScreen), findsOneWidget);
      expect(find.byType(ForgotPasswordOtpIncorrectScreen), findsNothing);

      // Now simulate valid recovery OTP -> navigates to ForgotPasswordOtpVerifiedScreen
      authService.verifyOtpError = null;
      for (var index = 0; index < 6; index++) {
        await tester.enterText(
          find.byType(TextField).at(index),
          '${index + 1}',
        );
      }
      await tester.ensureVisible(verifyButton);
      await tester.tap(verifyButton);
      await tester.pumpAndSettle();

      expect(authService.verifiedRecoveryEmail, 'ramesh@example.com');
      expect(authService.verifiedRecoveryToken, '123456');
      expect(find.byType(ForgotPasswordOtpVerifiedScreen), findsOneWidget);
      expect(find.text('OTP Verified'), findsOneWidget);
      expect(find.text('Successfully!'), findsOneWidget);
      expect(
        find.image(
          const AssetImage(
            'assets/images/forgot_password_flow/otp_verified_successfully.png',
          ),
        ),
        findsOneWidget,
      );

      // Tap Continue -> navigates to ForgotPasswordUpdateScreen
      final continueButton = find.widgetWithText(ElevatedButton, 'Continue');
      await tester.ensureVisible(continueButton);
      await tester.tap(continueButton);
      await tester.pumpAndSettle();

      expect(find.byType(ForgotPasswordUpdateScreen), findsOneWidget);
      expect(find.text('CREATE NEW PASSWORD'), findsOneWidget);
      expect(find.text('Set a Strong'), findsOneWidget);
      expect(
        find.image(
          const AssetImage(
            'assets/images/forgot_password_flow/password_update.png',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.image(
          const AssetImage('assets/images/bottom_wave_images/wave_3.png'),
        ),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextField).at(0), 'StrongPass1');
      await tester.enterText(find.byType(TextField).at(1), 'StrongPass1');
      final resetButton = find.widgetWithText(ElevatedButton, 'Reset Password');
      await tester.ensureVisible(resetButton);
      await tester.tap(resetButton);
      await tester.pumpAndSettle();

      expect(authService.updatedPassword, 'StrongPass1');
      expect(find.byType(ForgotPasswordUpdatedSuccessScreen), findsOneWidget);
      expect(find.text('Password Updated'), findsOneWidget);
      expect(find.text('Successfully!'), findsOneWidget);
      expect(
        find.image(
          const AssetImage(
            'assets/images/forgot_password_flow/password_update_successfully.png',
          ),
        ),
        findsOneWidget,
      );
      expect(
        find.image(
          const AssetImage('assets/images/bottom_wave_images/wave_3.png'),
        ),
        findsOneWidget,
      );

      final goToLoginButton = find.widgetWithText(
        ElevatedButton,
        'Go To Login',
      );
      await tester.ensureVisible(goToLoginButton);
      await tester.tap(goToLoginButton);
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(ForgotPasswordUpdatedSuccessScreen), findsNothing);
    },
  );
}
