import '../models/user_model.dart';
import '../providers/auth_provider.dart';

class AuthRepository {
  final AuthProvider provider;

  AuthRepository(this.provider);

  /// Register — return error message atau `null` kalau sukses.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    required String organization,
  }) {
    return provider.register(
      name: name,
      email: email,
      password: password,
      organization: organization,
    );
  }

  /// Login — return user + null error kalau sukses.
  Future<({dynamic error, UserModel? user})> login({
    required String email,
    required String password,
  }) {
    return provider.login(email: email, password: password);
  }

  String? getToken() => provider.getToken();

  UserModel? getSession() => provider.getSession();

  Future<void> logout() => provider.logout();
    );
  }

  Future<UserModel> getProfile() {
    return provider.getProfile();
  }

  Future<UserModel> updateProfile({
    required String name,
    required String email,
    String? organization,
  }) {
    return provider.updateProfile(
      name: name,
      email: email,
      organization: organization,
    );
  }
  
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return provider.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }


  bool isLoggedIn() {
    return provider.isLoggedIn();
  }
}
