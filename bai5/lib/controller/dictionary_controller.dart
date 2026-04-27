import 'package:flutter/foundation.dart';

import '../models/dictionary_entry.dart';
import '../utils/database_helper.dart';
import '../utils/dictionary_seed_service.dart';

class DictionaryController extends ChangeNotifier {
  DictionaryController({
    DatabaseHelper? databaseHelper,
    DictionarySeedService? seedService,
  }) : _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
       _seedService = seedService ?? DictionarySeedService();

  final DatabaseHelper _databaseHelper;
  final DictionarySeedService _seedService;

  bool _isLoading = true;
  String? _error;
  List<DictionaryEntry> _results = const <DictionaryEntry>[];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<DictionaryEntry> get results => _results;

  Future<void> init() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final entries = await _seedService.loadDictionaryFromAsset();
      await _databaseHelper.seedDictionaryIfNeeded(entries);
      _results = await _databaseHelper.searchDictionary('');
    } catch (_) {
      _error = 'Khong the khoi tao du lieu tu dien.';
      _results = const <DictionaryEntry>[];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> search(String keyword) async {
    if (_isLoading) {
      return;
    }

    _results = await _databaseHelper.searchDictionary(keyword);
    notifyListeners();
  }
}
