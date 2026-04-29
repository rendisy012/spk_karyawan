import '../core/utils/matrix_utils.dart';
import '../data/models/models.dart';
import '../data/repositories/spk_repository.dart';

class AhpResult {
  final List<double> weights; // Priority vector (bobot per kriteria)
  final double lambdaMax;
  final double ci;
  final double cr;
  final bool isConsistent;
  final List<List<double>> matrix;

  const AhpResult({
    required this.weights,
    required this.lambdaMax,
    required this.ci,
    required this.cr,
    required this.isConsistent,
    required this.matrix,
  });
}

class AhpEngine {
  final SpkRepository _repo;

  AhpEngine(this._repo);

  /// Hitung AHP dari data comparison yang tersimpan
  Future<AhpResult?> calculate(List<Kriteria> kriteriaList) async {
    if (kriteriaList.length < 2) return null;

    final comparisons = await _repo.getComparisons();
    final n = kriteriaList.length;
    final idList = kriteriaList.map((k) => k.id!).toList();

    // Build map key: "id_i-id_j" -> nilai
    final Map<String, double> valueMap = {};
    for (final c in comparisons) {
      final iIdx = idList.indexOf(c.kriteriaIId);
      final jIdx = idList.indexOf(c.kriteriaJId);
      if (iIdx >= 0 && jIdx >= 0) {
        valueMap['$iIdx-$jIdx'] = c.nilai;
      }
    }

    // Build reciprocal matrix
    final matrix = MatrixUtils.buildMatrix(n, valueMap);

    // Hitung priority vector
    final weights = MatrixUtils.priorityVector(matrix);
    final lMax = MatrixUtils.lambdaMax(matrix, weights);
    final ci = MatrixUtils.consistencyIndex(lMax, n);
    final cr = MatrixUtils.consistencyRatio(ci, n);

    // Simpan bobot ke database
    for (int i = 0; i < kriteriaList.length; i++) {
      await _repo.updateBobot(kriteriaList[i].id!, weights[i]);
    }

    return AhpResult(
      weights: weights,
      lambdaMax: lMax,
      ci: ci,
      cr: cr,
      isConsistent: cr <= 0.10,
      matrix: matrix,
    );
  }
}
