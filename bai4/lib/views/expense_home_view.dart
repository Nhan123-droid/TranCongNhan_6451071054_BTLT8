import 'package:flutter/material.dart';

import '../controller/expense_controller.dart';
import '../models/expense.dart';
import '../utils/currency_formatter.dart';
import '../widget/expense_card.dart';
import '../widget/expense_form_dialog.dart';

class ExpenseHomeView extends StatefulWidget {
  const ExpenseHomeView({super.key});

  @override
  State<ExpenseHomeView> createState() => _ExpenseHomeViewState();
}

class _ExpenseHomeViewState extends State<ExpenseHomeView> {
  final ExpenseController _controller = ExpenseController();

  @override
  void initState() {
    super.initState();
    debugPrint('MSSV: 6451071054');
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quan ly chi tieu - MSSV: 6451071054'),
      ),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isLoading && _controller.categories.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: _controller.refreshData,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                if (_controller.isLoading)
                  const LinearProgressIndicator(minHeight: 2),
                Card(
                  margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'MSSV: 6451071054',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                ),
                Card(
                  margin: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Tong chi tieu: ${formatVnd(_controller.totalExpense)}',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        const Text('Tong theo category'),
                        const SizedBox(height: 8),
                        ..._controller.totalsByCategory.map((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Row(
                              children: <Widget>[
                                Expanded(child: Text(item.categoryName)),
                                Text(formatVnd(item.totalAmount)),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                  child: Text(
                    'Danh sach chi tieu',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                if (_controller.expenses.isEmpty)
                  const Card(
                    margin: EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Chua co chi tieu nao. Bam nut + de them.'),
                    ),
                  ),
                ..._controller.expenses.map((expense) {
                  return ExpenseCard(
                    expense: expense,
                    onEdit: () => _openExpenseDialog(expense: expense),
                    onDelete: () => _deleteExpense(expense),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openExpenseDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openExpenseDialog({Expense? expense}) async {
    if (_controller.categories.isEmpty) {
      _showMessage('Chua co category de su dung.');
      return;
    }

    final data = await showDialog<ExpenseFormData>(
      context: context,
      builder: (_) => ExpenseFormDialog(
        categories: _controller.categories.toList(),
        initialExpense: expense,
      ),
    );

    if (data == null) {
      return;
    }

    try {
      if (expense == null) {
        await _controller.addExpense(
          amount: data.amount,
          note: data.note,
          categoryId: data.categoryId,
        );
        _showMessage('Da them chi tieu.');
      } else {
        await _controller.updateExpense(
          expense.copyWith(
            amount: data.amount,
            note: data.note,
            categoryId: data.categoryId,
          ),
        );
        _showMessage('Da cap nhat chi tieu.');
      }
    } catch (_) {
      _showMessage('Khong the luu du lieu. Thu lai sau.');
    }
  }

  Future<void> _deleteExpense(Expense expense) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xoa chi tieu'),
          content: const Text('Ban co chac chan muon xoa muc chi tieu nay?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Khong'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Xoa'),
            ),
          ],
        );
      },
    );

    if (confirm != true || expense.id == null) {
      return;
    }

    try {
      await _controller.deleteExpense(expense.id!);
      _showMessage('Da xoa chi tieu.');
    } catch (_) {
      _showMessage('Khong the xoa du lieu. Thu lai sau.');
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
