import 'package:flutter_test/flutter_test.dart';

import 'package:bai4/models/expense.dart';

void main() {
  test('expense copyWith updates values', () {
    const source = Expense(
      id: 1,
      amount: 50000,
      note: 'Lunch',
      categoryId: 2,
      categoryName: 'Food',
    );

    final updated = source.copyWith(amount: 80000, note: 'Dinner');

    expect(updated.id, 1);
    expect(updated.amount, 80000);
    expect(updated.note, 'Dinner');
    expect(updated.categoryId, 2);
    expect(updated.categoryName, 'Food');
  });
}
