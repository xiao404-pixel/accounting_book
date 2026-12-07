import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/transaction_record.dart';

/// Stores records in a local SQLite file. There is one shared database per app.
class DatabaseService {
  DatabaseService._();

  static final instance = DatabaseService._();
  static const _databaseName = 'student_expense_tracker.db';
  static const _tableName = 'transactions';

  Database? _database;

  Future<Database> get _db async => _database ??= await _openDatabase();

  Future<Database> _openDatabase() async {
    return openDatabase(
      await _databasePath(),
      version: 1,
      onCreate: (database, version) async {
        await database.execute('''
          CREATE TABLE $_tableName (
            id TEXT PRIMARY KEY,
            type TEXT NOT NULL,
            amount INTEGER NOT NULL,
            date INTEGER NOT NULL,
            category TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT ''
          )
        ''');
      },
    );
  }

  Future<String> _databasePath() async {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
      final baseDirectory =
          Platform.environment['LOCALAPPDATA'] ??
          Platform.environment['HOME'] ??
          Directory.current.path;
      final directory = Directory(
        path.join(baseDirectory, 'StudentExpenseTracker'),
      );
      await directory.create(recursive: true);
      return path.join(directory.path, _databaseName);
    }
    return path.join(await getDatabasesPath(), _databaseName);
  }

  Future<List<TransactionRecord>> getTransactions() async {
    final rows = await (await _db).query(_tableName, orderBy: 'date DESC');
    return rows
        .map((row) => TransactionRecord.fromMap(Map<String, Object?>.from(row)))
        .toList();
  }

  Future<void> insertTransaction(TransactionRecord record) async {
    await (await _db).insert(_tableName, record.toMap());
  }

  Future<void> updateTransaction(TransactionRecord record) async {
    await (await _db).update(
      _tableName,
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  Future<void> deleteTransaction(String id) async {
    await (await _db).delete(_tableName, where: 'id = ?', whereArgs: [id]);
  }
}
