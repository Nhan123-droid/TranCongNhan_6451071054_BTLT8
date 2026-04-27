class DictionaryEntry {
  const DictionaryEntry({this.id, required this.word, required this.meaning});

  final int? id;
  final String word;
  final String meaning;

  factory DictionaryEntry.fromJson(Map<String, dynamic> json) {
    return DictionaryEntry(
      id: json['id'] as int?,
      word: json['word'] as String? ?? '',
      meaning: json['meaning'] as String? ?? '',
    );
  }

  factory DictionaryEntry.fromMap(Map<String, Object?> map) {
    return DictionaryEntry(
      id: map['id'] as int?,
      word: map['word'] as String? ?? '',
      meaning: map['meaning'] as String? ?? '',
    );
  }

  Map<String, Object?> toInsertMap() {
    return <String, Object?>{'word': word, 'meaning': meaning};
  }
}
