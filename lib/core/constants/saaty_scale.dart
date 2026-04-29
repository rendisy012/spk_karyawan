class SaatyScale {
  static const List<double> values = [1, 2, 3, 4, 5, 6, 7, 8, 9];

  static const List<String> labels = [
    '1 - Sama Penting',
    '2 - Di antara 1-3',
    '3 - Sedikit Lebih Penting',
    '4 - Di antara 3-5',
    '5 - Lebih Penting',
    '6 - Di antara 5-7',
    '7 - Sangat Lebih Penting',
    '8 - Di antara 7-9',
    '9 - Mutlak Lebih Penting',
  ];

  static const List<String> shortLabels = [
    'Sama',
    '2',
    'Sedikit',
    '4',
    'Lebih',
    '6',
    'Sangat',
    '8',
    'Mutlak',
  ];

  /// Random Index (RI) for AHP consistency check
  /// Index 0 = n=1, Index 1 = n=2, ..., Index 9 = n=10
  static const List<double> randomIndex = [
    0.00,
    0.00,
    0.58,
    0.90,
    1.12,
    1.24,
    1.32,
    1.41,
    1.45,
    1.49,
  ];

  /// Max acceptable Consistency Ratio
  static const double maxCR = 0.10;
}

class KmkkConfig {
  /// Default bobot dimensi KMKK
  static const Map<String, double> defaultDimensiBobot = {
    'Kinerja Tugas': 0.35,
    'Kinerja Kontekstual': 0.25,
    'Perilaku Kerja': 0.25,
    'Kompetensi': 0.15,
  };

  /// Skala penilaian KMKK (1-5)
  static const List<String> skalaLabel = [
    '1 - Sangat Kurang',
    '2 - Kurang',
    '3 - Cukup',
    '4 - Baik',
    '5 - Sangat Baik',
  ];
}
