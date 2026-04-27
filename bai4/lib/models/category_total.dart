class CategoryTotal {
  const CategoryTotal({
    required this.categoryId,
    required this.categoryName,
    required this.totalAmount,
  });

  final int categoryId;
  final String categoryName;
  final double totalAmount;

  factory CategoryTotal.fromMap(Map<String, Object?> map) {
    return CategoryTotal(
      categoryId: map['categoryId'] as int,
      categoryName: map['categoryName'] as String,
      totalAmount: (map['totalAmount'] as num).toDouble(),
    );
  }
}
