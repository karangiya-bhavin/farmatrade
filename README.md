# FarmaTrade

## Supabase authentication setup

1. The project URL and publishable key are configured in `lib/main.dart`.
   Publishable keys are intended for client apps; never use a `service_role` or
   secret key in this Flutter app.
2. In Supabase Authentication settings, leave email signup enabled and email
   confirmations on. Set the **Confirm signup** template body to include
   `{{ .Token }}` so the email contains the six-digit code entered in the app.
3. Configure a custom SMTP provider in Supabase for delivery to ordinary user
   addresses. Supabase's built-in mailer only sends to organization team-member
   addresses and is limited to 2 emails per hour. In the project dashboard, open
   **Authentication → SMTP Settings** and enter the SMTP host, port, username,
   password, and a sender address verified by your email provider. Keep SMTP
   credentials in the dashboard; never add them to this Flutter app.
4. To override the bundled project configuration when running locally:

   ```sh
   flutter run --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY
   ```

The app uses Supabase email/password authentication, stores the account name in
user metadata, verifies signup codes, resends confirmation codes, and sends
password-reset emails. It uses the bundled project values by default, so no
dart-defines are needed for a normal run.

Signup and password reset require a password with at least 8 characters,
including an uppercase letter, a lowercase letter, and a number. Login checks
for a valid email address and a non-empty password. Form errors are shown in
red, while successful auth actions and valid fields use green feedback.
