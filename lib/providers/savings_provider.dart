import 'package:flutter/foundation.dart';
import '../models/savings.dart';
import '../services/savings_service_supabase.dart';

class SavingsProvider with ChangeNotifier {
  final SavingsServiceSupabase _service = SavingsServiceSupabase();
  List<Savings> _savings = [];
  bool _isLoading = false;

  List<Savings> get savings => _savings;
  bool get isLoading => _isLoading;

  Future<void> loadSavings() async {
    _isLoading = true;
    notifyListeners();
    _savings = await _service.getSavings();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addSavings(Savings savings) async {
    await _service.addSavings(savings);
    await loadSavings();
  }

  Future<void> updateSavings(Savings savings) async {
    await _service.updateSavings(savings);
    await loadSavings();
  }

  Future<void> deleteSavings(String id) async {
    await _service.deleteSavings(id);
    await loadSavings();
  }

  Future<double> getTotalSavings() async {
    return await _service.getTotalSavings();
  }
}

