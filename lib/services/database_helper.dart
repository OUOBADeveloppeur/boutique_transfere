import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/network.dart';
import '../models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('transfer_pro.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3, // Mise à jour de la version
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE transactions ADD COLUMN cnibImagePath TEXT');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE users (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          email TEXT NOT NULL UNIQUE,
          password TEXT NOT NULL
        )
      ''');
    }
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        networkId TEXT NOT NULL,
        customerPhone TEXT NOT NULL,
        cnibImagePath TEXT,
        reference TEXT
      )
    ''');
    
    await db.execute('''
      CREATE TABLE networks (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        initial TEXT NOT NULL,
        currentBalance REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL
      )
    ''');

    // Mettre des soldes (monnaie digitale) par défaut
    await db.insert('networks', {
      'id': 'orange',
      'name': 'Orange Money',
      'initial': 'O',
      'currentBalance': 00000.0,
    });
    await db.insert('networks', {
      'id': 'moov',
      'name': 'Moov Africa',
      'initial': 'M',
      'currentBalance': 00000.0,
    });
    await db.insert('networks', {
      'id': 'telecel',
      'name': 'Telecel',
      'initial': 'T',
      'currentBalance': 00000.0,
    });
  }

  // === USERS ===
  Future<UserModel?> loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    if (result.isNotEmpty) {
      return UserModel.fromMap(result.first);
    }
    return null;
  }

  Future<void> createUser(UserModel user) async {
    final db = await instance.database;
    await db.insert('users', user.toMap());
  }

  // === TRANSACTIONS ===
  Future<List<TransactionModel>> getTransactions() async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'date DESC');
    return result.map((json) => TransactionModel.fromMap(json)).toList();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    await db.insert('transactions', transaction.toMap());
  }

  // === NETWORKS ===
  Future<List<NetworkModel>> getNetworks() async {
    final db = await instance.database;
    final result = await db.query('networks');
    return result.map((json) => NetworkModel.fromMap(json)).toList();
  }

  Future<void> updateNetworkBalance(String id, double newBalance) async {
    final db = await instance.database;
    await db.update(
      'networks',
      {'currentBalance': newBalance},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
