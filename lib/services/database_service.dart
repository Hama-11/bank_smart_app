import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/account.dart';
import '../models/card_model.dart';
import '../models/transaction.dart';

class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  Database? _database;

  Future<void> init() async {
    await database;
  }

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }
    _database = await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'bank_app.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE accounts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        iban TEXT NOT NULL UNIQUE,
        balance REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        description TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE cards(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        number TEXT NOT NULL,
        is_active INTEGER NOT NULL
      )
    ''');

    await _seed(db);
  }

  Future<void> _seed(Database db) async {
    final accounts = [
      const Account(name: 'hama', iban: 't50', balance: 2500.0),
      const Account(name: 'edem', iban: 'tn10', balance: 4100.0),
      const Account(name: 'Compte épargne', iban: 'TN39000000', balance: 5000.0),
    ];

    for (final account in accounts) {
      await db.insert('accounts', account.toMap(includeId: false));
    }

    final transactions = [
      TransactionModel(
        description: 'Paiement restaurant',
        amount: -45.0,
        date: DateTime.now().subtract(const Duration(days: 1)),
      ),
      TransactionModel(
        description: 'Salaire',
        amount: 1200.0,
        date: DateTime.now().subtract(const Duration(days: 3)),
      ),
      TransactionModel(
        description: 'Courses',
        amount: -80.0,
        date: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ];

    for (final transaction in transactions) {
      await db.insert('transactions', transaction.toMap(includeId: false));
    }

    final cards = [
      const Bankcard(number: '1234 5678 9876 5432', isActive: true),
      const Bankcard(number: '9999 8888 7777 6666', isActive: false),
    ];

    for (final card in cards) {
      await db.insert('cards', card.toMap(includeId: false));
    }
  }

  Future<List<Account>> fetchAccounts() async {
    final db = await database;
    final rows = await db.query('accounts', orderBy: 'name COLLATE NOCASE');
    return rows.map(Account.fromMap).toList();
  }

  Future<Account?> getAccountByCredentials(String name, String iban) async {
    final db = await database;
    final rows = await db.query(
      'accounts',
      where: 'LOWER(name) = ? AND iban = ?',
      whereArgs: [name.toLowerCase(), iban],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Account.fromMap(rows.first);
  }

  Future<Account?> getAccountById(int id) async {
    final db = await database;
    final rows = await db.query(
      'accounts',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Account.fromMap(rows.first);
  }

  Future<Account?> getAccountByIban(String iban) async {
    final db = await database;
    final rows = await db.query(
      'accounts',
      where: 'iban = ?',
      whereArgs: [iban],
      limit: 1,
    );
    if (rows.isEmpty) {
      return null;
    }
    return Account.fromMap(rows.first);
  }

  Future<bool> ibanExists(String iban) async {
    final db = await database;
    final rows = await db.query(
      'accounts',
      where: 'iban = ?',
      whereArgs: [iban],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<Account> insertAccount(Account account) async {
    final db = await database;
    final id = await db.insert('accounts', account.toMap(includeId: false));
    return account.copyWith(id: id);
  }

  Future<void> updateAccount(Account account) async {
    final db = await database;
    await db.update(
      'accounts',
      account.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  Future<List<TransactionModel>> fetchTransactions({int limit = 50}) async {
    final db = await database;
    final rows = await db.query(
      'transactions',
      orderBy: 'date DESC',
      limit: limit,
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<TransactionModel> insertTransaction(TransactionModel transaction) async {
    final db = await database;
    final id = await db.insert('transactions', transaction.toMap(includeId: false));
    return transaction.copyWith(id: id);
  }

  Future<List<Bankcard>> fetchCards() async {
    final db = await database;
    final rows = await db.query('cards');
    return rows.map(Bankcard.fromMap).toList();
  }

  Future<void> updateCard(Bankcard card) async {
    final db = await database;
    await db.update(
      'cards',
      card.toMap(includeId: false),
      where: 'id = ?',
      whereArgs: [card.id],
    );
  }

  Future<Account> transferFunds({
    required int fromAccountId,
    required String destinationIban,
    required double amount,
  }) async {
    if (amount <= 0) {
      throw const TransferException('invalid_amount', 'Le montant doit être supérieur à zéro.');
    }

    final db = await database;

    return await db.transaction<Account>((txn) async {
      final fromRows = await txn.query(
        'accounts',
        where: 'id = ?',
        whereArgs: [fromAccountId],
        limit: 1,
      );
      if (fromRows.isEmpty) {
        throw const TransferException('source_not_found', 'Compte source introuvable.');
      }
      final fromAccount = Account.fromMap(fromRows.first);

      final toRows = await txn.query(
        'accounts',
        where: 'iban = ?',
        whereArgs: [destinationIban],
        limit: 1,
      );
      if (toRows.isEmpty) {
        throw const TransferException('destination_not_found', "IBAN destinataire introuvable.");
      }
      final destinationAccount = Account.fromMap(toRows.first);

      if (destinationAccount.id == fromAccount.id) {
        throw const TransferException('same_account', 'Impossible de transférer vers le même compte.');
      }
      if (fromAccount.balance < amount) {
        throw const TransferException('insufficient_funds', 'Solde insuffisant.');
      }

      final updatedSource = fromAccount.copyWith(balance: fromAccount.balance - amount);
      final updatedDestination = destinationAccount.copyWith(balance: destinationAccount.balance + amount);

      await txn.update(
        'accounts',
        updatedSource.toMap(includeId: false),
        where: 'id = ?',
        whereArgs: [updatedSource.id],
      );
      await txn.update(
        'accounts',
        updatedDestination.toMap(includeId: false),
        where: 'id = ?',
        whereArgs: [updatedDestination.id],
      );

      await txn.insert(
        'transactions',
        TransactionModel(
          description: 'Virement vers ${destinationAccount.iban}',
          amount: -amount,
          date: DateTime.now(),
        ).toMap(includeId: false),
      );
      await txn.insert(
        'transactions',
        TransactionModel(
          description: 'Virement reçu de ${fromAccount.name}',
          amount: amount,
          date: DateTime.now(),
        ).toMap(includeId: false),
      );

      return updatedSource;
    });
  }
}

class TransferException implements Exception {
  final String code;
  final String message;

  const TransferException(this.code, this.message);

  @override
  String toString() => 'TransferException($code, $message)';
}

