enum TransactionType { deposit, withdrawal, transfer }

class TransactionModel {
  final String id;
  final TransactionType type;
  final double amount;
  final DateTime date;
  final String networkId; // eg: 'orange', 'moov', 'mtn'
  final String customerPhone;
  final String? cnibImagePath; // Photo de la CNIB
  final String? reference;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.date,
    required this.networkId,
    required this.customerPhone,
    this.cnibImagePath,
    this.reference,
  });

  bool get isCredit => type == TransactionType.deposit;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.toString().split('.').last,
      'amount': amount,
      'date': date.toIso8601String(),
      'networkId': networkId,
      'customerPhone': customerPhone,
      'cnibImagePath': cnibImagePath,
      'reference': reference,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'],
      type: TransactionType.values.firstWhere(
            (e) => e.toString().split('.').last == map['type'],
            orElse: () => TransactionType.deposit,
          ),
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      networkId: map['networkId'],
      customerPhone: map['customerPhone'],
      cnibImagePath: map['cnibImagePath'],
      reference: map['reference'],
    );
  }
}
