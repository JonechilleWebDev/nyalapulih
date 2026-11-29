/// Ganti [baseUrl] dengan URL server PHP kamu.
///
/// Contoh:
/// - Android Emulator → 'http://10.0.2.2/nyalapulih/api'
/// - Browser / Desktop → 'http://localhost/nyalapulih/api'
/// - Device fisik      → 'http://192.168.x.x/nyalapulih/api'
class ApiConstants {
  ApiConstants._();

  // ── Ganti URL di bawah ini ──────────────────────────────
  static const String baseUrl = 'http://localhost:80/nyalapulih/api';
  // ────────────────────────────────────────────────────────

  static const String register = '$baseUrl/auth/register.php';
  static const String login = '$baseUrl/auth/login.php';
  static const String logout = '$baseUrl/auth/logout.php';
}
