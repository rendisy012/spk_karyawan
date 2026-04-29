// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/spk_repository.dart';

class PenilaianKaryawanScreen extends StatefulWidget {
  const PenilaianKaryawanScreen({super.key});
  @override
  State<PenilaianKaryawanScreen> createState() =>
      _PenilaianKaryawanScreenState();
}

class _PenilaianKaryawanScreenState extends State<PenilaianKaryawanScreen> {
  final _repo = SpkRepository();
  List<Karyawan> _karyawan = [];
  List<Kriteria> _kriteria = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _karyawan = await _repo.getKaryawan();
    _kriteria = await _repo.getKriteria();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Penilaian Karyawan'),
          backgroundColor: AppTheme.bgDeep,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              )
            : _buildBody(),
      );

  Widget _buildBody() {
    if (_karyawan.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada karyawan',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }
    if (_kriteria.isEmpty) {
      return const Center(
        child: Text(
          'Belum ada kriteria',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _karyawan.length,
      itemBuilder: (_, i) => _buildKaryawanCard(_karyawan[i]),
    );
  }

  Widget _buildKaryawanCard(Karyawan k) {
    final colors = [
      AppTheme.primary,
      AppTheme.secondary,
      AppTheme.accent,
      AppTheme.success,
      AppTheme.warning,
    ];
    final color = colors[_karyawan.indexOf(k) % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: color.withOpacity(0.15),
                  child: Text(
                    k.initials,
                    style: TextStyle(color: color, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        k.nama,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${k.jabatan} · ${k.divisi}',
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _openPenilaianForm(k),
                  icon: const Icon(Icons.edit_rounded, size: 16),
                  label: const Text('Nilai', style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: AppTheme.bgDeep,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                  ),
                ),
              ],
            ),
          ),
          // Quick summary
          FutureBuilder<List<Penilaian>>(
            future: _repo.getPenilaianKaryawan(k.id!),
            builder: (_, snap) {
              final data = snap.data ?? [];
              if (data.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppTheme.borderColor),
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'Belum ada penilaian',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 11),
                    ),
                  ),
                );
              }
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppTheme.borderColor)),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: data.map((p) {
                    final kr = _kriteria
                        .where((x) => x.id == p.kriteriaId)
                        .firstOrNull;
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.bgSurface,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            kr?.nama ?? 'C${p.kriteriaId}',
                            style: const TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 9,
                            ),
                          ),
                          Text(
                            '${p.nilaiKuantitatif.toStringAsFixed(0)} | KMKK:${p.nilaiKmkk.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _openPenilaianForm(Karyawan karyawan) async {
    final existingList = await _repo.getPenilaianKaryawan(karyawan.id!);
    final Map<int, Penilaian> existing = {
      for (var p in existingList) p.kriteriaId: p,
    };

    // Controllers for each kriteria
    final Map<int, TextEditingController> kuanCtrl = {};
    final Map<int, double> kmkkVals = {};

    for (final k in _kriteria) {
      final ex = existing[k.id!];
      kuanCtrl[k.id!] = TextEditingController(
        text: ex?.nilaiKuantitatif.toStringAsFixed(0) ?? '',
      );
      kmkkVals[k.id!] = ex?.nilaiKmkk ?? 3.0;
    }

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, scrollCtrl) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.textMuted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Penilaian - ${karyawan.nama}',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        for (final k in _kriteria) {
                          final kuanVal =
                              double.tryParse(kuanCtrl[k.id!]?.text ?? '') ?? 0;
                          final kmkk = kmkkVals[k.id!] ?? 3.0;
                          await _repo.simpanPenilaian(
                            Penilaian(
                              karyawanId: karyawan.id!,
                              kriteriaId: k.id!,
                              nilaiKuantitatif: kuanVal,
                              nilaiKmkk: kmkk,
                            ),
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                        setState(() {});
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.success,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                      ),
                      child: const Text(
                        'Simpan',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    children: _kriteria
                        .map(
                          (k) => _buildKriteriaInput(
                            k,
                            kuanCtrl[k.id!]!,
                            kmkkVals[k.id!]!,
                            (v) => setModalState(() => kmkkVals[k.id!] = v),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    setState(() {});
  }

  Widget _buildKriteriaInput(
    Kriteria k,
    TextEditingController kuanCtrl,
    double kmkkVal,
    Function(double) onKmkkChange,
  ) {
    final kmkkColors = [
      AppTheme.error,
      AppTheme.warning,
      AppTheme.warning,
      AppTheme.success,
      AppTheme.success,
    ];
    final kmkkLabels = [
      'Sangat Kurang',
      'Kurang',
      'Cukup',
      'Baik',
      'Sangat Baik',
    ];
    final idx = (kmkkVal.round() - 1).clamp(0, 4);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color:
                      (k.tipe == 'benefit' ? AppTheme.success : AppTheme.error)
                          .withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  k.tipe == 'benefit' ? '↑' : '↓',
                  style: TextStyle(
                    color:
                        k.tipe == 'benefit' ? AppTheme.success : AppTheme.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                k.nama,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Kuantitatif input
          TextField(
            controller: kuanCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(color: AppTheme.textPrimary),
            decoration: const InputDecoration(
              labelText: 'Nilai Kuantitatif',
              hintText: 'Masukkan nilai numerik',
              prefixIcon: Icon(
                Icons.numbers_rounded,
                color: AppTheme.textMuted,
                size: 18,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 14),

          // KMKK slider (1-5)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Indeks KMKK',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: kmkkColors[idx].withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${kmkkVal.round()} - ${kmkkLabels[idx]}',
                  style: TextStyle(
                    color: kmkkColors[idx],
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: kmkkColors[idx],
              thumbColor: kmkkColors[idx],
              inactiveTrackColor: AppTheme.borderColor,
              overlayColor: kmkkColors[idx].withOpacity(0.2),
              trackHeight: 4,
            ),
            child: Slider(
              value: kmkkVal,
              min: 1,
              max: 5,
              divisions: 4,
              onChanged: onKmkkChange,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              5,
              (i) => Text(
                '${i + 1}',
                style: TextStyle(
                  color: i + 1 == kmkkVal.round()
                      ? kmkkColors[i]
                      : AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: i + 1 == kmkkVal.round()
                      ? FontWeight.w700
                      : FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
