/// Google OAuth Web client ID for Sign in with Google.
///
/// Prefer passing at build time:
/// `flutter run --dart-define=GOOGLE_CLIENT_ID=your-web-client-id`
///
/// On Windows desktop, the redirect URI is `http://127.0.0.1:8189`.
/// Never embed a client secret in the Flutter app (web or mobile).
class GoogleAuthConfig {
  static const String clientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
    defaultValue:
        '294843918401-b6oiobkanh1p0nu02sgpm9rb3gevqc4e.apps.googleusercontent.com',
  );
}