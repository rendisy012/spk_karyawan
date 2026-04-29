// ignore_for_file: curly_braces_in_flow_control_structures

import 'dart:math' as math;

class MatrixUtils {
  /// Normalize a square matrix column-by-column, then average rows → priority vector
  static List<double> priorityVector(List<List<double>> matrix) {
    final n = matrix.length;
    final colSums = List<double>.filled(n, 0.0);

    for (int j = 0; j < n; j++) {
      for (int i = 0; i < n; i++) {
        colSums[j] += matrix[i][j];
      }
    }

    final normalized = List.generate(n, (i) => List<double>.filled(n, 0.0));
    for (int i = 0; i < n; i++) {
      for (int j = 0; j < n; j++) {
        normalized[i][j] = matrix[i][j] / colSums[j];
      }
    }

    final weights = List<double>.filled(n, 0.0);
    for (int i = 0; i < n; i++) {
      double sum = 0;
      for (int j = 0; j < n; j++) sum += normalized[i][j];
      weights[i] = sum / n;
    }
    return weights;
  }

  /// Compute λmax from weight vector and original matrix
  static double lambdaMax(List<List<double>> matrix, List<double> weights) {
    final n = matrix.length;
    double lambdaSum = 0;
    for (int i = 0; i < n; i++) {
      double dot = 0;
      for (int j = 0; j < n; j++) {
        dot += matrix[i][j] * weights[j];
      }
      lambdaSum += dot / weights[i];
    }
    return lambdaSum / n;
  }

  /// Consistency Index
  static double consistencyIndex(double lambdaMax, int n) {
    return (lambdaMax - n) / (n - 1);
  }

  /// Consistency Ratio
  static double consistencyRatio(double ci, int n) {
    const ri = [0.00, 0.00, 0.58, 0.90, 1.12, 1.24, 1.32, 1.41, 1.45, 1.49];
    if (n < 1 || n > ri.length) return 0;
    if (ri[n - 1] == 0) return 0;
    return ci / ri[n - 1];
  }

  /// Build reciprocal matrix from upper-triangle values map
  static List<List<double>> buildMatrix(int n, Map<String, double> values) {
    final m = List.generate(n, (_) => List<double>.filled(n, 1.0));
    for (int i = 0; i < n; i++) {
      for (int j = i + 1; j < n; j++) {
        final val = values['$i-$j'] ?? 1.0;
        m[i][j] = val;
        m[j][i] = 1.0 / val;
      }
    }
    return m;
  }
}

class NumberUtils {
  static String formatDecimal(double value, {int decimals = 4}) {
    return value.toStringAsFixed(decimals);
  }

  static String formatPercent(double value) {
    return '${(value * 100).toStringAsFixed(1)}%';
  }

  static String rankEmoji(int rank) {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '#$rank';
    }
  }

  static double clamp(double val, double min, double max) {
    return math.max(min, math.min(max, val));
  }
}
