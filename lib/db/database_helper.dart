import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path/path.dart';
import '../models/product.dart';

class DatabaseHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;

    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;

    _db = await openDatabase(
      join(await getDatabasesPath(), 'pos.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE products(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          barcode TEXT,
          price REAL,
          category TEXT
        )
        ''');

        await db.execute('''
        CREATE TABLE sales(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT,
          total REAL,
          cash REAL,
          balance REAL
          
        )
        ''');

        await db.execute('''
        CREATE TABLE sale_items(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          sale_id INTEGER,
          name TEXT,
          price REAL,
          quantity INTEGER
        )
        ''');
      },
    );

    return _db!;
  }

  Future<void> insertProduct(Product p) async {
    final db = await database;
    await db.insert('products', p.toMap());
  }

  Future<Product?> getProduct(String code) async {
    final db = await database;
    final res = await db.query('products',
        where: 'barcode=?', whereArgs: [code]);

    if (res.isNotEmpty) return Product.fromMap(res.first);
    return null;
  }

  Future<List<Product>> getAllProducts() async {
    final db = await database;
    final res = await db.query('products');
    return res.map((e) => Product.fromMap(e)).toList();
  }

  Future<List<Product>> searchProducts(String text) async {
    final db = await database;
    final res = await db.query('products',
        where: 'name LIKE ?', whereArgs: ['%$text%']);
    return res.map((e) => Product.fromMap(e)).toList();
  }

  Future<List<Product>> getByCategory(String cat) async {
    final db = await database;
    final res = await db.query('products',
        where: 'category=?', whereArgs: [cat]);
    return res.map((e) => Product.fromMap(e)).toList();
  }
}