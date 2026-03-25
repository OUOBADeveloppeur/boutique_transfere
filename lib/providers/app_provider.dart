import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/network.dart';
import '../models/user.dart';
import '../services/database_helper.dart';

class AppProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<NetworkModel> _networks = [];
  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isBalanceVisible = true;

  List<TransactionModel> get transactions => _transactions;
  List<NetworkModel> get networks => _networks;
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isBalanceVisible => _isBalanceVisible;

  // === AUTHENTIFICATION ===
  Future<bool> login(String email, String password) async {
    final user = await DatabaseHelper.instance.loginUser(email, password);
    if (user != null) {
      _currentUser = user;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<bool> signup(String name, String email, String password) async {
    try {
      final user = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name, 
        email: email, 
        password: password
      );
      await DatabaseHelper.instance.createUser(user);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (e) {
      return false; // Email probably exists
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  void toggleBalanceVisibility() {
    _isBalanceVisible = !_isBalanceVisible;
    notifyListeners();
  }

  double get totalBalance {
    return _networks.fold(0.0, (sum, network) => sum + network.currentBalance);
  }
  
  double get totalDepositsToday {
    final today = DateTime.now();
    return _transactions
        .where((t) => t.isCredit && _isSameDay(t.date, today))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalWithdrawalsToday {
    final today = DateTime.now();
    return _transactions
        .where((t) => !t.isCredit && _isSameDay(t.date, today))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  AppProvider() {
    loadData();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    
    _networks = await DatabaseHelper.instance.getNetworks();
    _transactions = await DatabaseHelper.instance.getTransactions();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction({
    required TransactionType type,
    required double amount,
    required String networkId,
    required String customerPhone,
    String? cnibImagePath,
  }) async {
    final newTransaction = TransactionModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(), // Pseudo-uuid temporaire
      type: type,
      amount: amount,
      date: DateTime.now(),
      networkId: networkId,
      customerPhone: customerPhone,
      cnibImagePath: cnibImagePath,
    );

    // BDD
    await DatabaseHelper.instance.addTransaction(newTransaction);
    _transactions.insert(0, newTransaction); // Au dessus de la liste

    // Réseaux
    final networkIndex = _networks.indexWhere((n) => n.id == networkId);
    if (networkIndex != -1) {
      final network = _networks[networkIndex];
      
      // Logique boutique : 
      // Si le client fait un Dépôt (Envoi aux autres) = Le solde digital de la boutique DIMINUE (-), le cash AUGMENTE (+)
      // Si le client fait un Retrait (Réception de ses proches) = Le solde digital de la boutique AUGMENTE (+)
      // Nous allons gérer le "Current Balance" comme étant le solde Électronique.
      double newBalance = network.currentBalance;
      if (type == TransactionType.deposit) {
        newBalance += amount;
      } else if (type == TransactionType.withdrawal) {
        if (newBalance < amount) {
          throw Exception('Solde insuffisant pour ce retrait !');
        }
        newBalance -= amount;
      }
      
      await DatabaseHelper.instance.updateNetworkBalance(network.id, newBalance);
      
      _networks[networkIndex] = NetworkModel(
        id: network.id, 
        name: network.name, 
        initial: network.initial, 
        currentBalance: newBalance
      );
    }

    notifyListeners();
  }
}
