import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DB {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'my_cart.db');

    _db = await openDatabase(
      path,
      version: 15, // ✅ nouvelle version avec système de reviews
      onCreate: (db, v) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL,
            profileImage TEXT,
            points INTEGER DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE cart(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT,
            image TEXT,
            description TEXT,
            price REAL,
            quantity INTEGER,
            extra TEXT,
            userEmail TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE foods(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            price REAL NOT NULL,
            image TEXT,
            description TEXT,
            tags TEXT,
            options TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE orders(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            customer TEXT NOT NULL,
            dish TEXT NOT NULL,
            quantity INTEGER DEFAULT 1,
            price REAL,
            paymentMethod TEXT,
            status TEXT DEFAULT 'En préparation',
            extra TEXT,
            createdAt TEXT DEFAULT CURRENT_TIMESTAMP
          )
        ''');

        await db.execute('''
          CREATE TABLE favorites(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userEmail TEXT NOT NULL,
            foodId INTEGER NOT NULL,
            name TEXT,
            price REAL,
            image TEXT,
            description TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE reviews(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            foodId INTEGER NOT NULL,
            userEmail TEXT NOT NULL,
            rating INTEGER NOT NULL,
            comment TEXT,
            createdAt TEXT DEFAULT CURRENT_TIMESTAMP
          )
        ''');

        await db.execute(
          'CREATE INDEX IF NOT EXISTS idx_cart_user ON cart(userEmail)',
        );
      },
      onUpgrade: (db, oldV, newV) async {
        if (oldV < 13) {
          try {
            await db.execute("ALTER TABLE users ADD COLUMN profileImage TEXT");
          } catch (_) {}
        }
        if (oldV < 14) {
          try {
            await db.execute("ALTER TABLE users ADD COLUMN points INTEGER DEFAULT 0");
          } catch (_) {}
        }
        if (oldV < 15) {
          try {
            await db.execute('''
              CREATE TABLE reviews(
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                foodId INTEGER NOT NULL,
                userEmail TEXT NOT NULL,
                rating INTEGER NOT NULL,
                comment TEXT,
                createdAt TEXT DEFAULT CURRENT_TIMESTAMP
              )
            ''');
          } catch (_) {}
        }
        if (oldV < 9) {
          await db.execute('ALTER TABLE orders ADD COLUMN invoicePath TEXT');
        }
      },
    );

    return _db!;
  }
}