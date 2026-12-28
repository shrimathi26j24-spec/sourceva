import 'dart:convert';

import 'package:flutter/services.dart';

/// Helper for loading and decoding local JSON asset files.
class JsonLoaderService {
  const JsonLoaderService._();

  static Future<Map<String, dynamic>> loadMap(String assetPath) async {
    final String rawJson = await rootBundle.loadString(assetPath);
    final Object? decoded = jsonDecode(rawJson);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw FormatException('Expected a JSON object at $assetPath');
  }

  static Future<List<dynamic>> loadList(String assetPath) async {
    final String rawJson = await rootBundle.loadString(assetPath);
    final Object? decoded = jsonDecode(rawJson);
    if (decoded is List<dynamic>) {
      return decoded;
    }
    throw FormatException('Expected a JSON array at $assetPath');
  }
}
