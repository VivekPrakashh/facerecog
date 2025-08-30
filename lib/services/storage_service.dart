import 'package:hive/hive.dart';

class StorageService {
  static const String _boxName = 'face_vectors';

  /// Ensure the box is open before any operation
  static Future<Box> _getBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return await Hive.openBox(_boxName);
    }
    return Hive.box(_boxName);
  }

  /// Store face embedding vector under a given ID
  static Future<void> storeVector(String id, List<double> vector) async {
    final box = await _getBox();
    await box.put(id, vector);
  }

  /// Retrieve stored vector by ID
  static Future<List<double>?> getVector(String id) async {
    final box = await _getBox();
    final data = box.get(id);
    if (data is List) {
      return data.cast<double>();
    }
    return null;
  }

  /// Optional: Clear all stored vectors
  static Future<void> clearAll() async {
    final box = await _getBox();
    await box.clear();
  }

  /// Optional: List all stored IDs
  static Future<List<String>> listStoredIds() async {
    final box = await _getBox();
    return box.keys.cast<String>().toList();
  }
}
