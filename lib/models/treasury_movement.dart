enum TreasuryMovementType {
  cashInjection, // Apport d'espèces en caisse
  cashWithdrawal, // Retrait d'espèces / dépense / versement banque
  uvTopUp, // Recharge directe de flotte UV
  uvUnload, // Déchargement de flotte UV
  rebalanceCashToUv, // Achat d'UV avec le Cash de la caisse (-Cash, +UV)
  rebalanceUvToCash, // Conversion d'UV contre du Cash (+Cash, -UV)
  cashClosureAdjustment, // Ajustement suite à arrêté de caisse
}

class TreasuryMovementModel {
  final String id;
  final TreasuryMovementType type;
  final double amount;
  final String? networkId; // concerné si UV ou rééquilibrage
  final String note;
  final String performedBy;
  final DateTime date;

  TreasuryMovementModel({
    required this.id,
    required this.type,
    required this.amount,
    this.networkId,
    required this.note,
    required this.performedBy,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  String get title {
    switch (type) {
      case TreasuryMovementType.cashInjection:
        return 'Apport Espèces Caisse';
      case TreasuryMovementType.cashWithdrawal:
        return 'Décaissement / Sortie Cash';
      case TreasuryMovementType.uvTopUp:
        return 'Approvisionnement Flotte UV';
      case TreasuryMovementType.uvUnload:
        return 'Retrait Flotte UV';
      case TreasuryMovementType.rebalanceCashToUv:
        return 'Conversion Cash → Flotte UV';
      case TreasuryMovementType.rebalanceUvToCash:
        return 'Conversion Flotte UV → Cash';
      case TreasuryMovementType.cashClosureAdjustment:
        return 'Ajustement Pointage Caisse';
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'networkId': networkId,
      'note': note,
      'performedBy': performedBy,
      'date': date.toIso8601String(),
    };
  }

  factory TreasuryMovementModel.fromMap(Map<String, dynamic> map) {
    final typeStr = (map['type'] as String?) ?? 'cashInjection';
    return TreasuryMovementModel(
      id: map['id'] as String,
      type: TreasuryMovementType.values.firstWhere(
        (t) => t.name == typeStr,
        orElse: () => TreasuryMovementType.cashInjection,
      ),
      amount: (map['amount'] as num).toDouble(),
      networkId: map['networkId'] as String?,
      note: (map['note'] as String?) ?? '',
      performedBy: (map['performedBy'] as String?) ?? 'Admin',
      date: DateTime.tryParse((map['date'] as String?) ?? '') ?? DateTime.now(),
    );
  }
}

