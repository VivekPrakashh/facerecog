import 'dart:math';
import 'storage_service.dart';

class MatcherService {
  static Future<String?> matchVector(List<double> input) async {
    final stored = await StorageService.getVector('test_user');
    if (stored == null) return null;

    final dot = List.generate(input.length, (i) => input[i] * stored[i]).reduce((a, b) => a + b);
    final normA = sqrt(input.map((x) => x * x).reduce((a, b) => a + b));
    final normB = sqrt(stored.map((x) => x * x).reduce((a, b) => a + b));
    final similarity = dot / (normA * normB);

    return similarity > 0.85 ? 'Match found: test_user' : null;
  }
}