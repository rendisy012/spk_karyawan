// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../core/utils/matrix_utils.dart';
import '../../data/models/models.dart';
import '../../data/repositories/spk_repository.dart';
import '../../logic/hybrid_spk.dart';

class RankingScreen extends StatefulWidget {
  const RankingScreen({super.key});
  @override
  State<RankingScreen> createState() => _RankingScreenState();
}

class _RankingScreenState extends State<RankingScreen>
    with SingleTickerProviderStateMixin {
  final _repo = SpkRepository();
  HybridResult? _result;
  bool _loading = false;
  late AnimationController _animCtrl;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _hitung();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _hitung() async {
    setState(() => _loading = true);
    final spk = HybridSpk(_repo);
    final result = await spk.hitung();
    if (mounted) {
      setState(() {
        _result = result;
        _loading = false;
      });
      _animCtrl.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Hasil Ranking SPK'),
          backgroundColor: AppTheme.bgDeep,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: _hitung,
              tooltip: 'Hitung Ulang',
            ),
          ],
        ),
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              )
            : _result == null
                ? const Center(
                    child: Text(
                      'Gagal menghitung',
                      style: TextStyle(color: AppTheme.error),
                    ),
                  )
                : _buildBody(),
      );

  Widget _buildBody() {
    final r = _result!;

    if (!r.isSuccess) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppTheme.warning,
                size: 56,
              ),
              const SizedBox(height: 16),
              Text(
                r.pesan,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildStatusBanner()),
        if (r.hasilRanking.isNotEmpty) ...[
          SliverToBoxAdapter(child: _buildPodium()),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'PERINGKAT LENGKAP',
                style: TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (_, i) => _buildRankCard(r.hasilRanking[i], i),
              childCount: r.hasilRanking.length,
            ),
          ),
          SliverToBoxAdapter(child: _buildAhpSummary()),
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ],
    );
  }

  Widget _buildStatusBanner() {
    final r = _result!;
    final isConsistent = r.ahpResult?.isConsistent ?? false;
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isConsistent
            ? AppTheme.success.withOpacity(0.1)
            : AppTheme.warning.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isConsistent
              ? AppTheme.success.withOpacity(0.4)
              : AppTheme.warning.withOpacity(0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(
            isConsistent ? Icons.check_circle_rounded : Icons.warning_rounded,
            color: isConsistent ? AppTheme.success : AppTheme.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              r.pesan,
              style: TextStyle(
                color: isConsistent ? AppTheme.success : AppTheme.warning,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium() {
    final ranking = _result!.hasilRanking;
    if (ranking.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Text(
            '🏆 TOP KANDIDAT',
            style: TextStyle(
              color: AppTheme.warning,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // 2nd place
              if (ranking.length >= 2) _podiumItem(ranking[1], 2, 80),
              const SizedBox(width: 12),
              // 1st place
              _podiumItem(ranking[0], 1, 110),
              const SizedBox(width: 12),
              // 3rd place
              if (ranking.length >= 3) _podiumItem(ranking[2], 3, 65),
            ],
          ),
        ],
      ),
    );
  }

  Widget _podiumItem(HasilSPK hasil, int rank, double height) {
    final colors = {
      1: AppTheme.warning,
      2: AppTheme.textSecondary,
      3: AppTheme.accent,
    };
    final emojis = {1: '🥇', 2: '🥈', 3: '🥉'};
    final color = colors[rank]!;

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(emojis[rank]!, style: const TextStyle(fontSize: 24)),
        const SizedBox(height: 6),
        CircleAvatar(
          radius: rank == 1 ? 30 : 24,
          backgroundColor: color.withOpacity(0.2),
          child: Text(
            hasil.karyawan.initials,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w900,
              fontSize: rank == 1 ? 18 : 14,
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: 90,
          child: Text(
            hasil.karyawan.nama,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: rank == 1 ? 12 : 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${(hasil.skorAkhir * 100).toStringAsFixed(1)}%',
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: rank == 1 ? 80 : 70,
          height: height,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            border: Border.all(color: color.withOpacity(0.4)),
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRankCard(HasilSPK hasil, int idx) {
    final isTop = idx < 3;
    final medalColors = [
      AppTheme.warning,
      AppTheme.textSecondary,
      AppTheme.accent,
    ];
    final color = isTop ? medalColors[idx] : AppTheme.textMuted;

    return AnimatedBuilder(
      animation: _animCtrl,
      builder: (_, child) {
        final delay = idx * 0.1;
        final progress = Curves.easeOut.transform(
          (((_animCtrl.value - delay) / (1 - delay)).clamp(0.0, 1.0)),
        );
        return Transform.translate(
          offset: Offset(0, (1 - progress) * 30),
          child: Opacity(opacity: progress, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isTop ? color.withOpacity(0.05) : AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isTop ? color.withOpacity(0.3) : AppTheme.borderColor,
            width: isTop ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                // Rank badge
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      NumberUtils.rankEmoji(hasil.ranking),
                      style: const TextStyle(fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Karyawan info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasil.karyawan.nama,
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '${hasil.karyawan.jabatan} · ${hasil.karyawan.divisi}',
                        style: const TextStyle(
                          color: AppTheme.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                // Skor akhir
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${(hasil.skorAkhir * 100).toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    const Text(
                      'Skor Akhir',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Score breakdown
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.bgSurface,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  _scoreRow('SAW (50%)', hasil.skorSaw, AppTheme.primary),
                  const SizedBox(height: 8),
                  _scoreRow('AHP (30%)', hasil.skorAhp, AppTheme.secondary),
                  const SizedBox(height: 8),
                  _scoreRow('KMKK (20%)', hasil.skorKmkk, AppTheme.accent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreRow(String label, double score, Color color) => Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: score.clamp(0.0, 1.0),
                backgroundColor: AppTheme.borderColor,
                valueColor: AlwaysStoppedAnimation<Color>(color),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 45,
            child: Text(
              '${(score * 100).toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      );

  Widget _buildAhpSummary() {
    final ahp = _result?.ahpResult;
    if (ahp == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.all(16),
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
            'Ringkasan Perhitungan',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Formula Hibrid:',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.bgSurface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.primary.withOpacity(0.3)),
            ),
            child: const Text(
              'Skor = 0.50 × SAW + 0.30 × AHP + 0.20 × KMKK',
              style: TextStyle(
                color: AppTheme.primary,
                fontSize: 12,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(height: 16),
          _metricRow('λ max AHP', ahp.lambdaMax.toStringAsFixed(4)),
          _metricRow('CI', ahp.ci.toStringAsFixed(4)),
          _metricRow('CR', '${(ahp.cr * 100).toStringAsFixed(2)}%'),
          _metricRow(
            'Konsistensi',
            ahp.isConsistent ? '✓ Konsisten' : '✗ Tidak Konsisten',
          ),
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
}
