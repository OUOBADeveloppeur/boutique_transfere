class NetworkModel {
  final String id;
  final String name;
  final String initial; 
  final double currentBalance;

  NetworkModel({
    required this.id,
    required this.name,
    required this.initial,
    required this.currentBalance,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'initial': initial,
      'currentBalance': currentBalance,
    };
  }

  factory NetworkModel.fromMap(Map<String, dynamic> map) {
    return NetworkModel(
      id: map['id'],
      name: map['name'],
      initial: map['initial'],
      currentBalance: (map['currentBalance'] as num).toDouble(),
    );
  }
}
