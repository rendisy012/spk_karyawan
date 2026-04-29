import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _db;

  DatabaseHelper._internal();

  Future<Database> get database async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'spk_karyawan.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE kriteria (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        tipe TEXT NOT NULL DEFAULT 'benefit',
        bobot REAL NOT NULL DEFAULT 0.0
      )
    ''');

    await db.execute('''
      CREATE TABLE karyawan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        divisi TEXT NOT NULL,
        jabatan TEXT NOT NULL,
        foto TEXT NOT NULL DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE penilaian (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        karyawan_id INTEGER NOT NULL,
        kriteria_id INTEGER NOT NULL,
        nilai_kuantitatif REAL NOT NULL DEFAULT 0,
        nilai_kmkk REAL NOT NULL DEFAULT 3,
        FOREIGN KEY (karyawan_id) REFERENCES karyawan(id) ON DELETE CASCADE,
        FOREIGN KEY (kriteria_id) REFERENCES kriteria(id) ON DELETE CASCADE,
        UNIQUE(karyawan_id, kriteria_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE ahp_comparison (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kriteria_i_id INTEGER NOT NULL,
        kriteria_j_id INTEGER NOT NULL,
        nilai REAL NOT NULL DEFAULT 1.0,
        UNIQUE(kriteria_i_id, kriteria_j_id)
      )
    ''');

    // Seed default kriteria
    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    final defaultKriteria = [
      {'nama': 'Produktivitas Kerja', 'tipe': 'benefit', 'bobot': 0.0},
      {'nama': 'Kehadiran (%)', 'tipe': 'benefit', 'bobot': 0.0},
      {'nama': 'Kualitas Output', 'tipe': 'benefit', 'bobot': 0.0},
      {'nama': 'Kerja Tim', 'tipe': 'benefit', 'bobot': 0.0},
      {'nama': 'Inisiatif', 'tipe': 'benefit', 'bobot': 0.0},
    ];
    for (final k in defaultKriteria) {
      await db.insert('kriteria', k);
    }

    // Seed default karyawan
    final defaultKaryawan = [
      {
        'nama': 'Andi Pratama',
        'divisi': 'Teknologi',
        'jabatan': 'Developer',
        'foto': ''
      },
      {
        'nama': 'Budi Santoso',
        'divisi': 'Marketing',
        'jabatan': 'Analyst',
        'foto': ''
      },
      {
        'nama': 'Citra Dewi',
        'divisi': 'HRD',
        'jabatan': 'Coordinator',
        'foto': ''
      },
      {
        'nama': 'Dian Rahayu',
        'divisi': 'Teknologi',
        'jabatan': 'QA Engineer',
        'foto': ''
      },
      {
        'nama': 'Eko Susanto',
        'divisi': 'Keuangan',
        'jabatan': 'Accountant',
        'foto': ''
      },
    ];
    for (final k in defaultKaryawan) {
      await db.insert('karyawan', k);
    }
  }

  // ===================== KRITERIA =====================
  Future<List<Kriteria>> getAllKriteria() async {
    final db = await database;
    final maps = await db.query('kriteria');
    return maps.map(Kriteria.fromMap).toList();
  }

  Future<int> insertKriteria(Kriteria k) async {
    final db = await database;
    return db.insert('kriteria', k.toMap());
  }

  Future<void> updateKriteria(Kriteria k) async {
    final db = await database;
    await db.update('kriteria', k.toMap(), where: 'id = ?', whereArgs: [k.id]);
  }

  Future<void> deleteKriteria(int id) async {
    final db = await database;
    await db.delete('kriteria', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> updateKriteriaBobot(int id, double bobot) async {
    final db = await database;
    await db.update('kriteria', {'bobot': bobot},
        where: 'id = ?', whereArgs: [id]);
  }

  // ===================== KARYAWAN =====================
  Future<List<Karyawan>> getAllKaryawan() async {
    final db = await database;
    final maps = await db.query('karyawan');
    return maps.map(Karyawan.fromMap).toList();
  }

  Future<int> insertKaryawan(Karyawan k) async {
    final db = await database;
    return db.insert('karyawan', k.toMap());
  }

  Future<void> updateKaryawan(Karyawan k) async {
    final db = await database;
    await db.update('karyawan', k.toMap(), where: 'id = ?', whereArgs: [k.id]);
  }

  Future<void> deleteKaryawan(int id) async {
    final db = await database;
    await db.delete('karyawan', where: 'id = ?', whereArgs: [id]);
  }

  // ===================== PENILAIAN =====================
  Future<List<Penilaian>> getPenilaianByKaryawan(int karyawanId) async {
    final db = await database;
    final maps = await db.query(
      'penilaian',
      where: 'karyawan_id = ?',
      whereArgs: [karyawanId],
    );
    return maps.map(Penilaian.fromMap).toList();
  }

  Future<List<Penilaian>> getAllPenilaian() async {
    final db = await database;
    final maps = await db.query('penilaian');
    return maps.map(Penilaian.fromMap).toList();
  }

  Future<void> upsertPenilaian(Penilaian p) async {
    final db = await database;
    await db.insert(
      'penilaian',
      p.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ===================== AHP COMPARISON =====================
  Future<List<AhpComparison>> getAllComparisons() async {
    final db = await database;
    final maps = await db.query('ahp_comparison');
    return maps.map(AhpComparison.fromMap).toList();
  }

  Future<void> upsertComparison(AhpComparison c) async {
    final db = await database;
    await db.insert(
      'ahp_comparison',
      c.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> clearComparisons() async {
    final db = await database;
    await db.delete('ahp_comparison');
  }

  // ===================== RESET =====================
  Future<void> resetAllData() async {
    final db = await database;
    await db.delete('penilaian');
    await db.delete('ahp_comparison');
    await db.delete('karyawan');
    await db.delete('kriteria');
    await _seedData(db);
  }
}
