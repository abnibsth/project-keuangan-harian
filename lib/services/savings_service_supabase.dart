import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/savings.dart';

class SavingsServiceSupabase {
  final SupabaseClient _supabase = Supabase.instance.client;

  String? get _userId => _supabase.auth.currentUser?.id;

  Future<List<Savings>> getSavings() async {
    try {
      if (_userId == null) return [];

      final response = await _supabase
          .from('savings')
          .select()
          .eq('user_id', _userId!)
          .order('updated_at', ascending: false);

      return (response as List)
          .map((json) => Savings.fromJsonSupabase(json))
          .toList();
    } catch (e) {
      print('Error getting savings: $e');
      return [];
    }
  }

  Future<void> addSavings(Savings savings) async {
    try {
      if (_userId == null) throw Exception('User not logged in');

      await _supabase.from('savings').insert({
        'id': savings.id,
        'user_id': _userId!,
        'name': savings.name,
        'target_amount': savings.targetAmount,
        'current_amount': savings.currentAmount,
        'purpose': savings.purpose,
      });
    } catch (e) {
      print('Error adding savings: $e');
      rethrow;
    }
  }

  Future<void> updateSavings(Savings savings) async {
    try {
      if (_userId == null) throw Exception('User not logged in');

      await _supabase
          .from('savings')
          .update({
            'name': savings.name,
            'target_amount': savings.targetAmount,
            'current_amount': savings.currentAmount,
            'purpose': savings.purpose,
          })
          .eq('id', savings.id)
          .eq('user_id', _userId!);
    } catch (e) {
      print('Error updating savings: $e');
      rethrow;
    }
  }

  Future<void> deleteSavings(String id) async {
    try {
      if (_userId == null) throw Exception('User not logged in');

      await _supabase
          .from('savings')
          .delete()
          .eq('id', id)
          .eq('user_id', _userId!);
    } catch (e) {
      print('Error deleting savings: $e');
      rethrow;
    }
  }

  Future<double> getTotalSavings() async {
    try {
      if (_userId == null) return 0.0;

      final response = await _supabase
          .from('savings')
          .select('current_amount')
          .eq('user_id', _userId!);

      double total = 0.0;
      for (var item in response) {
        total += (item['current_amount'] as num).toDouble();
      }
      return total;
    } catch (e) {
      print('Error getting total savings: $e');
      return 0.0;
    }
  }
}

