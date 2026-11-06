import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/transaction.dart';
import '../models/network.dart';
import '../models/user.dart';
import '../models/treasury_movement.dart';
import '../models/cash_closure.dart';
import '../services/database_helper.dart';
import '../theme/app_theme.dart';

class CustomerSummary {
  final String phone;
  final String name;
  final String? cnibNumber;
  final bool hasPhoto;
  final int transactionCount;
  final double totalVolume;
  final DateTime lastVisit;

  CustomerSummary({
    required this.phone,
    required this.name,
    this.cnibNumber,
    required this.hasPhoto,
    required this.transactionCount,
    required this.totalVolume,
    required this.lastVisit,
  });
}

class DailyChartPoint {
  final DateTime day;
  final String label;
  final double deposits;
  final double withdrawals;

  DailyChartPoint({
    required this.day,
    required this.label,
    required this.deposits,
    required this.withdrawals,
  });
}

class AppProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  List<NetworkModel> _networks = [];
  List<UserModel> _users = [];
  List<TreasuryMovementModel> _treasuryMovements = [];
  List<CashClosureModel> _cashClosures = [];

  UserModel? _currentUser;
  bool _isLoading = true;
  bool _isBalanceVisible = true;
  int _dashboardTabIndex = 0;

  // Paramètres boutique
  String _shopName = 'Espace FasoTransfert';
  double _cashBalance = 0.0;
  double _cnibRequiredThreshold = 50000.0;
  bool _autoLaunchUssd = true;
  String _adminServerUrl = 'http://10.0.2.2:3000';
  DateTime? _lastSyncAt;

  // Getters principaux
  List<TransactionModel> get transactions => _transactions;
  List<TransactionModel> get activeTransactions =>
      _transactions.where((t) => t.isActive).toList();
  List<NetworkModel> get networks => _networks;
  List<UserModel> get users => _users;
  List<TreasuryMovementModel> get treasuryMovements => _treasuryMovements;
  List<CashClosureModel> get cashClosures => _cashClosures;

  UserModel? get currentUser => _currentUser;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isLoading => _isLoading;
  bool get isBalanceVisible => _isBalanceVisible;
  int get dashboardTabIndex => _dashboardTabIndex;

  String get shopName => _shopName;
  double get cashBalance => _cashBalance;
  double get cnibRequiredThreshold => _cnibRequiredThreshold;
  bool get autoLaunchUssd => _autoLaunchUssd;
  String get adminServerUrl => _adminServerUrl;
  DateTime? get lastSyncAt => _lastSyncAt;

  /// Solde Électronique Total (Flotte UV tous réseaux confondus)
  double get totalBalance =>
      _networks.fold(0.0, (sum, network) => sum + network.currentBalance);

  /// Patrimoine Total de la boutique (Espèces Caisse + Flotte UV)
  double get totalCapital => _cashBalance + totalBalance;

  AppProvider() {
    loadData();
  }

  void setDashboardTab(int index) {
    _dashboardTabIndex = index;
    notifyListeners();
  }

  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    final settings = await DatabaseHelper.instance.getAllSettings();
    _shopName = settings['shopName'] ?? 'Espace FasoTransfert';
    _cashBalance = double.tryParse(settings['cashBalance'] ?? '') ?? 250000.0;
    _cnibRequiredThreshold =
        double.tryParse(settings['cnibRequiredThreshold'] ?? '') ?? 50000.0;
    _autoLaunchUssd = (settings['autoLaunchUssd'] ?? '1') == '1';
    _adminServerUrl = settings['adminServerUrl'] ?? 'http://10.0.2.2:3000';

    _networks = await DatabaseHelper.instance.getNetworks();
    _transactions = await DatabaseHelper.instance.getTransactions();
    _users = await DatabaseHelper.instance.getUsers();
    _treasuryMovements = await DatabaseHelper.instance.getTreasuryMovements();
    _cashClosures = await DatabaseHelper.instance.getCashClosures();

    // Actualiser la référence de l'utilisateur connecté s'il existe
    if (_currentUser != null) {
      try {
        _currentUser = _users.firstWhere((u) => u.id == _currentUser!.id);
      } catch (_) {}
    }

    _isLoading = false;
    notifyListeners();
  }

  // === AUTHENTIFICATION & GESTION DES COMPTES ===
  Future<String?> loginWithFeedback(String identifier, String password) async {
    final user = await DatabaseHelper.instance.loginUser(identifier, password);
    if (user == null) {
      return 'Identifiant ou mot de passe incorrect.';
    }
    if (!user.isActive) {
      return 'Ce compte est actuellement suspendu. Contactez l\'administrateur.';
    }
    _currentUser = user;
    _dashboardTabIndex = 0;
    notifyListeners();
    return null;
  }

  Future<bool> login(String email, String password) async {
    final err = await loginWithFeedback(email, password);
    return err == null;
  }

  Future<void> quickLoginUser(UserModel user) async {
    if (!user.isActive) return;
    _currentUser = user;
    _dashboardTabIndex = 0;
    notifyListeners();
  }

  Future<bool> signup(
    String name,
    String email,
    String password, {
    String phone = '',
    UserRole role = UserRole.admin,
    String kioskName = 'Boutique Principale',
  }) async {
    try {
      final user = UserModel(
        id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        email: email,
        phone: phone,
        password: password,
        role: role,
        kioskName: kioskName,
      );
      await DatabaseHelper.instance.createUser(user);
      _users = await DatabaseHelper.instance.getUsers();
      _currentUser = user;
      _dashboardTabIndex = 0;
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    _dashboardTabIndex = 0;
    notifyListeners();
  }

  void toggleBalanceVisibility() {
    _isBalanceVisible = !_isBalanceVisible;
    notifyListeners();
  }

  // === INDICATEURS JOURNALIERS & PÉRIODIQUES ===
  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  List<TransactionModel> get todayTransactions {
    final today = DateTime.now();
    return activeTransactions.where((t) => _isSameDay(t.date, today)).toList();
  }

  double get totalDepositsToday => todayTransactions
      .where((t) => t.isDeposit)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalWithdrawalsToday => todayTransactions
      .where((t) => t.isWithdrawal)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get commissionsToday =>
      todayTransactions.fold(0.0, (sum, t) => sum + t.commission);

  double get commissionsWeek {
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    return activeTransactions
        .where((t) => t.date.isAfter(cutoff))
        .fold(0.0, (sum, t) => sum + t.commission);
  }

  double get commissionsMonth {
    final now = DateTime.now();
    return activeTransactions
        .where((t) => t.date.year == now.year && t.date.month == now.month)
        .fold(0.0, (sum, t) => sum + t.commission);
  }

  double get volumeToday =>
      todayTransactions.fold(0.0, (sum, t) => sum + t.amount);

  // === ALERTES INTELLIGENTES ===
  List<NetworkModel> get lowBalanceNetworks =>
      _networks.where((n) => n.isActive && n.isLowBalance).toList();

  List<TransactionModel> get highValueMissingKycTransactions =>
      activeTransactions
          .where((t) => t.amount >= _cnibRequiredThreshold && !t.hasKyc)
          .toList();

  bool get isLowCash => _cashBalance < 50000.0;

  NetworkModel? getNetworkById(String id) {
    try {
      return _networks.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  // === RECONNAISSANCE CLIENT & ANNUAIRE ===
  TransactionModel? findLastTransactionByPhone(String rawPhone) {
    final clean = rawPhone.replaceAll(RegExp(r'\s+'), '');
    if (clean.length < 6) return null;
    try {
      return _transactions.firstWhere(
        (t) =>
            t.customerPhone.replaceAll(RegExp(r'\s+'), '') == clean &&
            (t.customerName.isNotEmpty || t.hasKyc),
      );
    } catch (_) {
      return null;
    }
  }

  List<CustomerSummary> get customerSummaries {
    final Map<String, List<TransactionModel>> grouped = {};
    for (final tx in activeTransactions) {
      final key = tx.customerPhone.replaceAll(RegExp(r'\s+'), '');
      grouped.putIfAbsent(key, () => []).add(tx);
    }

    final summaries = grouped.entries.map((entry) {
      final list = entry.value..sort((a, b) => b.date.compareTo(a.date));
      final latestWithName = list.firstWhere(
        (t) => t.customerName.trim().isNotEmpty,
        orElse: () => list.first,
      );
      final latestWithCnib = list.firstWhere(
        (t) => t.cnibNumber != null && t.cnibNumber!.trim().isNotEmpty,
        orElse: () => list.first,
      );
      return CustomerSummary(
        phone: list.first.customerPhone,
        name: latestWithName.customerName.trim().isNotEmpty
            ? latestWithName.customerName.trim()
            : 'Client occasionnel',
        cnibNumber: latestWithCnib.cnibNumber,
        hasPhoto: list.any(
          (t) => t.cnibImagePath != null && t.cnibImagePath!.isNotEmpty,
        ),
        transactionCount: list.length,
        totalVolume: list.fold(0.0, (s, t) => s + t.amount),
        lastVisit: list.first.date,
      );
    }).toList();

    summaries.sort((a, b) => b.totalVolume.compareTo(a.totalVolume));
    return summaries;
  }

  // === ANALYTIQUE GRAPHIQUE ===
  List<DailyChartPoint> get dailyVolumeLast7Days {
    final now = DateTime.now();
    final List<DailyChartPoint> points = [];
    const weekdayLabels = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

    for (int i = 6; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: i));
      final dayTxs = activeTransactions.where((t) => _isSameDay(t.date, d));
      final dep = dayTxs
          .where((t) => t.isDeposit)
          .fold(0.0, (s, t) => s + t.amount);
      final wit = dayTxs
          .where((t) => t.isWithdrawal)
          .fold(0.0, (s, t) => s + t.amount);
      points.add(
        DailyChartPoint(
          day: d,
          label: i == 0 ? 'Auj.' : weekdayLabels[d.weekday - 1],
          deposits: dep,
          withdrawals: wit,
        ),
      );
    }
    return points;
  }

  Map<String, double> get volumeByNetwork {
    final Map<String, double> result = {
      for (final n in _networks) n.id: 0.0,
    };
    for (final tx in activeTransactions) {
      result[tx.networkId] = (result[tx.networkId] ?? 0.0) + tx.amount;
    }
    return result;
  }

  Map<String, double> get commissionsByNetwork {
    final Map<String, double> result = {
      for (final n in _networks) n.id: 0.0,
    };
    for (final tx in activeTransactions) {
      result[tx.networkId] = (result[tx.networkId] ?? 0.0) + tx.commission;
    }
    return result;
  }

  // === OPÉRATIONS GUICHET (DÉPÔT & RETRAIT) ===
  Future<TransactionModel> addTransaction({
    required TransactionType type,
    required double amount,
    required String networkId,
    required String customerPhone,
    String customerName = '',
    String? cnibNumber,
    String? cnibImagePath,
    String? customReference,
    String? notes,
  }) async {
    final networkIndex = _networks.indexWhere((n) => n.id == networkId);
    if (networkIndex == -1) {
      throw Exception('Réseau introuvable.');
    }
    final network = _networks[networkIndex];
    if (!network.isActive) {
      throw Exception(
        'Le réseau ${network.name} est temporairement désactivé par l\'administration.',
      );
    }

    // Logique réelle de kiosque Mobile Money :
    // - DÉPÔT Client : Le client donne du CASH (+Cash Caisse) et reçoit de l'UV (-Solde Réseau)
    // - RETRAIT Client : Le client envoie de l'UV (+Solde Réseau) et reçoit du CASH (-Cash Caisse)
    double newNetworkBalance = network.currentBalance;
    double newCashBalance = _cashBalance;

    if (type == TransactionType.deposit) {
      if (network.currentBalance < amount) {
        throw Exception(
          'Flotte UV ${network.shortName} insuffisante (${AppFormatters.fcfa(network.currentBalance)} disponible). Approvisionnez le réseau.',
        );
      }
      newNetworkBalance -= amount;
      newCashBalance += amount;
    } else if (type == TransactionType.withdrawal) {
      if (_cashBalance < amount) {
        throw Exception(
          'Espèces en caisse insuffisantes (${AppFormatters.fcfa(_cashBalance)} disponible). Alimentez la caisse.',
        );
      }
      newNetworkBalance += amount;
      newCashBalance -= amount;
    }

    final commission = network.computeCommission(amount);
    final prefix = networkId == 'orange'
        ? 'OM'
        : networkId == 'moov'
            ? 'MV'
            : 'TL';
    final autoRef =
        '$prefix-${DateFormat('ddHHmm').format(DateTime.now())}-${DateTime.now().second.toString().padLeft(2, '0')}';

    final newTransaction = TransactionModel(
      id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      amount: amount,
      commission: commission,
      date: DateTime.now(),
      networkId: networkId,
      customerPhone: customerPhone.trim(),
      customerName: customerName.trim(),
      cnibNumber: cnibNumber?.trim().isEmpty == true ? null : cnibNumber?.trim(),
      cnibImagePath: cnibImagePath,
      reference: (customReference != null && customReference.trim().isNotEmpty)
          ? customReference.trim()
          : autoRef,
      agentId: _currentUser?.id ?? 'guichet',
      agentName: _currentUser?.name ?? 'Gérant Guichet',
      notes: notes,
    );

    await DatabaseHelper.instance.addTransaction(newTransaction);
    await DatabaseHelper.instance.updateNetworkBalance(
      network.id,
      newNetworkBalance,
    );
    await DatabaseHelper.instance.setSetting(
      'cashBalance',
      newCashBalance.toString(),
    );

    _transactions.insert(0, newTransaction);
    _networks[networkIndex] =
        network.copyWith(currentBalance: newNetworkBalance);
    _cashBalance = newCashBalance;

    notifyListeners();
    return newTransaction;
  }

  /// Extourne / Annulation sécurisée d'une transaction par l'Administrateur
  Future<void> cancelTransaction({
    required String transactionId,
    required String reason,
  }) async {
    final txIndex = _transactions.indexWhere((t) => t.id == transactionId);
    if (txIndex == -1) throw Exception('Transaction introuvable.');
    final tx = _transactions[txIndex];
    if (tx.isCancelled) throw Exception('Cette transaction est déjà annulée.');

    final netIndex = _networks.indexWhere((n) => n.id == tx.networkId);
    if (netIndex != -1) {
      final net = _networks[netIndex];
      // Inverse l'impact UV : si c'était un dépôt (-UV), on rajoute (+UV) ; si retrait (+UV), on retire (-UV)
      final restoredUv = (net.currentBalance - tx.uvImpact).clamp(0.0, double.infinity);
      await DatabaseHelper.instance.updateNetworkBalance(net.id, restoredUv);
      _networks[netIndex] = net.copyWith(currentBalance: restoredUv);
    }

    // Inverse l'impact Cash
    final restoredCash = (_cashBalance - tx.cashImpact).clamp(0.0, double.infinity);
    await DatabaseHelper.instance.setSetting(
      'cashBalance',
      restoredCash.toString(),
    );
    _cashBalance = restoredCash;

    final updatedTx = tx.copyWith(
      status: TransactionStatus.cancelled,
      cancelReason: reason.trim().isEmpty
          ? 'Extournée par l\'administration'
          : reason.trim(),
    );
    await DatabaseHelper.instance.updateTransaction(updatedTx);
    _transactions[txIndex] = updatedTx;

    notifyListeners();
  }

  // === ADMINISTRATION : GESTION DE LA TRÉSORERIE & POINTAGE ===
  Future<void> executeTreasuryMovement({
    required TreasuryMovementType type,
    required double amount,
    String? networkId,
    required String note,
  }) async {
    if (amount <= 0) throw Exception('Le montant doit être supérieur à 0.');

    double newCash = _cashBalance;
    int netIndex = -1;
    double newUv = 0.0;

    if (networkId != null) {
      netIndex = _networks.indexWhere((n) => n.id == networkId);
      if (netIndex != -1) {
        newUv = _networks[netIndex].currentBalance;
      }
    }

    switch (type) {
      case TreasuryMovementType.cashInjection:
        newCash += amount;
        break;
      case TreasuryMovementType.cashWithdrawal:
        if (newCash < amount) {
          throw Exception('Espèces en caisse insuffisantes pour ce retrait.');
        }
        newCash -= amount;
        break;
      case TreasuryMovementType.uvTopUp:
        if (netIndex == -1) throw Exception('Sélectionnez un réseau.');
        newUv += amount;
        break;
      case TreasuryMovementType.uvUnload:
        if (netIndex == -1) throw Exception('Sélectionnez un réseau.');
        if (newUv < amount) {
          throw Exception('Solde UV insuffisant sur ce réseau.');
        }
        newUv -= amount;
        break;
      case TreasuryMovementType.rebalanceCashToUv:
        if (netIndex == -1) throw Exception('Sélectionnez un réseau.');
        if (newCash < amount) {
          throw Exception(
            'Cash en caisse insuffisant pour convertir ce montant en UV.',
          );
        }
        newCash -= amount;
        newUv += amount;
        break;
      case TreasuryMovementType.rebalanceUvToCash:
        if (netIndex == -1) throw Exception('Sélectionnez un réseau.');
        if (newUv < amount) {
          throw Exception(
            'Flotte UV insuffisante sur ce réseau pour convertir en Cash.',
          );
        }
        newUv -= amount;
        newCash += amount;
        break;
      case TreasuryMovementType.cashClosureAdjustment:
        newCash = amount;
        break;
    }

    final movement = TreasuryMovementModel(
      id: 'mov_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      amount: amount,
      networkId: networkId,
      note: note.trim().isEmpty ? 'Opération de trésorerie' : note.trim(),
      performedBy: _currentUser?.name ?? 'Administrateur',
    );

    await DatabaseHelper.instance.addTreasuryMovement(movement);
    _treasuryMovements.insert(0, movement);

    if (newCash != _cashBalance) {
      _cashBalance = newCash;
      await DatabaseHelper.instance.setSetting(
        'cashBalance',
        _cashBalance.toString(),
      );
    }

    if (netIndex != -1) {
      final net = _networks[netIndex];
      _networks[netIndex] = net.copyWith(currentBalance: newUv);
      await DatabaseHelper.instance.updateNetworkBalance(net.id, newUv);
    }

    notifyListeners();
  }

  Future<CashClosureModel> recordCashClosure({
    required double countedCash,
    String notes = '',
    bool adjustCashToCounted = false,
  }) async {
    final closure = CashClosureModel(
      id: 'cls_${DateTime.now().millisecondsSinceEpoch}',
      expectedCash: _cashBalance,
      countedCash: countedCash,
      totalUvSnapshot: totalBalance,
      transactionsCount: todayTransactions.length,
      commissionsEarned: commissionsToday,
      closedBy: _currentUser?.name ?? 'Gérant',
      notes: notes.trim(),
    );

    await DatabaseHelper.instance.addCashClosure(closure);
    _cashClosures.insert(0, closure);

    if (adjustCashToCounted && !closure.isBalanced) {
      final movement = TreasuryMovementModel(
        id: 'mov_adj_${DateTime.now().millisecondsSinceEpoch}',
        type: TreasuryMovementType.cashClosureAdjustment,
        amount: closure.discrepancy.abs(),
        note:
            'Ajustement arrêté de caisse (${closure.discrepancy > 0 ? "Excédent" : "Manquant"} : ${AppFormatters.fcfa(closure.discrepancy)})',
        performedBy: _currentUser?.name ?? 'Administrateur',
      );
      await DatabaseHelper.instance.addTreasuryMovement(movement);
      _treasuryMovements.insert(0, movement);
      _cashBalance = countedCash;
      await DatabaseHelper.instance.setSetting(
        'cashBalance',
        _cashBalance.toString(),
      );
    }

    notifyListeners();
    return closure;
  }

  // === ADMINISTRATION : CONFIGURATION DES OPÉRATEURS & PARAMÈTRES ===
  Future<void> updateNetworkConfig(NetworkModel updated) async {
    final idx = _networks.indexWhere((n) => n.id == updated.id);
    if (idx == -1) return;
    await DatabaseHelper.instance.updateNetwork(updated);
    _networks[idx] = updated;
    notifyListeners();
  }

  Future<void> updateShopSettings({
    String? shopName,
    double? cnibRequiredThreshold,
    bool? autoLaunchUssd,
  }) async {
    if (shopName != null && shopName.trim().isNotEmpty) {
      _shopName = shopName.trim();
      await DatabaseHelper.instance.setSetting('shopName', _shopName);
    }
    if (cnibRequiredThreshold != null && cnibRequiredThreshold >= 0) {
      _cnibRequiredThreshold = cnibRequiredThreshold;
      await DatabaseHelper.instance.setSetting(
        'cnibRequiredThreshold',
        _cnibRequiredThreshold.toString(),
      );
    }
    if (autoLaunchUssd != null) {
      _autoLaunchUssd = autoLaunchUssd;
      await DatabaseHelper.instance.setSetting(
        'autoLaunchUssd',
        _autoLaunchUssd ? '1' : '0',
      );
    }
    notifyListeners();
  }

  // === ADMINISTRATION : GESTION DE L'ÉQUIPE (AGENTS & ADMINS) ===
  Future<void> createStaffMember({
    required String name,
    required String email,
    required String phone,
    required String password,
    required UserRole role,
    required String kioskName,
  }) async {
    final user = UserModel(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      password: password,
      role: role,
      kioskName: kioskName.trim().isEmpty ? 'Guichet' : kioskName.trim(),
    );
    await DatabaseHelper.instance.createUser(user);
    _users = await DatabaseHelper.instance.getUsers();
    notifyListeners();
  }

  Future<void> updateStaffMember(UserModel updated) async {
    await DatabaseHelper.instance.updateUser(updated);
    _users = await DatabaseHelper.instance.getUsers();
    if (_currentUser?.id == updated.id) {
      _currentUser = updated;
    }
    notifyListeners();
  }

  Future<void> resetForFreshStart({
    required double initialCash,
    required double orangeUv,
    required double moovUv,
    required double telecelUv,
  }) async {
    await DatabaseHelper.instance.resetOperationsForProduction(
      initialCash: initialCash,
      initialUvByNetwork: {
        'orange': orangeUv,
        'moov': moovUv,
        'telecel': telecelUv,
      },
    );
    await loadData();
  }

  Future<void> updateAdminServerUrl(String url) async {
    final clean = url.trim().replaceAll(RegExp(r'/$'), '');
    if (clean.isEmpty) return;
    _adminServerUrl = clean;
    await DatabaseHelper.instance.setSetting('adminServerUrl', _adminServerUrl);
    notifyListeners();
  }

  /// Synchronise les opérations et soldes du téléphone avec l'Administration Web
  Future<String> syncWithWebAdmin() async {
    if (kIsWeb) {
      return 'Synchronisation disponible depuis l\'application mobile.';
    }
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 5);
    try {
      final uri = Uri.parse('$_adminServerUrl/api/mobile-sync');
      final req = await client.postUrl(uri);
      req.headers.contentType = ContentType.json;
      final payload = {
        'kioskName': _currentUser?.kioskName ?? _shopName,
        'agent': _currentUser?.toMap(),
        'cashBalance': _cashBalance,
        'networks': _networks.map((n) => n.toMap()).toList(),
        'transactions': _transactions.map((t) => t.toMap()).toList(),
      };
      req.write(jsonEncode(payload));
      final res = await req.close();
      final body = await utf8.decodeStream(res);
      if (res.statusCode >= 200 && res.statusCode < 300) {
        final data = jsonDecode(body) as Map<String, dynamic>;
        // Appliquer les configurations opérateurs éventuellement mises à jour sur le Web Admin
        if (data['networks'] is List) {
          for (final item in (data['networks'] as List)) {
            if (item is Map<String, dynamic>) {
              final remoteNet = NetworkModel.fromMap(item);
              await updateNetworkConfig(remoteNet);
            }
          }
        }
        if (data['cashBalance'] is num) {
          _cashBalance = (data['cashBalance'] as num).toDouble();
          await DatabaseHelper.instance.setSetting(
            'cashBalance',
            _cashBalance.toString(),
          );
        }
        _lastSyncAt = DateTime.now();
        notifyListeners();
        return 'Synchronisé avec l\'Administration Web ✓';
      }
      throw Exception('Serveur Admin HTTP ${res.statusCode}');
    } finally {
      client.close(force: true);
    }
  }

  // === GÉNÉRATION DE RAPPORT HUMAIN PARTAGEABLE ===
  String generateHumanReadableReport() {
    final nowStr = DateFormat('dd/MM/yyyy à HH:mm').format(DateTime.now());
    final buffer = StringBuffer();
    buffer.writeln('📊 BILAN TRÉSORERIE — $_shopName');
    buffer.writeln('📅 Généré le $nowStr');
    buffer.writeln('──────────────────────────────');
    buffer.writeln('💼 PATRIMOINE TOTAL : ${AppFormatters.fcfa(totalCapital)}');
    buffer.writeln('💵 Espèces en Caisse : ${AppFormatters.fcfa(_cashBalance)}');
    buffer.writeln('📱 Flotte UV Totale  : ${AppFormatters.fcfa(totalBalance)}');
    for (final net in _networks) {
      buffer.writeln(
        '   • ${net.name} : ${AppFormatters.fcfa(net.currentBalance)}${net.isLowBalance ? " ⚠️ (Stock bas)" : ""}',
      );
    }
    buffer.writeln('──────────────────────────────');
    buffer.writeln('📈 ACTIVITÉ DU JOUR (${todayTransactions.length} opér.)');
    buffer.writeln('⬇️ Dépôts clients   : ${AppFormatters.fcfa(totalDepositsToday)}');
    buffer.writeln('⬆️ Retraits clients : ${AppFormatters.fcfa(totalWithdrawalsToday)}');
    buffer.writeln('✨ Commissions jour : ${AppFormatters.fcfa(commissionsToday)}');
    buffer.writeln('🏆 Commissions mois : ${AppFormatters.fcfa(commissionsMonth)}');
    buffer.writeln('──────────────────────────────');
    buffer.writeln('Généré par ${_currentUser?.name ?? "Administration"}');
    return buffer.toString();
  }
}
