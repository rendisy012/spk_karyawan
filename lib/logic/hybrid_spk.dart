import '../data/models/models.dart';
import '../data/repositories/spk_repository.dart';
import 'ahp_engine.dart';
import 'kmkk_processor.dart';

/// SPK Hibrid: Bobot AHP × Nilai SAW × Indeks KMKK
/// Formula: Skor = Σ(bobot_AHP_i × nilai_SAW_normalisasi_i) × faktor_KMKK
class HybridSpk {
  final SpkRepository _repo;
  final AhpEngine _ahp;
  final KmkkProcessor _kmkk;

  HybridSpk(this._repo)
      : _ahp = AhpEngine(_repo),
        _kmkk = KmkkProcessor();

  Future<HybridResult> hitung() async {
    final kriteriaList = await _repo.getKriteria();
    final karyawanList = await _repo.getKaryawan();
    final semuaPenilaian = await _repo.getAllPenilaian();

    if (kriteriaList.length < 2) {
      return const HybridResult(
        hasilRanking: [],
        ahpResult: null,
        pesan: 'Minimal 2 kriteria diperlukan untuk AHP',
        isSuccess: false,
      );
    }

    if (karyawanList.isEmpty) {
      return const HybridResult(
        hasilRanking: [],
        ahpResult: null,
        pesan: 'Tidak ada data karyawan',
        isSuccess: false,
      );
    }

    // 1. Hitung AHP → bobot kriteria
    final ahpResult = await _ahp.calculate(kriteriaList);
    if (ahpResult == null) {
      return const HybridResult(
        hasilRanking: [],
        ahpResult: null,
        pesan: 'Gagal menghitung AHP',
        isSuccess: false,
      );
    }

    // Refresh bobot dari DB setelah AHP update
    final updatedKriteria = await _repo.getKriteria();

    // 2. Normalisasi SAW
    final sawNormalized = _kmkk.normalisasiSAW(
      karyawanList: karyawanList,
      semuaPenilaian: semuaPenilaian,
      kriteria: updatedKriteria,
    );

    // 3. Hitung skor per karyawan
    final List<HasilSPK> hasilList = [];

    for (final kar in karyawanList) {
      final penilaianKar =
          semuaPenilaian.where((p) => p.karyawanId == kar.id).toList();

      // SAW score: Σ(bobot × nilai_normalisasi)
      double skorSaw = 0;
      final nilaiNorm = sawNormalized[kar.id] ?? {};
      for (final k in updatedKriteria) {
        skorSaw += k.bobot * (nilaiNorm[k.id!] ?? 0.0);
      }

      // KMKK score
      final kmkkResult = _kmkk.hitungKmkk(
        karyawan: kar,
        penilaian: penilaianKar,
        kriteria: updatedKriteria,
      );

      // Skor AHP: bobot × nilai KMKK kualitatif per kriteria
      double skorAhp = 0;
      for (final k in updatedKriteria) {
        final p = penilaianKar.where((x) => x.kriteriaId == k.id).firstOrNull;
        if (p != null) {
          skorAhp += k.bobot * (p.nilaiKmkk / 5.0);
        }
      }

      // Skor Akhir Hibrid = 50% SAW + 30% AHP + 20% KMKK
      final skorAkhir =
          0.50 * skorSaw + 0.30 * skorAhp + 0.20 * kmkkResult.indeksKmkk;

      hasilList.add(
        HasilSPK(
          karyawan: kar,
          skorAkhir: skorAkhir,
          skorAhp: skorAhp,
          skorKmkk: kmkkResult.indeksKmkk,
          skorSaw: skorSaw,
          ranking: 0, // diisi setelah sort
          nilaiPerKriteria: nilaiNorm,
        ),
      );
    }

    // Sort by skor akhir descending
    hasilList.sort((a, b) => b.skorAkhir.compareTo(a.skorAkhir));

    // Assign ranking
    final ranked = hasilList
        .asMap()
        .entries
        .map(
          (e) => HasilSPK(
            karyawan: e.value.karyawan,
            skorAkhir: e.value.skorAkhir,
            skorAhp: e.value.skorAhp,
            skorKmkk: e.value.skorKmkk,
            skorSaw: e.value.skorSaw,
            ranking: e.key + 1,
            nilaiPerKriteria: e.value.nilaiPerKriteria,
          ),
        )
        .toList();

    return HybridResult(
      hasilRanking: ranked,
      ahpResult: ahpResult,
      pesan: ahpResult.isConsistent
          ? 'Perhitungan berhasil. CR = ${(ahpResult.cr * 100).toStringAsFixed(2)}% (Konsisten ✓)'
          : 'Peringatan: Matriks AHP tidak konsisten (CR = ${(ahpResult.cr * 100).toStringAsFixed(2)}%). Silakan periksa perbandingan kriteria.',
      isSuccess: true,
    );
  }
}

class HybridResult {
  final List<HasilSPK> hasilRanking;
  final AhpResult? ahpResult;
  final String pesan;
  final bool isSuccess;

  const HybridResult({
    required this.hasilRanking,
    required this.ahpResult,
    required this.pesan,
    required this.isSuccess,
  });
}
