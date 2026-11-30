class ApiConfig {
  ApiConfig._();

  // Untuk Flutter Web atau aplikasi desktop
  // yang berjalan pada komputer server.
  static const String baseUrl = 'http://localhost:80/nyalapulih/api';

  // Endpoint autentikasi
  static const String register =
      '$baseUrl/auth/register.php';

  static const String login =
      '$baseUrl/auth/login.php';

  static const String logout =
      '$baseUrl/auth/logout.php';

  static const String profile =
      '$baseUrl/user/profile.php';

  static const String changePassword =
      '$baseUrl/user/change-password.php';
}
