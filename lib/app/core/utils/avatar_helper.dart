class AvatarHelper {
  AvatarHelper._();

  static String getAvatarUrl(String userId) {
    return 'https://api.dicebear.com/9.x/adventurer/png?seed=$userId';
  }
}