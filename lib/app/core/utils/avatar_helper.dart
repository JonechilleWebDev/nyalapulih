class AvatarHelper {
  AvatarHelper._();

  static String getAvatarUrl(int userId) {
    return 'https://api.dicebear.com/9.x/adventurer/png?seed=$userId';
  }
}