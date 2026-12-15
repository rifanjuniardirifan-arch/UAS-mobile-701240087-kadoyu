import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/order.dart';

/// Penyimpanan riwayat transaksi permanen dengan SQLite (sqflite).
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'kadoyu.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) => db.execute('''
        CREATE TABLE orders(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          code TEXT NOT NULL,
          user_id TEXT NOT NULL,
          created_at TEXT NOT NULL,
          customer_name TEXT NOT NULL,
          phone TEXT NOT NULL,
          address TEXT NOT NULL,
          note TEXT NOT NULL,
          delivery TEXT NOT NULL,
          payment TEXT NOT NULL,
          subtotal INTEGER NOT NULL,
          shipping_fee INTEGER NOT NULL,
          status TEXT NOT NULL,
          items TEXT NOT NULL
        )
      '''),
    );
  }

  /// Create
  Future<KadoyuOrder> insertOrder(KadoyuOrder order) async {
    final db = await _database;
    final id = await db.insert('orders', order.toMap());
    final code = KadoyuOrder.makeCode(order.createdAt, id);
    await db.update('orders', {'code': code}, where: 'id = ?', whereArgs: [id]);
    return order.copyWith(id: id, code: code);
  }

  /// Read
  Future<List<KadoyuOrder>> getOrders(String userId) async {
    final db = await _database;
    final rows = await db.query('orders', where: 'user_id = ?', whereArgs: [userId], orderBy: 'id DESC');
    return rows.map(KadoyuOrder.fromMap).toList();
  }

  /// Update
  Future<void> updateStatus(int id, String status) async {
    final db = await _database;
    await db.update('orders', {'status': status}, where: 'id = ?', whereArgs: [id]);
  }

  /// Delete
  Future<void> deleteOrder(int id) async {
    final db = await _database;
    await db.delete('orders', where: 'id = ?', whereArgs: [id]);
  }
}
