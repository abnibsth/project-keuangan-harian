import 'transaction.dart';

class Category {
  final String name;
  final String icon;
  final TransactionType type;

  Category({
    required this.name,
    required this.icon,
    required this.type,
  });
}

final List<Category> incomeCategories = [
  Category(name: 'Gaji', icon: '💰', type: TransactionType.income),
  Category(name: 'Bonus', icon: '🎁', type: TransactionType.income),
  Category(name: 'Investasi', icon: '📈', type: TransactionType.income),
  Category(name: 'Lainnya', icon: '💵', type: TransactionType.income),
];

final List<Category> expenseCategories = [
  Category(name: 'Makanan', icon: '🍔', type: TransactionType.expense),
  Category(name: 'Transportasi', icon: '🚗', type: TransactionType.expense),
  Category(name: 'Belanja', icon: '🛒', type: TransactionType.expense),
  Category(name: 'Hiburan', icon: '🎬', type: TransactionType.expense),
  Category(name: 'Tagihan', icon: '💳', type: TransactionType.expense),
  Category(name: 'Kesehatan', icon: '🏥', type: TransactionType.expense),
  Category(name: 'Pendidikan', icon: '📚', type: TransactionType.expense),
  Category(name: 'Lainnya', icon: '📦', type: TransactionType.expense),
];

