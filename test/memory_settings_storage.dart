import 'package:smartsteps/services/storage_interface.dart';

class MemorySettingsStorage implements PlatformStorage {
  final data = {'child_profile': 'unchanged'};
  bool blocked = false;
  @override
  Future<void> writeString(String key, String value) async {
    if (blocked) throw StateError('Storage unavailable');
    data[key] = value;
  }

  @override
  Future<String?> readString(String key) async => data[key];
  @override
  Future<bool> hasKey(String key) async => data.containsKey(key);
  @override
  Future<void> deleteKey(String key) async {
    data.remove(key);
  }
}
