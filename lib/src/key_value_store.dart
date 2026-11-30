import 'package:get_storage/get_storage.dart';

/// The little bit of saving the brand pieces need. Games pass [GetStorageStore];
/// tests pass [MemoryStore].
abstract interface class KeyValueStore {
  Object? read(String key);

  /// Writing null removes the key.
  void write(String key, Object? value);
}

class MemoryStore implements KeyValueStore {
  final Map<String, Object?> values = {};

  @override
  Object? read(String key) => values[key];

  @override
  void write(String key, Object? value) {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}

/// Saves on the phone with get_storage. Call `await GetStorage.init()` first.
class GetStorageStore implements KeyValueStore {
  GetStorageStore([GetStorage? box]) : _box = box ?? GetStorage();
  final GetStorage _box;

  @override
  Object? read(String key) => _box.read<Object?>(key);

  @override
  void write(String key, Object? value) {
    if (value == null) {
      _box.remove(key);
    } else {
      _box.write(key, value);
    }
  }
}
