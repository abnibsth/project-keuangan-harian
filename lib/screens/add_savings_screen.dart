import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/savings.dart';
import '../providers/savings_provider.dart';
import '../theme/app_theme.dart';

class _RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Allow empty value
    if (newValue.text.isEmpty) {
      return newValue;
    }
    
    // Remove prefix "Rp " if exists
    String text = newValue.text.replaceAll('Rp ', '');
    
    // Only allow digits
    final digitsOnly = text.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.isEmpty) {
      return const TextEditingValue(text: '');
    }
    
    // Format with thousand separator
    final number = int.tryParse(digitsOnly) ?? 0;
    final formatted = NumberFormat('#,###', 'id_ID').format(number);
    
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(
        offset: formatted.length,
      ),
    );
  }
}

class AddSavingsScreen extends StatefulWidget {
  final Savings? savings;

  const AddSavingsScreen({super.key, this.savings});

  @override
  State<AddSavingsScreen> createState() => _AddSavingsScreenState();
}

class _AddSavingsScreenState extends State<AddSavingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetAmountController = TextEditingController();
  final _currentAmountController = TextEditingController();
  final _purposeController = TextEditingController();

  String _formatCurrency(double value) {
    return NumberFormat('#,###', 'id_ID').format(value.toInt());
  }

  double _parseAmount(String value) {
    // Remove all non-digit characters
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    return double.tryParse(digitsOnly) ?? 0.0;
  }

  @override
  void initState() {
    super.initState();
    if (widget.savings != null) {
      _nameController.text = widget.savings!.name;
      _targetAmountController.text = _formatCurrency(widget.savings!.targetAmount);
      _currentAmountController.text = _formatCurrency(widget.savings!.currentAmount);
      _purposeController.text = widget.savings!.purpose;
    } else {
      // Default untuk tabungan baru
      _currentAmountController.text = '0';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetAmountController.dispose();
    _currentAmountController.dispose();
    _purposeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.savings != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Tabungan' : 'Tambah Tabungan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Tabungan',
                  hintText: 'Contoh: Tabungan Liburan',
                  prefixIcon: Icon(Icons.savings),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tabungan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _purposeController,
                decoration: const InputDecoration(
                  labelText: 'Tujuan Tabungan',
                  hintText: 'Contoh: Untuk liburan ke Bali',
                  prefixIcon: Icon(Icons.flag),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tujuan tabungan tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _targetAmountController,
                decoration: const InputDecoration(
                  labelText: 'Target Jumlah',
                  hintText: '0',
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: 'Rp ',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d,.]')),
                  _RupiahInputFormatter(),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Target jumlah tidak boleh kosong';
                  }
                  final amount = _parseAmount(value);
                  if (amount <= 0) {
                    return 'Target jumlah harus lebih dari 0';
                  }
                  return null;
                },
              ),
              // Hanya tampilkan field jumlah saat ini saat edit
              if (isEdit) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _currentAmountController,
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Saat Ini',
                    hintText: '0',
                    prefixIcon: Icon(Icons.account_balance_wallet),
                    prefixText: 'Rp ',
                  ),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d,.]')),
                    _RupiahInputFormatter(),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Jumlah saat ini tidak boleh kosong';
                    }
                    final amount = _parseAmount(value);
                    if (amount < 0) {
                      return 'Jumlah saat ini tidak boleh negatif';
                    }
                    final target = _parseAmount(_targetAmountController.text);
                    if (amount > target) {
                      return 'Jumlah saat ini tidak boleh melebihi target';
                    }
                    return null;
                  },
                ),
              ] else ...[
                // Info untuk tabungan baru
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Jumlah tabungan dimulai dari Rp 0. Anda bisa menyetor setelah tabungan dibuat.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    isEdit ? 'Simpan Perubahan' : 'Tambah Tabungan',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleSubmit() {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<SavingsProvider>();
      final now = DateTime.now();

      // Untuk tabungan baru, currentAmount default 0
      final currentAmount = widget.savings != null
          ? _parseAmount(_currentAmountController.text)
          : 0.0;

      final savings = Savings(
        id: widget.savings?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        targetAmount: _parseAmount(_targetAmountController.text),
        currentAmount: currentAmount,
        purpose: _purposeController.text.trim(),
        createdAt: widget.savings?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.savings != null) {
        provider.updateSavings(savings);
      } else {
        provider.addSavings(savings);
      }

      Navigator.pop(context);
    }
  }
}

