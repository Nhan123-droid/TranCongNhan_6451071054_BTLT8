import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/dictionary_entry.dart';
import 'app_constants.dart';

class DictionarySeedService {
  Future<List<DictionaryEntry>> loadDictionaryFromAsset() async {
    final rawData = await rootBundle.loadString(
      AppConstants.dictionaryAssetPath,
    );
    final decoded = jsonDecode(rawData);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Dictionary JSON must be a list.');
    }

    return decoded
        .map((dynamic item) {
          final map = Map<String, dynamic>.from(item as Map<dynamic, dynamic>);
          return DictionaryEntry.fromJson(map);
        })
        .where((DictionaryEntry entry) => entry.word.trim().isNotEmpty)
        .toList();
  }
}
