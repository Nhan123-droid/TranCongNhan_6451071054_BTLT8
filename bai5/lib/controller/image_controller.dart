import 'package:flutter/foundation.dart';

import '../models/saved_image.dart';
import '../utils/database_helper.dart';
import '../utils/image_storage_service.dart';

class ImageController extends ChangeNotifier {
  ImageController({
    DatabaseHelper? databaseHelper,
    ImageStorageService? imageStorageService,
  }) : _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
       _imageStorageService = imageStorageService ?? ImageStorageService();

  final DatabaseHelper _databaseHelper;
  final ImageStorageService _imageStorageService;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  List<SavedImage> _images = const <SavedImage>[];

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get error => _error;
  List<SavedImage> get images => _images;

  Future<void> init() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    await _loadImages();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> saveFakeImage() async {
    _isSaving = true;
    _error = null;
    notifyListeners();

    try {
      final savedPath = await _imageStorageService.saveFakeImage();
      await _databaseHelper.insertImagePath(savedPath);
      _images = await _databaseHelper.getSavedImages();
    } catch (_) {
      _error = 'Khong the luu anh offline.';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> _loadImages() async {
    try {
      _images = await _databaseHelper.getSavedImages();
    } catch (_) {
      _error = 'Khong the tai danh sach anh.';
      _images = const <SavedImage>[];
    }
  }
}
