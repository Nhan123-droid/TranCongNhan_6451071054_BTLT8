class SavedImage {
  const SavedImage({this.id, required this.path});

  final int? id;
  final String path;

  factory SavedImage.fromMap(Map<String, Object?> map) {
    return SavedImage(
      id: map['id'] as int?,
      path: map['path'] as String? ?? '',
    );
  }
}
