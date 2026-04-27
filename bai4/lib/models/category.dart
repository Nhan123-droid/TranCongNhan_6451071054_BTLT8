class Category {
  const Category({
    this.id,
    required this.name,
  });

  final int? id;
  final String name;

  factory Category.fromMap(Map<String, Object?> map) {
    return Category(
      id: map['id'] as int?,
      name: map['name'] as String,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'name': name,
    };
  }
}
