import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

/// Ouvre la base SQLite de l'application, une seule fois.
/// Tous les stockages (likes, consommation) passent par [AppDatabase.instance].
class AppDatabase {
  AppDatabase._();

  static final instance = AppDatabase._();

  static const _fileName = 'food_app.db';

  /// Version 2 : ajout des macros (protéines, glucides, lipides).
  static const _version = 2;

  Future<Database>? _database;

  /// La première demande ouvre la base ; les suivantes réutilisent la même.
  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    // Sur le web, sqflite n'existe pas : on passe par la version WebAssembly.
    if (kIsWeb) {
      databaseFactory = databaseFactoryFfiWeb;
    }

    final path = kIsWeb ? _fileName : join(await getDatabasesPath(), _fileName);

    return openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE liked_products (
        code          TEXT PRIMARY KEY,
        name          TEXT,
        brands        TEXT,
        image_url     TEXT,
        nutriscore    TEXT,
        kcal_100g     REAL,
        proteins_100g REAL,
        carbs_100g    REAL,
        fat_100g      REAL,
        ingredients   TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE consumption_entries (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        code     TEXT NOT NULL,
        name     TEXT,
        grams    REAL NOT NULL,
        calories REAL NOT NULL,
        proteins REAL NOT NULL DEFAULT 0,
        carbs    REAL NOT NULL DEFAULT 0,
        fat      REAL NOT NULL DEFAULT 0,
        date     TEXT NOT NULL
      )
    ''');
  }

  /// Met à jour une base créée par une version précédente de l'app,
  /// sans perdre les likes ni l'historique.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      for (final column in ['proteins_100g', 'carbs_100g', 'fat_100g']) {
        await db.execute('ALTER TABLE liked_products ADD COLUMN $column REAL');
      }
      for (final column in ['proteins', 'carbs', 'fat']) {
        await db.execute(
          'ALTER TABLE consumption_entries '
          'ADD COLUMN $column REAL NOT NULL DEFAULT 0',
        );
      }
    }
  }
}
