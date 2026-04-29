import '../database_helper.dart';
import '../models/models.dart';

class SpkRepository {
  final DatabaseHelper _db = DatabaseHelper.instance;

  // ======== KRITERIA ========
  Future<List<Kriteria>> getKriteria() => _db.getAllKriteria();
  Future<int> tambahKriteria(Kriteria k) => _db.insertKriteria(k);
  Future<void> editKriteria(Kriteria k) => _db.updateKriteria(k);
  Future<void> hapusKriteria(int id) => _db.deleteKriteria(id);

  // ======== KARYAWAN ========
  Future<List<Karyawan>> getKaryawan() => _db.getAllKaryawan();
  Future<int> tambahKaryawan(Karyawan k) => _db.insertKaryawan(k);
  Future<void> editKaryawan(Karyawan k) => _db.updateKaryawan(k);
  Future<void> hapusKaryawan(int id) => _db.deleteKaryawan(id);

  // ======== PENILAIAN ========
  Future<List<Penilaian>> getPenilaianKaryawan(int id) =>
      _db.getPenilaianByKaryawan(id);
  Future<List<Penilaian>> getAllPenilaian() => _db.getAllPenilaian();
  Future<void> simpanPenilaian(Penilaian p) => _db.upsertPenilaian(p);

  // ======== AHP ========
  Future<List<AhpComparison>> getComparisons() => _db.getAllComparisons();
  Future<void> simpanComparison(AhpComparison c) => _db.upsertComparison(c);
  Future<void> resetComparisons() => _db.clearComparisons();
  Future<void> updateBobot(int id, double bobot) =>
      _db.updateKriteriaBobot(id, bobot);

  // ======== RESET ========
  Future<void> resetAll() => _db.resetAllData();
}
