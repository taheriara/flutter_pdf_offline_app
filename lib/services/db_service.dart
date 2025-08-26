import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/pdf_model.dart';

class DBService {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    return openDatabase(
      join(dbPath, 'pdfs.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE pdfs(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT, url TEXT, localPath TEXT, lastPage INTEGER)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) {
        if (oldVersion < 2) {
          db.execute('ALTER TABLE pdfs ADD COLUMN lastPage INTEGER');
        }
      },
      version: 2,
    );
  }

  static Future<void> insertPdf(PdfModel pdf) async {
    final db = await database;
    await db.insert(
      'pdfs',
      pdf.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<void> updatePdf(PdfModel pdf) async {
    final db = await database;
    await db.update('pdfs', pdf.toMap(), where: 'id = ?', whereArgs: [pdf.id]);
  }

  static Future<List<PdfModel>> getAllPdfs() async {
    final db = await database;
    final maps = await db.query('pdfs');
    return List.generate(maps.length, (i) => PdfModel.fromMap(maps[i]));
  }
}
