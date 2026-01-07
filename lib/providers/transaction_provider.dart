import 'package:flutter/foundation.dart';
import '../models/transaction.dart';
import '../services/transaction_service_supabase.dart';

class TransactionProvider with ChangeNotifier {
  final TransactionServiceSupabase _service = TransactionServiceSupabase();
  List<Transaction> _transactions = [];
  bool _isLoading = false;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    _transactions = await _service.getTransactions();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _service.addTransaction(transaction);
    await loadTransactions();
  }

  Future<void> updateTransaction(Transaction transaction) async {
    await _service.updateTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    await _service.deleteTransaction(id);
    await loadTransactions();
  }

  Future<double> getTotalIncome() async {
    return await _service.getTotalIncome();
  }

  Future<double> getTotalExpense() async {
    return await _service.getTotalExpense();
  }

  Future<double> getBalance() async {
    return await _service.getBalance();
  }

  Future<Map<String, double>> getExpensesByCategory() async {
    return await _service.getExpensesByCategory();
  }

  Future<double> getMonthlyExpense(DateTime month) async {
    return await _service.getMonthlyExpense(month);
  }

  Future<double> getMonthlyIncome(DateTime month) async {
    return await _service.getMonthlyIncome(month);
  }
}

