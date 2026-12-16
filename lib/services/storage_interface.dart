abstract class PlatformStorage {
  Future<bool> hasKey(String key);
  Future<String?> readString(String key);
  Future<void> writeString(String key, String value);
  Future<void> deleteKey(String key);
}
