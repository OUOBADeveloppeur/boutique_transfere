enum TransactionType { deposit, withdrawal, transfer }

enum TransactionStatus { completed, cancelled }

class TransactionModel {
  final String id;
  final TransactionType type;
  final double amount;
  final double commission;
  final DateTime date;
  final String networkId; // 'orange', 'moov', 'telecel'
  final String customerPhone;
  final String customerName;
  final String? cnibNumber;
  final String? cnibImagePath;
  final String? reference;
  final String agentId;
  final String agentName;
  final TransactionStatus status;
  final String? cancelReason;
  final String? notes;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    this.commission = 0.0,
    required this.date,
    required this.networkId,
    required this.customerPhone,
    this.customerName = '',
    this.cnibNumber,
    this.cnibImagePath,
    this.reference,
    this.agentId = '',
    this.agentName = 'Guichet',
    this.status = TransactionStatus.completed,
    this.cancelReason,
    this.notes,
  });

  bool get isDeposit => type == TransactionType.deposit;
  bool get isWithdrawal => type == TransactionType.withdrawal;

  /// Compatibilité ascendante avec le reste du code
  bool get isCredit => type == TransactionType.deposit;

  bool get isCancelled => status == TransactionStatus.cancelled;
  bool get isActive => status == TransactionStatus.completed;

  bool get hasKyc =>
      (cnibNumber != null && cnibNumber!.trim().isNotEmpty) ||
      (cnibImagePath != null && cnibImagePath!.trim().isNotEmpty);

  /// Impact sur la Caisse Espèces (Cash) :
  /// - Dépôt client = le client remet du cash (+amount)
  /// - Retrait client = le gérant donne du cash (-amount)
  double get cashImpact => isDeposit ? amount : -amount;

  /// Impact sur la Flotte Électronique (UV) :
  /// - Dépôt client = le gérant envoie de l'UV au client (-amount)
  /// - Retrait client = le gérant reçoit de l'UV du client (+amount)
  double get uvImpact => isDeposit ? -amount : amount;

  String get typeLabel {
    switch (type) {
      case TransactionType.deposit:
        return 'Dépôt';
      case TransactionType.withdrawal:
        return 'Retrait';
      case TransactionType.transfer:
        return 'Transfert';
    }
  }

  String get displayCustomer =>
      customerName.trim().isNotEmpty ? customerName.trim() : customerPhone;

  TransactionModel copyWith({
    String? id,
    TransactionType? type,
    double? amount,
    double? commission,
    DateTime? date,
    String? networkId,
    String? customerPhone,
    String? customerName,
    String? cnibNumber,
    String? cnibImagePath,
    String? reference,
    String? agentId,
    String? agentName,
    TransactionStatus? status,
    String? cancelReason,
    String? notes,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      commission: commission ?? this.commission,
      date: date ?? this.date,
      networkId: networkId ?? this.networkId,
      customerPhone: customerPhone ?? this.customerPhone,
      customerName: customerName ?? this.customerName,
      cnibNumber: cnibNumber ?? this.cnibNumber,
      cnibImagePath: cnibImagePath ?? this.cnibImagePath,
      reference: reference ?? this.reference,
      agentId: agentId ?? this.agentId,
      agentName: agentName ?? this.agentName,
      status: status ?? this.status,
      cancelReason: cancelReason ?? this.cancelReason,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'commission': commission,
      'date': date.toIso8601String(),
      'networkId': networkId,
      'customerPhone': customerPhone,
      'customerName': customerName,
      'cnibNumber': cnibNumber,
      'cnibImagePath': cnibImagePath,
      'reference': reference,
      'agentId': agentId,
      'agentName': agentName,
      'status': status.name,
      'cancelReason': cancelReason,
      'notes': notes,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    final typeStr = (map['type'] as String?) ?? 'deposit';
    final statusStr = (map['status'] as String?) ?? 'completed';
    return TransactionModel(
      id: map['id'] as String,
      type: TransactionType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => TransactionType.deposit,
      ),
      amount: (map['amount'] as num).toDouble(),
      commission: map['commission'] != null
          ? (map['commission'] as num).toDouble()
          : 0.0,
      date: DateTime.parse(map['date'] as String),
      networkId: map['networkId'] as String,
      customerPhone: map['customerPhone'] as String,
      customerName: (map['customerName'] as String?) ?? '',
      cnibNumber: map['cnibNumber'] as String?,
      cnibImagePath: map['cnibImagePath'] as String?,
      reference: map['reference'] as String?,
      agentId: (map['agentId'] as String?) ?? '',
      agentName: (map['agentName'] as String?) ?? 'Guichet',
      status: TransactionStatus.values.firstWhere(
        (s) => s.name == statusStr,
        orElse: () => TransactionStatus.completed,
      ),
      cancelReason: map['cancelReason'] as String?,
      notes: map['notes'] as String?,
    );
  }
}
