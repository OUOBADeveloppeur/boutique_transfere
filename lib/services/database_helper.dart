import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/network.dart';
import '../models/user.dart';
import '../models/treasury_movement.dart';
import '../models/cash_closure.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  bool _useMemoryFallback = false;

  // Fallback mémoire (pour Web / Windows Desktop sans FFI / Tests)
  final List<UserModel> _memUsers = [];
  final List<NetworkModel> _memNetworks = [];
  final List<TransactionModel> _memTransactions = [];
  final List<TreasuryMovementModel> _memMovements = [];
  final List<CashClosureModel> _memClosures = [];
  final Map<String, String> _memSettings = {};
  bool _memInitialized = false;

  DatabaseHelper._init();

  Future<Database?> get _safeDb async {
    if (_useMemoryFallback) return null;
    if (_database != null) return _database!;
    try {
      if (kIsWeb) {
        _useMemoryFallback = true;
        _initMemorySeed();
        return null;
      }
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'transfer_pro.db');
      _database = await openDatabase(
        path,
        version: 4,
        onCreate: _createDB,
        onUpgrade: _upgradeDB,
      );
      await _ensureRequiredDefaults(_database!);
      return _database!;
    } catch (e) {
      debugPrint('SQLite fallback mémoire activé: $e');
      _useMemoryFallback = true;
      _initMemorySeed();
      return null;
    }
  }

  void _initMemorySeed() {
    if (_memInitialized) return;
    _memInitialized = true;

    _memSettings['shopName'] = 'Espace FasoTransfert';
    _memSettings['cashBalance'] = '325000';
    _memSettings['cnibRequiredThreshold'] = '50000';
    _memSettings['autoLaunchUssd'] = '1';

    _memUsers.addAll(_defaultUsers());
    _memNetworks.addAll(_defaultNetworks());
    _memTransactions.addAll(_sampleTransactions());
    _memMovements.add(
      TreasuryMovementModel(
        id: 'mov_init_1',
        type: TreasuryMovementType.cashInjection,
        amount: 300000,
        note: 'Fonds de caisse d\'ouverture boutique',
        performedBy: 'Administrateur Principal',
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
    );
  }

  List<UserModel> _defaultUsers() {
    return [
      UserModel(
        id: 'usr_admin_01',
        name: 'Issouf Ouédraogo',
        email: 'admin@kiosque.bf',
        phone: '76 00 11 22',
        password: 'admin',
        role: UserRole.admin,
        kioskName: 'Direction & Caisse Principale',
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
      ),
      UserModel(
        id: 'usr_agent_01',
        name: 'Aminata Sawadogo',
        email: 'agent@kiosque.bf',
        phone: '70 44 55 66',
        password: 'agent',
        role: UserRole.agent,
        kioskName: 'Guichet N°1 - Centre',
        isActive: true,
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
      ),
    ];
  }

  List<NetworkModel> _defaultNetworks() {
    return [
      NetworkModel(
        id: 'orange',
        name: 'Orange Money',
        shortName: 'Orange',
        initial: 'O',
        currentBalance: 285000.0,
        minAlertThreshold: 50000.0,
        commissionRate: 0.65,
        depositUssdTemplate: '*144*2*1*{phone}*{amount}#',
        withdrawalUssdTemplate: '*144*3*1*{phone}*{amount}#',
        isActive: true,
      ),
      NetworkModel(
        id: 'moov',
        name: 'Moov Money',
        shortName: 'Moov',
        initial: 'M',
        currentBalance: 195000.0,
        minAlertThreshold: 50000.0,
        commissionRate: 0.60,
        depositUssdTemplate: '*155*4*1*{phone}*{amount}#',
        withdrawalUssdTemplate: '*155*5*1*{phone}*{amount}#',
        isActive: true,
      ),
      NetworkModel(
        id: 'telecel',
        name: 'Telecel Money',
        shortName: 'Telecel',
        initial: 'T',
        currentBalance: 42000.0, // Légèrement sous le seuil pour illustrer l'alerte intelligente
        minAlertThreshold: 50000.0,
        commissionRate: 0.70,
        depositUssdTemplate: '*166*2*1*{phone}*{amount}#',
        withdrawalUssdTemplate: '*166*3*1*{phone}*{amount}#',
        isActive: true,
      ),
    ];
  }

  List<TransactionModel> _sampleTransactions() {
    final now = DateTime.now();
    return [
      TransactionModel(
        id: 'tx_demo_1',
        type: TransactionType.deposit,
        amount: 25000,
        commission: 163,
        date: now.subtract(const Duration(minutes: 28)),
        networkId: 'orange',
        customerPhone: '76 45 12 89',
        customerName: 'Salif Kaboré',
        cnibNumber: 'B14829104',
        reference: 'OM-${now.day}841',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
      ),
      TransactionModel(
        id: 'tx_demo_2',
        type: TransactionType.withdrawal,
        amount: 15000,
        commission: 90,
        date: now.subtract(const Duration(hours: 1, minutes: 40)),
        networkId: 'moov',
        customerPhone: '70 88 31 04',
        customerName: 'Fatimata Traoré',
        reference: 'MV-${now.day}519',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
      ),
      TransactionModel(
        id: 'tx_demo_3',
        type: TransactionType.deposit,
        amount: 60000,
        commission: 420,
        date: now.subtract(const Duration(hours: 3, minutes: 10)),
        networkId: 'telecel',
        customerPhone: '78 19 42 77',
        customerName: 'Boureima Zongo',
        cnibNumber: 'B09381722',
        reference: 'TL-${now.day}207',
        agentId: 'usr_admin_01',
        agentName: 'Issouf Ouédraogo',
      ),
      TransactionModel(
        id: 'tx_demo_4',
        type: TransactionType.withdrawal,
        amount: 50000,
        commission: 325,
        date: now.subtract(const Duration(days: 1, hours: 2)),
        networkId: 'orange',
        customerPhone: '75 21 90 11',
        customerName: 'Mariam Compaoré',
        cnibNumber: 'B11204981',
        reference: 'OM-HIER92',
        agentId: 'usr_agent_01',
        agentName: 'Aminata Sawadogo',
      ),
      TransactionModel(
        id: 'tx_demo_5',
        type: TransactionType.deposit,
        amount: 35000,
        commission: 210,
        date: now.subtract(const Duration(days: 2, hours: 4)),
        networkId: 'moov',
        customerPhone: '71 60 33 20',
        customerName: 'Adama Diallo',
        reference: 'MV-J2-441',
        agentId: 'usr_admin_01',
        agentName: 'Issouf Ouédraogo',
      ),
    ];
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        commission REAL DEFAULT 0,
        date TEXT NOT NULL,
        networkId TEXT NOT NULL,
        customerPhone TEXT NOT NULL,
        customerName TEXT DEFAULT '',
        cnibNumber TEXT,
        cnibImagePath TEXT,
        reference TEXT,
        agentId TEXT DEFAULT '',
        agentName TEXT DEFAULT 'Guichet',
        status TEXT DEFAULT 'completed',
        cancelReason TEXT,
        notes TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE networks (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        shortName TEXT DEFAULT '',
        initial TEXT NOT NULL,
        currentBalance REAL NOT NULL,
        minAlertThreshold REAL DEFAULT 50000,
        commissionRate REAL DEFAULT 0.6,
        depositUssdTemplate TEXT,
        withdrawalUssdTemplate TEXT,
        isActive INTEGER DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        phone TEXT DEFAULT '',
        password TEXT NOT NULL,
        role TEXT DEFAULT 'agent',
        kioskName TEXT DEFAULT 'Guichet Principal',
        isActive INTEGER DEFAULT 1,
        createdAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE treasury_movements (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        networkId TEXT,
        note TEXT NOT NULL,
        performedBy TEXT NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cash_closures (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        expectedCash REAL NOT NULL,
        countedCash REAL NOT NULL,
        totalUvSnapshot REAL NOT NULL,
        transactionsCount INTEGER NOT NULL,
        commissionsEarned REAL NOT NULL,
        closedBy TEXT NOT NULL,
        notes TEXT DEFAULT ''
      )
    ''');

    // Données initiales réalistes
    for (final net in _defaultNetworks()) {
      await db.insert('networks', net.toMap());
    }
    for (final usr in _defaultUsers()) {
      await db.insert('users', usr.toMap());
    }
    for (final tx in _sampleTransactions()) {
      await db.insert('transactions', tx.toMap());
    }

    await db.insert('settings', {'key': 'shopName', 'value': 'Espace FasoTransfert'});
    await db.insert('settings', {'key': 'cashBalance', 'value': '325000.0'});
    await db.insert('settings', {'key': 'cnibRequiredThreshold', 'value': '50000.0'});
    await db.insert('settings', {'key': 'autoLaunchUssd', 'value': '1'});

    await db.insert(
      'treasury_movements',
      TreasuryMovementModel(
        id: 'mov_init_1',
        type: TreasuryMovementType.cashInjection,
        amount: 300000,
        note: 'Fonds de caisse d\'ouverture boutique',
        performedBy: 'Issouf Ouédraogo',
        date: DateTime.now().subtract(const Duration(days: 2)),
      ).toMap(),
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _tryAlter(db, 'ALTER TABLE transactions ADD COLUMN cnibImagePath TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS users (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          password TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 4) {
      // Enrichissement transactions
      await _tryAlter(db, 'ALTER TABLE transactions ADD COLUMN commission REAL DEFAULT 0');
      await _tryAlter(db, "ALTER TABLE transactions ADD COLUMN customerName TEXT DEFAULT ''");
      await _tryAlter(db, 'ALTER TABLE transactions ADD COLUMN cnibNumber TEXT');
      await _tryAlter(db, "ALTER TABLE transactions ADD COLUMN agentId TEXT DEFAULT ''");
      await _tryAlter(db, "ALTER TABLE transactions ADD COLUMN agentName TEXT DEFAULT 'Guichet'");
      await _tryAlter(db, "ALTER TABLE transactions ADD COLUMN status TEXT DEFAULT 'completed'");
      await _tryAlter(db, 'ALTER TABLE transactions ADD COLUMN cancelReason TEXT');
      await _tryAlter(db, 'ALTER TABLE transactions ADD COLUMN notes TEXT');

      // Enrichissement networks
      await _tryAlter(db, "ALTER TABLE networks ADD COLUMN shortName TEXT DEFAULT ''");
      await _tryAlter(db, 'ALTER TABLE networks ADD COLUMN minAlertThreshold REAL DEFAULT 50000');
      await _tryAlter(db, 'ALTER TABLE networks ADD COLUMN commissionRate REAL DEFAULT 0.6');
      await _tryAlter(db, 'ALTER TABLE networks ADD COLUMN depositUssdTemplate TEXT');
      await _tryAlter(db, 'ALTER TABLE networks ADD COLUMN withdrawalUssdTemplate TEXT');
      await _tryAlter(db, 'ALTER TABLE networks ADD COLUMN isActive INTEGER DEFAULT 1');

      // Enrichissement users
      await _tryAlter(db, "ALTER TABLE users ADD COLUMN phone TEXT DEFAULT ''");
      await _tryAlter(db, "ALTER TABLE users ADD COLUMN role TEXT DEFAULT 'admin'");
      await _tryAlter(db, "ALTER TABLE users ADD COLUMN kioskName TEXT DEFAULT 'Guichet Principal'");
      await _tryAlter(db, 'ALTER TABLE users ADD COLUMN isActive INTEGER DEFAULT 1');
      await _tryAlter(db, 'ALTER TABLE users ADD COLUMN createdAt TEXT');

      // Nouvelles tables d'administration & trésorerie
      await db.execute('''
        CREATE TABLE IF NOT EXISTS settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS treasury_movements (
          id TEXT PRIMARY KEY,
          type TEXT NOT NULL,
          amount REAL NOT NULL,
          networkId TEXT,
          note TEXT NOT NULL,
          performedBy TEXT NOT NULL,
          date TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS cash_closures (
          id TEXT PRIMARY KEY,
          date TEXT NOT NULL,
          expectedCash REAL NOT NULL,
          countedCash REAL NOT NULL,
          totalUvSnapshot REAL NOT NULL,
          transactionsCount INTEGER NOT NULL,
          commissionsEarned REAL NOT NULL,
          closedBy TEXT NOT NULL,
          notes TEXT DEFAULT ''
        )
      ''');
    }
  }

  Future<void> _tryAlter(Database db, String sql) async {
    try {
      await db.execute(sql);
    } catch (_) {
      // Colonne déjà existante
    }
  }

  Future<void> _ensureRequiredDefaults(Database db) async {
    final users = await db.query('users');
    if (users.isEmpty) {
      for (final u in _defaultUsers()) {
        await db.insert('users', u.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    } else {
      final hasAdmin = users.any((u) => u['role'] == 'admin');
      if (!hasAdmin) {
        // Promouvoir le premier utilisateur existant en administrateur
        await db.update(
          'users',
          {'role': 'admin'},
          where: 'id = ?',
          whereArgs: [users.first['id']],
        );
      }
    }

    final networks = await db.query('networks');
    if (networks.isEmpty) {
      for (final n in _defaultNetworks()) {
        await db.insert('networks', n.toMap(),
            conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }

    final settingsRows = await db.query('settings');
    final keys = settingsRows.map((r) => r['key'] as String).toSet();
    if (!keys.contains('shopName')) {
      await db.insert('settings', {'key': 'shopName', 'value': 'Espace FasoTransfert'});
    }
    if (!keys.contains('cashBalance')) {
      await db.insert('settings', {'key': 'cashBalance', 'value': '250000.0'});
    }
    if (!keys.contains('cnibRequiredThreshold')) {
      await db.insert('settings', {'key': 'cnibRequiredThreshold', 'value': '50000.0'});
    }
    if (!keys.contains('autoLaunchUssd')) {
      await db.insert('settings', {'key': 'autoLaunchUssd', 'value': '1'});
    }
  }

  // === PARAMÈTRES & CAISSE ===
  Future<Map<String, String>> getAllSettings() async {
    final db = await _safeDb;
    if (db == null) return Map<String, String>.from(_memSettings);
    final rows = await db.query('settings');
    return {
      for (final r in rows) (r['key'] as String): (r['value'] as String),
    };
  }

  Future<void> setSetting(String key, String value) async {
    final db = await _safeDb;
    if (db == null) {
      _memSettings[key] = value;
      return;
    }
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // === UTILISATEURS & AGENTS ===
  Future<UserModel?> loginUser(String identifier, String password) async {
    final db = await _safeDb;
    final cleanId = identifier.trim().toLowerCase();
    if (db == null) {
      try {
        return _memUsers.firstWhere(
          (u) =>
              (u.email.toLowerCase() == cleanId ||
                  u.phone.replaceAll(' ', '') == cleanId.replaceAll(' ', '')) &&
              u.password == password,
        );
      } catch (_) {
        return null;
      }
    }
    final result = await db.query(
      'users',
      where: '(LOWER(email) = ? OR REPLACE(phone, " ", "") = ?) AND password = ?',
      whereArgs: [cleanId, cleanId.replaceAll(' ', ''), password],
    );
    if (result.isNotEmpty) {
      return UserModel.fromMap(result.first);
    }
    return null;
  }

  Future<List<UserModel>> getUsers() async {
    final db = await _safeDb;
    if (db == null) return List<UserModel>.from(_memUsers);
    final rows = await db.query('users', orderBy: 'role ASC, name ASC');
    return rows.map(UserModel.fromMap).toList();
  }

  Future<void> createUser(UserModel user) async {
    final db = await _safeDb;
    if (db == null) {
      if (_memUsers.any((u) => u.email.toLowerCase() == user.email.toLowerCase())) {
        throw Exception('Email déjà utilisé');
      }
      _memUsers.add(user);
      return;
    }
    await db.insert('users', user.toMap());
  }

  Future<void> updateUser(UserModel user) async {
    final db = await _safeDb;
    if (db == null) {
      final idx = _memUsers.indexWhere((u) => u.id == user.id);
      if (idx != -1) _memUsers[idx] = user;
      return;
    }
    await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteUser(String userId) async {
    final db = await _safeDb;
    if (db == null) {
      _memUsers.removeWhere((u) => u.id == userId);
      return;
    }
    await db.delete('users', where: 'id = ?', whereArgs: [userId]);
  }

  // === TRANSACTIONS ===
  Future<List<TransactionModel>> getTransactions() async {
    final db = await _safeDb;
    if (db == null) {
      final sorted = List<TransactionModel>.from(_memTransactions)
        ..sort((a, b) => b.date.compareTo(a.date));
      return sorted;
    }
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map(TransactionModel.fromMap).toList();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final db = await _safeDb;
    if (db == null) {
      _memTransactions.insert(0, transaction);
      return;
    }
    await db.insert('transactions', transaction.toMap());
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    final db = await _safeDb;
    if (db == null) {
      final idx = _memTransactions.indexWhere((t) => t.id == transaction.id);
      if (idx != -1) _memTransactions[idx] = transaction;
      return;
    }
    await db.update(
      'transactions',
      transaction.toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  // === RÉSEAUX (ORANGE, MOOV, TELECEL) ===
  Future<List<NetworkModel>> getNetworks() async {
    final db = await _safeDb;
    if (db == null) return List<NetworkModel>.from(_memNetworks);
    final result = await db.query('networks');
    return result.map(NetworkModel.fromMap).toList();
  }

  Future<void> updateNetwork(NetworkModel network) async {
    final db = await _safeDb;
    if (db == null) {
      final idx = _memNetworks.indexWhere((n) => n.id == network.id);
      if (idx != -1) _memNetworks[idx] = network;
      return;
    }
    await db.update(
      'networks',
      network.toMap(),
      where: 'id = ?',
      whereArgs: [network.id],
    );
  }

  Future<void> updateNetworkBalance(String id, double newBalance) async {
    final db = await _safeDb;
    if (db == null) {
      final idx = _memNetworks.indexWhere((n) => n.id == id);
      if (idx != -1) {
        _memNetworks[idx] = _memNetworks[idx].copyWith(currentBalance: newBalance);
      }
      return;
    }
    await db.update(
      'networks',
      {'currentBalance': newBalance},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // === TRÉSORERIE & POINTAGES DE CAISSE ===
  Future<List<TreasuryMovementModel>> getTreasuryMovements() async {
    final db = await _safeDb;
    if (db == null) {
      final sorted = List<TreasuryMovementModel>.from(_memMovements)
        ..sort((a, b) => b.date.compareTo(a.date));
      return sorted;
    }
    final rows = await db.query('treasury_movements', orderBy: 'date DESC');
    return rows.map(TreasuryMovementModel.fromMap).toList();
  }

  Future<void> addTreasuryMovement(TreasuryMovementModel movement) async {
    final db = await _safeDb;
    if (db == null) {
      _memMovements.insert(0, movement);
      return;
    }
    await db.insert('treasury_movements', movement.toMap());
  }

  Future<List<CashClosureModel>> getCashClosures() async {
    final db = await _safeDb;
    if (db == null) {
      final sorted = List<CashClosureModel>.from(_memClosures)
        ..sort((a, b) => b.date.compareTo(a.date));
      return sorted;
    }
    final rows = await db.query('cash_closures', orderBy: 'date DESC');
    return rows.map(CashClosureModel.fromMap).toList();
  }

  Future<void> addCashClosure(CashClosureModel closure) async {
    final db = await _safeDb;
    if (db == null) {
      _memClosures.insert(0, closure);
      return;
    }
    await db.insert('cash_closures', closure.toMap());
  }

  /// Réinitialise les transactions et soldes à zéro pour démarrer une comptabilité vierge
  Future<void> resetOperationsForProduction({
    required double initialCash,
    required Map<String, double> initialUvByNetwork,
  }) async {
    final db = await _safeDb;
    if (db == null) {
      _memTransactions.clear();
      _memMovements.clear();
      _memClosures.clear();
      _memSettings['cashBalance'] = initialCash.toString();
      for (int i = 0; i < _memNetworks.length; i++) {
        final net = _memNetworks[i];
        _memNetworks[i] = net.copyWith(
          currentBalance: initialUvByNetwork[net.id] ?? 0.0,
        );
      }
      return;
    }

    await db.delete('transactions');
    await db.delete('treasury_movements');
    await db.delete('cash_closures');
    await setSetting('cashBalance', initialCash.toString());
    for (final entry in initialUvByNetwork.entries) {
      await updateNetworkBalance(entry.key, entry.value);
    }
  }
}
