import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class TransactionService {
  static const String _transactionsKey = 'transactions';

  Future<List<Transaction>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getStringList(_transactionsKey) ?? [];
    return transactionsJson
        .map((json) => Transaction.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addTransaction(Transaction transaction) async {
    final transactions = await getTransactions();
    transactions.add(transaction);
    await _saveTransactions(transactions);
  }

  Future<void> updateTransaction(Transaction transaction) async {
    final transactions = await getTransactions();
    final index = transactions.indexWhere((t) => t.id == transaction.id);
    if (index != -1) {
      transactions[index] = transaction;
      await _saveTransactions(transactions);
    }
  }

  Future<void> deleteTransaction(String id) async {
    final transactions = await getTransactions();
    transactions.removeWhere((t) => t.id == id);
    await _saveTransactions(transactions);
  }

  Future<void> _saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = transactions
        .map((t) => jsonEncode(t.toJson()))
        .toList();
    await prefs.setStringList(_transactionsKey, transactionsJson);
  }

  Future<double> getTotalIncome() async {
    final transactions = await getTransactions();
    double total = 0.0;
    for (var transaction in transactions) {
      if (transaction.type == TransactionType.income) {
        total += transaction.amount;
      }
    }
    return total;
  }

  Future<double> getTotalExpense() async {
    final transactions = await getTransactions();
    double total = 0.0;
    for (var transaction in transactions) {
      if (transaction.type == TransactionType.expense) {
        total += transaction.amount;
      }
    }
    return total;
  }

  Future<double> getBalance() async {
    return await getTotalIncome() - await getTotalExpense();
  }

  Future<List<Transaction>> getTransactionsByType(TransactionType type) async {
    final transactions = await getTransactions();
    return transactions.where((t) => t.type == type).toList();
  }

  Future<Map<String, double>> getExpensesByCategory() async {
    final transactions = await getTransactionsByType(TransactionType.expense);
    final Map<String, double> categoryMap = {};
    for (var transaction in transactions) {
      categoryMap[transaction.category] =
          (categoryMap[transaction.category] ?? 0) + transaction.amount;
    }
    return categoryMap;
  }

  Future<double> getMonthlyExpense(DateTime month) async {
    final transactions = await getTransactionsByType(TransactionType.expense);
    double total = 0.0;
    for (var transaction in transactions) {
      if (transaction.date.year == month.year &&
          transaction.date.month == month.month) {
        total += transaction.amount;
      }
    }
    return total;
  }

  Future<double> getMonthlyIncome(DateTime month) async {
    final transactions = await getTransactionsByType(TransactionType.income);
    double total = 0.0;
    for (var transaction in transactions) {
      if (transaction.date.year == month.year &&
          transaction.date.month == month.month) {
        total += transaction.amount;
      }
    }
    return total;
  }
}

