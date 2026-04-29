import '../data/models/models.dart';

/// KMKK = Kriteria Majemuk Kinerja Karyawan
/// Mengintegrasikan indeks kinerja kuantitatif dan kualitatif
class KmkkProcessor {
  /// Hitung Indeks Kinerja KMKK untuk satu karyawan
  /// Menggunakan kombinasi weighted average nilai kuantitatif (SAW) + kualitatif (KMKK score)
  KmkkResult hitungKmkk({
    required Karyawan karyawan,
    required List<Penilaian> penilaian,
    required List<Kriteria> kriteria,
  }) {
    if (penilaian.isEmpty || kriteria.isEmpty) {
      return KmkkResult(
        karyawan: karyawan,
        indeksKuantitatif: 0,
        indeksKualitatif: 0,
        indeksKmkk: 0,
        detailKriteria: {},
      );
    }

    final Map<int, Kriteria> kriteriaMap = {for (var k in kriteria) k.id!: k};

    double sumKuantitatif = 0;
    double sumKualitatif = 0;
    double totalBobot = 0;
    Map<int, Map<String, double>> detail = {};

    for (final p in penilaian) {
      final k = kriteriaMap[p.kriteriaId];
      if (k == null) continue;

      // Indeks kuantitatif = nilai aktual * bobot AHP
      final kontribKuantitatif = p.nilaiKuantitatif * k.bobot;

      // Indeks kualitatif = nilai KMKK (1-5) * bobot AHP
      final kontribKualitatif = p.nilaiKmkk * k.bobot;

      sumKuantitatif += kontribKuantitatif;
      sumKualitatif += kontribKualitatif;
      totalBobot += k.bobot;

      detail[p.kriteriaId] = {
        'nilaiKuantitatif': p.nilaiKuantitatif,
        'nilaiKmkk': p.nilaiKmkk,
        'bobot': k.bobot,
        'kontribKuantitatif': kontribKuantitatif,
        'kontribKualitatif': kontribKualitatif,
      };
    }

    // Normalisasi
    final indeksKuantitatif = totalBobot > 0
        ? sumKuantitatif / totalBobot
        : 0.0;
    final indeksKualitatif = totalBobot > 0
        ? sumKualitatif / (totalBobot * 5)
        : 0.0;

    // Indeks KMKK hibrid: 60% kuantitatif + 40% kualitatif (normalisasi 0-1)
    // Kuantitatif perlu normalisasi ke 0-1 terlebih dahulu berdasarkan max value
    final indeksKmkk = 0.6 * indeksKuantitatif + 0.4 * indeksKualitatif;

    return KmkkResult(
      karyawan: karyawan,
      indeksKuantitatif: indeksKuantitatif,
      indeksKualitatif: indeksKualitatif,
      indeksKmkk: indeksKmkk,
      detailKriteria: detail,
    );
  }

  /// Normalisasi SAW (Simple Additive Weighting)
  /// benefit: xij / max(xij), cost: min(xij) / xij
  Map<int, Map<int, double>> normalisasiSAW({
    required List<Karyawan> karyawanList,
    required List<Penilaian> semuaPenilaian,
    required List<Kriteria> kriteria,
  }) {
    // Kelompokkan penilaian: karyawanId -> kriteriaId -> nilai
    final Map<int, Map<int, double>> nilaiMatrix = {};
    for (final p in semuaPenilaian) {
      nilaiMatrix.putIfAbsent(p.karyawanId, () => {})[p.kriteriaId] =
          p.nilaiKuantitatif;
    }

    // Hitung max & min per kriteria
    final Map<int, double> maxVal = {};
    final Map<int, double> minVal = {};
    for (final k in kriteria) {
      final vals = karyawanList
          .map((kar) => nilaiMatrix[kar.id]?[k.id!] ?? 0.0)
          .toList();
      maxVal[k.id!] = vals.reduce((a, b) => a > b ? a : b);
      minVal[k.id!] = vals.reduce((a, b) => a < b ? a : b);
    }

    // Normalisasi
    final Map<int, Map<int, double>> normalized = {};
    for (final kar in karyawanList) {
      normalized[kar.id!] = {};
      for (final k in kriteria) {
        final val = nilaiMatrix[kar.id]?[k.id!] ?? 0.0;
        if (k.tipe == 'benefit') {
          final max = maxVal[k.id!] ?? 1.0;
          normalized[kar.id!]![k.id!] = max == 0 ? 0 : val / max;
        } else {
          // cost
          final min = minVal[k.id!] ?? 1.0;
          normalized[kar.id!]![k.id!] = val == 0 ? 0 : min / val;
        }
      }
    }
    return normalized;
  }
}

class KmkkResult {
  final Karyawan karyawan;
  final double indeksKuantitatif;
  final double indeksKualitatif;
  final double indeksKmkk;
  final Map<int, Map<String, double>> detailKriteria;

  const KmkkResult({
    required this.karyawan,
    required this.indeksKuantitatif,
    required this.indeksKualitatif,
    required this.indeksKmkk,
    required this.detailKriteria,
  });
}
