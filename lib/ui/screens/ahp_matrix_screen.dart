// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../core/constants/saaty_scale.dart';
import '../../data/models/models.dart';
import '../../data/repositories/spk_repository.dart';
import '../../logic/ahp_engine.dart';

class AhpMatrixScreen extends StatefulWidget {
  const AhpMatrixScreen({super.key});
  @override
  State<AhpMatrixScreen> createState() => _AhpMatrixScreenState();
}

class _AhpMatrixScreenState extends State<AhpMatrixScreen>
    with SingleTickerProviderStateMixin {
  final _repo = SpkRepository();
  List<Kriteria> _kriteria = [];
  AhpResult? _result;
  bool _loading = true;
  bool _calculating = false;

  // Map "i-j" (index based) -> Saaty value
  final Map<String, double> _comparisons = {};

  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _kriteria = await _repo.getKriteria();
    final saved = await _repo.getComparisons();
    final idList = _kriteria.map((k) => k.id!).toList();
    for (final c in saved) {
      final i = idList.indexOf(c.kriteriaIId);
      final j = idList.indexOf(c.kriteriaJId);
      if (i >= 0 && j >= 0) _comparisons['$i-$j'] = c.nilai;
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Matriks AHP'),
          backgroundColor: AppTheme.bgDeep,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          bottom: TabBar(
            controller: _tabCtrl,
            indicatorColor: AppTheme.accent,
            labelColor: AppTheme.textPrimary,
            unselectedLabelColor: AppTheme.textMuted,
            tabs: const [
              Tab(text: 'Perbandingan'),
              Tab(text: 'Hasil AHP'),
            ],
          ),
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              )
            : _kriteria.length < 2
                ? _buildNotEnough()
                : TabBarView(
                    controller: _tabCtrl,
                    children: [_buildComparisonTab(), _buildResultTab()],
                  ),
      );

  Widget _buildNotEnough() => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.warning_rounded, color: AppTheme.warning, size: 48),
            SizedBox(height: 16),
            Text(
              'Minimal 2 kriteria diperlukan',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            SizedBox(height: 8),
            Text(
              'Tambahkan kriteria terlebih dahulu',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ],
        ),
      );

  Widget _buildComparisonTab() => Column(
        children: [
          _buildInfoBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (int i = 0; i < _kriteria.length; i++)
                  for (int j = i + 1; j < _kriteria.length; j++)
                    _buildComparisonCard(i, j),
                const SizedBox(height: 80),
              ],
            ),
          ),
          _buildCalculateButton(),
        ],
      );

  Widget _buildInfoBanner() => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.accent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.compare_arrows_rounded,
                color: AppTheme.accent, size: 20),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Bandingkan setiap pasang kriteria menggunakan skala Saaty 1-9',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      );

  Widget _buildComparisonCard(int i, int j) {
    final val = _comparisons['$i-$j'] ?? 1.0;
    final isReciprocal = val < 1;
    final displayVal = isReciprocal ? 1 / val : val;
    final saatyIndex = displayVal.round().clamp(1, 9) - 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _kriteria[i].nama,
                  style: const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const Text(
                ' vs ',
                style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
              ),
              Expanded(
                child: Text(
                  _kriteria[j].nama,
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                    color: AppTheme.secondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Who is more important selector
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _dominanceBtn(_kriteria[i].nama, true, isReciprocal, () {
                // i > j: set normal value
                setState(
                  () => _comparisons['$i-$j'] = displayVal.round().toDouble(),
                );
              }),
              const SizedBox(width: 8),
              _dominanceBtn(
                _kriteria[j].nama,
                false,
                !isReciprocal || val == 1,
                () {
                  // j > i: set reciprocal
                  setState(
                    () => _comparisons['$i-$j'] =
                        1 / displayVal.round().toDouble(),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Saaty slider
          Row(
            children: [
              Text(
                '1',
                style: TextStyle(
                  color: AppTheme.saatyColors[0],
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: AppTheme.saatyColors[saatyIndex],
                    thumbColor: AppTheme.saatyColors[saatyIndex],
                    inactiveTrackColor: AppTheme.borderColor,
                    overlayColor: AppTheme.saatyColors[saatyIndex].withOpacity(
                      0.2,
                    ),
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 10,
                    ),
                    trackHeight: 4,
                  ),
                  child: Slider(
                    value: displayVal.clamp(1.0, 9.0),
                    min: 1.0,
                    max: 9.0,
                    divisions: 8,
                    onChanged: (v) {
                      final rounded = v.round().toDouble();
                      setState(() {
                        if (!isReciprocal || val == 1) {
                          _comparisons['$i-$j'] = rounded;
                        } else {
                          _comparisons['$i-$j'] = 1 / rounded;
                        }
                      });
                    },
                  ),
                ),
              ),
              Text(
                '9',
                style: TextStyle(
                  color: AppTheme.saatyColors[8],
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),

          // Saaty label
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.saatyColors[saatyIndex].withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                SaatyScale.labels[saatyIndex],
                style: TextStyle(
                  color: AppTheme.saatyColors[saatyIndex],
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dominanceBtn(
    String label,
    bool isLeft,
    bool isActive,
    VoidCallback onTap,
  ) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isActive
                ? AppTheme.primary.withOpacity(0.15)
                : AppTheme.bgSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isActive ? AppTheme.primary : AppTheme.borderColor,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? AppTheme.primary : AppTheme.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );

  Widget _buildCalculateButton() => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppTheme.bgDeep,
          border: Border(top: BorderSide(color: AppTheme.borderColor)),
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _calculating ? null : _calculate,
                icon: _calculating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppTheme.bgDeep,
                        ),
                      )
                    : const Icon(Icons.calculate_rounded, size: 20),
                label: Text(_calculating ? 'Menghitung...' : 'Hitung AHP'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      );

  Future<void> _calculate() async {
    setState(() => _calculating = true);
    // Save comparisons to DB
    await _repo.resetComparisons();
    final idList = _kriteria.map((k) => k.id!).toList();
    for (final entry in _comparisons.entries) {
      final parts = entry.key.split('-');
      final i = int.parse(parts[0]);
      final j = int.parse(parts[1]);
      await _repo.simpanComparison(
        AhpComparison(
          kriteriaIId: idList[i],
          kriteriaJId: idList[j],
          nilai: entry.value,
        ),
      );
    }

    final engine = AhpEngine(_repo);
    final result = await engine.calculate(_kriteria);

    setState(() {
      _result = result;
      _calculating = false;
    });

    if (result != null) {
      _tabCtrl.animateTo(1);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.isConsistent
                ? '✓ AHP Konsisten (CR=${(result.cr * 100).toStringAsFixed(2)}%)'
                : '⚠ Tidak Konsisten (CR=${(result.cr * 100).toStringAsFixed(2)}%) > 10%',
          ),
          backgroundColor:
              result.isConsistent ? AppTheme.success : AppTheme.warning,
        ),
      );
    }
  }

  Widget _buildResultTab() {
    if (_result == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.pending_actions_rounded,
              color: AppTheme.textMuted,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum ada hasil AHP',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => _tabCtrl.animateTo(0),
              child: const Text(
                'Pergi ke tab Perbandingan',
                style: TextStyle(color: AppTheme.primary),
              ),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildConsistencyCard(),
        const SizedBox(height: 16),
        _buildWeightsCard(),
        const SizedBox(height: 16),
        _buildMatrixCard(),
      ],
    );
  }

  Widget _buildConsistencyCard() {
    final r = _result!;
    final isOk = r.isConsistent;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isOk
            ? AppTheme.success.withOpacity(0.1)
            : AppTheme.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOk
              ? AppTheme.success.withOpacity(0.4)
              : AppTheme.warning.withOpacity(0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isOk ? Icons.check_circle_rounded : Icons.warning_rounded,
                color: isOk ? AppTheme.success : AppTheme.warning,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                isOk ? 'Matriks Konsisten' : 'Matriks Tidak Konsisten',
                style: TextStyle(
                  color: isOk ? AppTheme.success : AppTheme.warning,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _metricRow('λ max', r.lambdaMax.toStringAsFixed(4)),
          _metricRow('CI (Consistency Index)', r.ci.toStringAsFixed(4)),
          _metricRow(
            'CR (Consistency Ratio)',
            '${(r.cr * 100).toStringAsFixed(2)}%',
          ),
          _metricRow('Threshold CR', '≤ 10%'),
        ],
      ),
    );
  }

  Widget _metricRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style:
                  const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
            Text(
              value,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );

  Widget _buildWeightsCard() => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bobot Kriteria (Priority Vector)',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            for (int i = 0; i < _kriteria.length; i++) ...[
              _buildWeightBar(_kriteria[i].nama, _result!.weights[i], i),
              if (i < _kriteria.length - 1) const SizedBox(height: 12),
            ],
          ],
        ),
      );

  Widget _buildWeightBar(String name, double weight, int idx) {
    final colors = [
      AppTheme.primary,
      AppTheme.secondary,
      AppTheme.accent,
      AppTheme.success,
      AppTheme.warning,
    ];
    final color = colors[idx % colors.length];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            Text(
              '${(weight * 100).toStringAsFixed(2)}%',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: weight,
            backgroundColor: AppTheme.bgSurface,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildMatrixCard() {
    final n = _kriteria.length;
    final m = _result!.matrix;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Matriks Perbandingan Berpasangan',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: WidgetStateProperty.all(AppTheme.bgSurface),
              dataRowColor: WidgetStateProperty.all(Colors.transparent),
              border: TableBorder.all(color: AppTheme.borderColor, width: 0.5),
              columns: [
                const DataColumn(
                  label: Text('', style: TextStyle(color: AppTheme.textMuted)),
                ),
                for (int j = 0; j < n; j++)
                  DataColumn(
                    label: Text(
                      'C${j + 1}',
                      style: const TextStyle(
                        color: AppTheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
              rows: [
                for (int i = 0; i < n; i++)
                  DataRow(
                    cells: [
                      DataCell(
                        Text(
                          'C${i + 1}',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      for (int j = 0; j < n; j++)
                        DataCell(
                          Text(
                            m[i][j] == 1
                                ? '1'
                                : m[i][j] > 1
                                    ? m[i][j].toStringAsFixed(0)
                                    : '1/${(1 / m[i][j]).toStringAsFixed(0)}',
                            style: TextStyle(
                              color: i == j
                                  ? AppTheme.textMuted
                                  : AppTheme.textPrimary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
