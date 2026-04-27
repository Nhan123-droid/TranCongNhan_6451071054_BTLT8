import 'dart:collection';

import 'package:flutter/foundation.dart' show ChangeNotifier;

import '../models/category.dart';
import '../models/category_total.dart';
import '../models/expense.dart';
import '../utils/database_helper.dart';

class ExpenseController extends ChangeNotifier {
  ExpenseController({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _databaseHelper;

  bool _isLoading = false;
  List<Category> _categories = <Category>[];
  List<Expense> _expenses = <Expense>[];
  List<CategoryTotal> _totalsByCategory = <CategoryTotal>[];

  bool get isLoading => _isLoading;
  UnmodifiableListView<Category> get categories =>
      UnmodifiableListView<Category>(_categories);
  UnmodifiableListView<Expense> get expenses =>
      UnmodifiableListView<Expense>(_expenses);
  UnmodifiableListView<CategoryTotal> get totalsByCategory =>
      UnmodifiableListView<CategoryTotal>(_totalsByCategory);

  double get totalExpense {
    return _expenses.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
  }

  Future<void> initialize() async {
    await refreshData();
  }

  Future<void> refreshData() async {
    _isLoading = true;
    notifyListeners();

    await _databaseHelper.ensureInitialized();
    _categories = await _databaseHelper.getCategories();
    _expenses = await _databaseHelper.getExpenses();
    _totalsByCategory = await _databaseHelper.getTotalsByCategory();

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense({
    required double amount,
    required String note,
    required int categoryId,
  }) async {
    await _databaseHelper.insertExpense(
      Expense(
        amount: amount,
        note: note,
        categoryId: categoryId,
      ),
    );
    await refreshData();
  }

  Future<void> updateExpense(Expense expense) async {
    await _databaseHelper.updateExpense(expense);
    await refreshData();
  }

  Future<void> deleteExpense(int expenseId) async {
    await _databaseHelper.deleteExpense(expenseId);
    await refreshData();
  }
}
