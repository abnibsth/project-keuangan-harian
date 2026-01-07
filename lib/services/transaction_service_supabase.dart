import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/transaction.dart';

class TransactionServiceSupabase {
  final SupabaseClient _supabase = Supabase.instance.client;

  String? get _userId => _supabase.auth.currentUser?.id;

  Future<List<Transaction>> getTransactions() async {
    try {
      if (_userId == null) return [];

      final response = await _supabase
          .from('transactions')
          .select()
          .eq('user_id', _userId!)
          .order('date', ascending: false);

      return (response as List)
          .map((json) => Transaction.fromJsonSupabase(json))
          .toList();
    } catch (e) {
      print('Error getting transactions: $e');
      return [];
    }
  }

  Future<void> addTransaction(Transaction transaction) async {
    try {
      if (_userId == null) throw Exception('User not logged in');

      await _supabase.from('transactions').insert({
        'id': transaction.id,
        'user_id': _userId!,
        'title': transaction.title,
        'amount': transaction.amount,
        'date': transaction.date.toIso8601String(),
        'category': transaction.category,
        'type': transaction.type == TransactionType.income ? 'income' : 'expense',
        'note': transaction.note,
      });
    } catch (e) {
      print('Error adding transaction: $e');
      rethrow;
    }
  }

  Future<void> updateTransaction(Transaction transaction) async {
    try {
      if (_userId == null) throw Exception('User not logged in');

      await _supabase
          .from('transactions')
          .update({
            'title': transaction.title,
            'amount': transaction.amount,
            'date': transaction.date.toIso8601String(),
            'category': transaction.category,
            'type': transaction.type == TransactionType.income ? 'income' : 'expense',
            'note': transaction.note,
          })
          .eq('id', transaction.id)
          .eq('user_id', _userId!);
    } catch (e) {
      print('Error updating transaction: $e');
      rethrow;
    }
  }

  Future<void> deleteTransaction(String id) async {
    try {
      if (_userId == null) throw Exception('User not logged in');

      await _supabase
          .from('transactions')
          .delete()
          .eq('id', id)
          .eq('user_id', _userId!);
    } catch (e) {
      print('Error deleting transaction: $e');
      rethrow;
    }
  }

  Future<double> getTotalIncome() async {
    try {
      if (_userId == null) return 0.0;

      final response = await _supabase
          .from('transactions')
          .select('amount')
          .eq('user_id', _userId!)
          .eq('type', 'income');

      double total = 0.0;
      for (var item in response) {
        total += (item['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('Error getting total income: $e');
      return 0.0;
    }
  }

  Future<double> getTotalExpense() async {
    try {
      if (_userId == null) return 0.0;

      final response = await _supabase
          .from('transactions')
          .select('amount')
          .eq('user_id', _userId!)
          .eq('type', 'expense');

      double total = 0.0;
      for (var item in response) {
        total += (item['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('Error getting total expense: $e');
      return 0.0;
    }
  }

  Future<double> getBalance() async {
    return await getTotalIncome() - await getTotalExpense();
  }

  Future<List<Transaction>> getTransactionsByType(TransactionType type) async {
    final transactions = await getTransactions();
    return transactions.where((t) => t.type == type).toList();
  }

  Future<Map<String, double>> getExpensesByCategory() async {
    try {
      if (_userId == null) return {};

      final response = await _supabase
          .from('transactions')
          .select('category, amount')
          .eq('user_id', _userId!)
          .eq('type', 'expense');

      final Map<String, double> categoryMap = {};
      for (var item in response) {
        final category = item['category'] as String;
        final amount = (item['amount'] as num).toDouble();
        categoryMap[category] = (categoryMap[category] ?? 0) + amount;
      }
      return categoryMap;
    } catch (e) {
      print('Error getting expenses by category: $e');
      return {};
    }
  }

  Future<double> getMonthlyExpense(DateTime month) async {
    try {
      if (_userId == null) return 0.0;

      final startDate = DateTime(month.year, month.month, 1).toIso8601String();
      final endDate = DateTime(month.year, month.month + 1, 0, 23, 59, 59).toIso8601String();

      final response = await _supabase
          .from('transactions')
          .select('amount')
          .eq('user_id', _userId!)
          .eq('type', 'expense')
          .gte('date', startDate)
          .lte('date', endDate);

      double total = 0.0;
      for (var item in response) {
        total += (item['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('Error getting monthly expense: $e');
      return 0.0;
    }
  }

  Future<double> getMonthlyIncome(DateTime month) async {
    try {
      if (_userId == null) return 0.0;

      final startDate = DateTime(month.year, month.month, 1).toIso8601String();
      final endDate = DateTime(month.year, month.month + 1, 0, 23, 59, 59).toIso8601String();

      final response = await _supabase
          .from('transactions')
          .select('amount')
          .eq('user_id', _userId!)
          .eq('type', 'income')
          .gte('date', startDate)
          .lte('date', endDate);

      double total = 0.0;
      for (var item in response) {
        total += (item['amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('Error getting monthly income: $e');
      return 0.0;
    }
  }
}

