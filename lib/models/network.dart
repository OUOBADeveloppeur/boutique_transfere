class NetworkModel {
  final String id;
  final String name;
  final String shortName;
  final String initial;
  final double currentBalance;
  final double minAlertThreshold;
  final double commissionRate; // en % (ex: 0.6 pour 0.6%)
  final String depositUssdTemplate;
  final String withdrawalUssdTemplate;
  final bool isActive;

  NetworkModel({
    required this.id,
    required this.name,
    String? shortName,
    required this.initial,
    required this.currentBalance,
    this.minAlertThreshold = 50000.0,
    this.commissionRate = 0.6,
    String? depositUssdTemplate,
    String? withdrawalUssdTemplate,
    this.isActive = true,
  })  : shortName = shortName ?? name.split(' ').first,
        depositUssdTemplate = depositUssdTemplate ?? _defaultDepositUssd(id),
        withdrawalUssdTemplate =
            withdrawalUssdTemplate ?? _defaultWithdrawalUssd(id);

  static String _defaultDepositUssd(String id) {
    switch (id) {
      case 'orange':
        return '*144*2*1*{phone}*{amount}#';
      case 'moov':
        return '*155*4*1*{phone}*{amount}#';
      case 'telecel':
        return '*166*2*1*{phone}*{amount}#';
      default:
        return '*144*{phone}*{amount}#';
    }
  }

  static String _defaultWithdrawalUssd(String id) {
    switch (id) {
      case 'orange':
        return '*144*3*1*{phone}*{amount}#';
      case 'moov':
        return '*155*5*1*{phone}*{amount}#';
      case 'telecel':
        return '*166*3*1*{phone}*{amount}#';
      default:
        return '*144*{phone}*{amount}#';
    }
  }

  bool get isLowBalance => currentBalance < minAlertThreshold;

  double get healthRatio {
    if (minAlertThreshold <= 0) return 1.0;
    final target = minAlertThreshold * 4;
    return (currentBalance / target).clamp(0.0, 1.0);
  }

  String buildUssd({
    required bool isDeposit,
    required String phone,
    required double amount,
  }) {
    final cleanPhone = phone.replaceAll(RegExp(r'\s+'), '');
    final amt = amount.toInt().toString();
    final template = isDeposit ? depositUssdTemplate : withdrawalUssdTemplate;
    return template
        .replaceAll('{phone}', cleanPhone)
        .replaceAll('{amount}', amt);
  }

  double computeCommission(double amount) {
    return (amount * (commissionRate / 100)).roundToDouble();
  }

  NetworkModel copyWith({
    String? id,
    String? name,
    String? shortName,
    String? initial,
    double? currentBalance,
    double? minAlertThreshold,
    double? commissionRate,
    String? depositUssdTemplate,
    String? withdrawalUssdTemplate,
    bool? isActive,
  }) {
    return NetworkModel(
      id: id ?? this.id,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      initial: initial ?? this.initial,
      currentBalance: currentBalance ?? this.currentBalance,
      minAlertThreshold: minAlertThreshold ?? this.minAlertThreshold,
      commissionRate: commissionRate ?? this.commissionRate,
      depositUssdTemplate: depositUssdTemplate ?? this.depositUssdTemplate,
      withdrawalUssdTemplate:
          withdrawalUssdTemplate ?? this.withdrawalUssdTemplate,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'shortName': shortName,
      'initial': initial,
      'currentBalance': currentBalance,
      'minAlertThreshold': minAlertThreshold,
      'commissionRate': commissionRate,
      'depositUssdTemplate': depositUssdTemplate,
      'withdrawalUssdTemplate': withdrawalUssdTemplate,
      'isActive': isActive ? 1 : 0,
    };
  }

  factory NetworkModel.fromMap(Map<String, dynamic> map) {
    final id = map['id'] as String;
    return NetworkModel(
      id: id,
      name: map['name'] as String,
      shortName: (map['shortName'] as String?) ??
          (map['name'] as String).split(' ').first,
      initial: map['initial'] as String,
      currentBalance: (map['currentBalance'] as num).toDouble(),
      minAlertThreshold: map['minAlertThreshold'] != null
          ? (map['minAlertThreshold'] as num).toDouble()
          : 50000.0,
      commissionRate: map['commissionRate'] != null
          ? (map['commissionRate'] as num).toDouble()
          : 0.6,
      depositUssdTemplate:
          (map['depositUssdTemplate'] as String?) ?? _defaultDepositUssd(id),
      withdrawalUssdTemplate: (map['withdrawalUssdTemplate'] as String?) ??
          _defaultWithdrawalUssd(id),
      isActive: map['isActive'] == null
          ? true
          : (map['isActive'] == 1 || map['isActive'] == true),
    );
  }
}
