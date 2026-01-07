import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/savings.dart';

class SavingsService {
  static const String _savingsKey = 'savings';

  Future<List<Savings>> getSavings() async {
    final prefs = await SharedPreferences.getInstance();
    final savingsJson = prefs.getStringList(_savingsKey) ?? [];
    return savingsJson
        .map((json) => Savings.fromJson(jsonDecode(json)))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> addSavings(Savings savings) async {
    final savingsList = await getSavings();
    savingsList.add(savings);
    await _saveSavings(savingsList);
  }

  Future<void> updateSavings(Savings savings) async {
    final savingsList = await getSavings();
    final index = savingsList.indexWhere((s) => s.id == savings.id);
    if (index != -1) {
      savingsList[index] = savings;
      await _saveSavings(savingsList);
    }
  }

  Future<void> deleteSavings(String id) async {
    final savingsList = await getSavings();
    savingsList.removeWhere((s) => s.id == id);
    await _saveSavings(savingsList);
  }

  Future<void> _saveSavings(List<Savings> savingsList) async {
    final prefs = await SharedPreferences.getInstance();
    final savingsJson = savingsList
        .map((s) => jsonEncode(s.toJson()))
        .toList();
    await prefs.setStringList(_savingsKey, savingsJson);
  }

  Future<double> getTotalSavings() async {
    final savingsList = await getSavings();
    double total = 0.0;
    for (var savings in savingsList) {
      total += savings.currentAmount;
    }
    return total;
  }
}

