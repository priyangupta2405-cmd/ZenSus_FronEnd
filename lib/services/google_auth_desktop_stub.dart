bool googleAuthUseDesktopFlow() => false;

Future<String?> googleAuthDesktopIdToken() async {
  throw UnsupportedError('Desktop Google OAuth is not available on this platform');
}