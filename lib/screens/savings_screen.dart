import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/savings.dart';
import '../providers/savings_provider.dart';
import '../theme/app_theme.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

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

class _SavingsScreenState extends State<SavingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetAmountController = TextEditingController();
  bool _showNewTargetForm = false;

  double _parseAmount(String value) {
    // Remove all non-digit characters
    final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
    return double.tryParse(digitsOnly) ?? 0.0;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SavingsProvider>().loadSavings();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SavingsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tabungan'),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadSavings(),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : _buildSavingsList(context, provider),
      ),
    );
  }

  Widget _buildSavingsList(BuildContext context, SavingsProvider provider) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTotalSavingsCard(context, provider),
          const SizedBox(height: 24),
          _buildNewTargetForm(context, provider),
          const SizedBox(height: 24),
          if (provider.savings.isNotEmpty) ...[
            const Text(
              'Daftar Tabungan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            ...provider.savings.map((saving) => _buildSavingsCard(context, saving, provider)),
            const SizedBox(height: 24),
            _buildDepositButton(context, provider),
          ],
        ],
      ),
    );
  }

  Widget _buildTotalSavingsCard(BuildContext context, SavingsProvider provider) {
    return FutureBuilder<double>(
      future: provider.getTotalSavings(),
      builder: (context, snapshot) {
        final total = snapshot.data ?? 0.0;
        final targetTotal = provider.savings.fold<double>(
          0.0,
          (sum, saving) => sum + saving.targetAmount,
        );
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.incomeColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.incomeColor.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.savings,
                    color: AppTheme.incomeColor,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Total Tabungan',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Rp ${NumberFormat('#,###').format(total)}',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Target total: Rp ${NumberFormat('#,###').format(targetTotal)}',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNewTargetForm(BuildContext context, SavingsProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Target Tabungan Baru',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          if (!_showNewTargetForm) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _showNewTargetForm = true;
                  });
                },
                icon: const Icon(Icons.add),
                label: const Text('Tambah Target Baru'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.primaryColor,
                  side: BorderSide(color: AppTheme.primaryColor),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Target',
                      hintText: 'Contoh: Liburan, Gadget Baru, Dana Darurat',
                      prefixIcon: Icon(Icons.savings),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Nama target tidak boleh kosong';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _targetAmountController,
                    decoration: const InputDecoration(
                      labelText: 'Target Jumlah (Rp)',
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
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _showNewTargetForm = false;
                              _nameController.clear();
                              _targetAmountController.clear();
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.textSecondary,
                            side: BorderSide(color: Colors.grey.shade300),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState!.validate()) {
                              final now = DateTime.now();
                              final savings = Savings(
                                id: DateTime.now().millisecondsSinceEpoch.toString(),
                                name: _nameController.text.trim(),
                                targetAmount: _parseAmount(_targetAmountController.text),
                                currentAmount: 0.0,
                                purpose: _nameController.text.trim(),
                                createdAt: now,
                                updatedAt: now,
                              );
                              provider.addSavings(savings);
                              setState(() {
                                _showNewTargetForm = false;
                                _nameController.clear();
                                _targetAmountController.clear();
                              });
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.incomeColor,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Simpan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDepositButton(BuildContext context, SavingsProvider provider) {
    if (provider.savings.isEmpty) return const SizedBox.shrink();
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _showSelectSavingsDialog(context, provider),
        icon: const Icon(Icons.account_balance_wallet, size: 24),
        label: const Text(
          'Setor Tabungan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.incomeColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  void _showSelectSavingsDialog(BuildContext context, SavingsProvider provider) {
    if (provider.savings.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Pilih Tabungan'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: provider.savings.length,
            itemBuilder: (context, index) {
              final saving = provider.savings[index];
              return ListTile(
                leading: Icon(Icons.savings, color: AppTheme.primaryColor),
                title: Text(saving.name),
                subtitle: Text(
                  'Rp ${NumberFormat('#,###').format(saving.currentAmount)} / Rp ${NumberFormat('#,###').format(saving.targetAmount)}',
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showAddAmountDialog(context, saving, provider, true);
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsCard(BuildContext context, Savings saving, SavingsProvider provider) {
    final progress = saving.progressPercentage;
    final isCompleted = saving.isCompleted;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isCompleted
              ? AppTheme.incomeColor.withOpacity(0.3)
              : Colors.grey.withOpacity(0.1),
          width: isCompleted ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      saving.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showDeleteDialog(context, saving, provider),
                icon: const Icon(Icons.delete_outline),
                color: AppTheme.expenseColor,
                tooltip: 'Hapus',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Rp ${NumberFormat('#,###').format(saving.currentAmount)} / Rp ${NumberFormat('#,###').format(saving.targetAmount)}',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress / 100,
              minHeight: 8,
              backgroundColor: Colors.grey.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                isCompleted ? AppTheme.incomeColor : AppTheme.primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${progress.toStringAsFixed(1)}% tercapai',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddAmountDialog(
    BuildContext context,
    Savings saving,
    SavingsProvider provider,
    bool isAdd,
  ) {
    final amountController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isAdd ? 'Setor Tabungan' : 'Tarik Tabungan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAdd
                  ? 'Masukkan jumlah yang ingin Anda setor ke tabungan "${saving.name}"'
                  : 'Masukkan jumlah yang ingin Anda tarik dari tabungan "${saving.name}"',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah',
                hintText: 'Masukkan jumlah',
                prefixText: 'Rp ',
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text);
              if (amount != null && amount > 0) {
                final newAmount = isAdd
                    ? saving.currentAmount + amount
                    : (saving.currentAmount - amount).clamp(0.0, double.infinity);
                provider.updateSavings(
                  saving.copyWith(
                    currentAmount: newAmount,
                    updatedAt: DateTime.now(),
                  ),
                );
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Masukkan jumlah yang valid'),
                    backgroundColor: AppTheme.expenseColor,
                  ),
                );
              }
            },
            child: Text(isAdd ? 'Setor' : 'Tarik'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    Savings saving,
    SavingsProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tabungan'),
        content: Text('Apakah Anda yakin ingin menghapus tabungan "${saving.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              provider.deleteSavings(saving.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.expenseColor,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}

