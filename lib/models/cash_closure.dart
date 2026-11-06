class CashClosureModel {
  final String id;
  final DateTime date;
  final double expectedCash;
  final double countedCash;
  final double totalUvSnapshot;
  final int transactionsCount;
  final double commissionsEarned;
  final String closedBy;
  final String notes;

  CashClosureModel({
    required this.id,
    DateTime? date,
    required this.expectedCash,
    required this.countedCash,
    required this.totalUvSnapshot,
    required this.transactionsCount,
    required this.commissionsEarned,
    required this.closedBy,
    this.notes = '',
  }) : date = date ?? DateTime.now();

  double get discrepancy => countedCash - expectedCash;
  bool get isBalanced => discrepancy.abs() < 1;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'expectedCash': expectedCash,
      'countedCash': countedCash,
      'totalUvSnapshot': totalUvSnapshot,
      'transactionsCount': transactionsCount,
      'commissionsEarned': commissionsEarned,
      'closedBy': closedBy,
      'notes': notes,
    };
  }

  factory CashClosureModel.fromMap(Map<String, dynamic> map) {
    return CashClosureModel(
      id: map['id'] as String,
      date: DateTime.tryParse((map['date'] as String?) ?? '') ?? DateTime.now(),
      expectedCash: (map['expectedCash'] as num).toDouble(),
      countedCash: (map['countedCash'] as num).toDouble(),
      totalUvSnapshot: (map['totalUvSnapshot'] as num).toDouble(),
      transactionsCount: (map['transactionsCount'] as num).toInt(),
      commissionsEarned: (map['commissionsEarned'] as num).toDouble(),
      closedBy: (map['closedBy'] as String?) ?? 'Gérant',
      notes: (map['notes'] as String?) ?? '',
    );
  }
}

