// ============================================================
// MODEL: Kriteria
// ============================================================
class Kriteria {
  final int? id;
  final String nama;
  final String tipe; // 'benefit' | 'cost'
  final double bobot; // Hasil dari AHP (0-1)

  const Kriteria({
    this.id,
    required this.nama,
    required this.tipe,
    this.bobot = 0.0,
  });

  Kriteria copyWith({int? id, String? nama, String? tipe, double? bobot}) {
    return Kriteria(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      tipe: tipe ?? this.tipe,
      bobot: bobot ?? this.bobot,
    );
  }

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'nama': nama,
    'tipe': tipe,
    'bobot': bobot,
  };

  factory Kriteria.fromMap(Map<String, dynamic> m) => Kriteria(
    id: m['id'] as int?,
    nama: m['nama'] as String,
    tipe: m['tipe'] as String,
    bobot: (m['bobot'] as num?)?.toDouble() ?? 0.0,
  );
}

// ============================================================
// MODEL: Karyawan
// ============================================================
class Karyawan {
  final int? id;
  final String nama;
  final String divisi;
  final String jabatan;
  final String foto; // initials/emoji

  const Karyawan({
    this.id,
    required this.nama,
    required this.divisi,
    required this.jabatan,
    this.foto = '',
  });

  Karyawan copyWith({
    int? id,
    String? nama,
    String? divisi,
    String? jabatan,
    String? foto,
  }) => Karyawan(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    divisi: divisi ?? this.divisi,
    jabatan: jabatan ?? this.jabatan,
    foto: foto ?? this.foto,
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'nama': nama,
    'divisi': divisi,
    'jabatan': jabatan,
    'foto': foto,
  };

  factory Karyawan.fromMap(Map<String, dynamic> m) => Karyawan(
    id: m['id'] as int?,
    nama: m['nama'] as String,
    divisi: m['divisi'] as String,
    jabatan: m['jabatan'] as String,
    foto: (m['foto'] as String?) ?? '',
  );

  String get initials {
    final parts = nama.split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return nama.isNotEmpty ? nama[0].toUpperCase() : '?';
  }
}

// ============================================================
// MODEL: Penilaian (nilai karyawan per kriteria)
// ============================================================
class Penilaian {
  final int? id;
  final int karyawanId;
  final int kriteriaId;
  final double nilaiKuantitatif; // Nilai numerik aktual
  final double nilaiKmkk; // Skor KMKK 1-5 (kualitatif)

  const Penilaian({
    this.id,
    required this.karyawanId,
    required this.kriteriaId,
    required this.nilaiKuantitatif,
    required this.nilaiKmkk,
  });

  Penilaian copyWith({
    int? id,
    int? karyawanId,
    int? kriteriaId,
    double? nilaiKuantitatif,
    double? nilaiKmkk,
  }) => Penilaian(
    id: id ?? this.id,
    karyawanId: karyawanId ?? this.karyawanId,
    kriteriaId: kriteriaId ?? this.kriteriaId,
    nilaiKuantitatif: nilaiKuantitatif ?? this.nilaiKuantitatif,
    nilaiKmkk: nilaiKmkk ?? this.nilaiKmkk,
  );

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'karyawan_id': karyawanId,
    'kriteria_id': kriteriaId,
    'nilai_kuantitatif': nilaiKuantitatif,
    'nilai_kmkk': nilaiKmkk,
  };

  factory Penilaian.fromMap(Map<String, dynamic> m) => Penilaian(
    id: m['id'] as int?,
    karyawanId: m['karyawan_id'] as int,
    kriteriaId: m['kriteria_id'] as int,
    nilaiKuantitatif: (m['nilai_kuantitatif'] as num).toDouble(),
    nilaiKmkk: (m['nilai_kmkk'] as num).toDouble(),
  );
}

// ============================================================
// MODEL: AHP Comparison (simpan nilai perbandingan berpasangan)
// ============================================================
class AhpComparison {
  final int? id;
  final int kriteriaIId;
  final int kriteriaJId;
  final double nilai; // Nilai Saaty 1/9 - 9

  const AhpComparison({
    this.id,
    required this.kriteriaIId,
    required this.kriteriaJId,
    required this.nilai,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'kriteria_i_id': kriteriaIId,
    'kriteria_j_id': kriteriaJId,
    'nilai': nilai,
  };

  factory AhpComparison.fromMap(Map<String, dynamic> m) => AhpComparison(
    id: m['id'] as int?,
    kriteriaIId: m['kriteria_i_id'] as int,
    kriteriaJId: m['kriteria_j_id'] as int,
    nilai: (m['nilai'] as num).toDouble(),
  );
}

// ============================================================
// MODEL: HasilSPK (output akhir ranking)
// ============================================================
class HasilSPK {
  final Karyawan karyawan;
  final double skorAkhir;
  final double skorAhp;
  final double skorKmkk;
  final double skorSaw;
  final int ranking;
  final Map<int, double> nilaiPerKriteria; // kriteriaId -> nilai ternormalisasi

  const HasilSPK({
    required this.karyawan,
    required this.skorAkhir,
    required this.skorAhp,
    required this.skorKmkk,
    required this.skorSaw,
    required this.ranking,
    required this.nilaiPerKriteria,
  });
}
