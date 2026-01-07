class Savings {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final String purpose;
  final DateTime createdAt;
  final DateTime updatedAt;

  Savings({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.purpose,
    required this.createdAt,
    required this.updatedAt,
  });

  double get progressPercentage {
    if (targetAmount == 0) return 0.0;
    return (currentAmount / targetAmount * 100).clamp(0.0, 100.0);
  }

  bool get isCompleted => currentAmount >= targetAmount;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'purpose': purpose,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Savings.fromJson(Map<String, dynamic> json) {
    return Savings(
      id: json['id'],
      name: json['name'],
      targetAmount: json['targetAmount'].toDouble(),
      currentAmount: json['currentAmount'].toDouble(),
      purpose: json['purpose'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  // Factory untuk membaca dari Supabase (format snake_case)
  factory Savings.fromJsonSupabase(Map<String, dynamic> json) {
    return Savings(
      id: json['id'] as String,
      name: json['name'] as String,
      targetAmount: (json['target_amount'] as num).toDouble(),
      currentAmount: (json['current_amount'] as num).toDouble(),
      purpose: json['purpose'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Savings copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? purpose,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Savings(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      purpose: purpose ?? this.purpose,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

