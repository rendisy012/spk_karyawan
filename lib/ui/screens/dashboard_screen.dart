// ignore_for_file: unused_import, deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../data/repositories/spk_repository.dart';
import '../widgets/gradient_card.dart';
import 'ahp_matrix_screen.dart';
import 'karyawan_screen.dart';
import 'kriteria_screen.dart';
import 'penilaian_karyawan.dart';
import 'ranking_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final _repo = SpkRepository();
  int _karyawanCount = 0;
  int _kriteriaCount = 0;
  int _penilaianCount = 0;
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _animCtrl.forward();
    _loadStats();
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStats() async {
    final karyawan = await _repo.getKaryawan();
    final kriteria = await _repo.getKriteria();
    final penilaian = await _repo.getAllPenilaian();
    if (mounted) {
      setState(() {
        _karyawanCount = karyawan.length;
        _kriteriaCount = kriteria.length;
        _penilaianCount = penilaian.length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeroCard(),
                  const SizedBox(height: 24),
                  _buildStatsRow(),
                  const SizedBox(height: 28),
                  _buildSectionLabel('Menu Utama'),
                  const SizedBox(height: 12),
                  _buildMenuGrid(),
                  const SizedBox(height: 28),
                  _buildSectionLabel('Tentang Proyek'),
                  const SizedBox(height: 12),
                  _buildAboutCard(),
                  const SizedBox(height: 40),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() => SliverAppBar(
        expandedHeight: 0,
        floating: true,
        backgroundColor: AppTheme.bgDeep,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.secondary],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.bar_chart_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'SPK Karyawan',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: AppTheme.textSecondary),
            onPressed: _loadStats,
            tooltip: 'Refresh',
          ),
        ],
      );

  Widget _buildHeroCard() => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
          borderRadius: BorderRadius.circular(20),
          border:
              Border.all(color: AppTheme.primary.withOpacity(0.3), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: AppTheme.primary.withOpacity(0.4)),
                  ),
                  child: const Text(
                    'AHP + SAW + KMKK',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Text(
              'Sistem Pendukung\nKeputusan Karyawan',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w800,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Model Hibrid berbasis indeks kinerja kuantitatif dan kualitatif untuk promosi jabatan optimal.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _navigateTo(context, const RankingScreen()),
              icon: const Icon(Icons.leaderboard_rounded, size: 18),
              label: const Text('Lihat Ranking'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.bgDeep,
              ),
            ),
          ],
        ),
      );

  Widget _buildStatsRow() => Row(
        children: [
          _buildStatCard(
            'Karyawan',
            _karyawanCount,
            Icons.people_rounded,
            AppTheme.primary,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Kriteria',
            _kriteriaCount,
            Icons.tune_rounded,
            AppTheme.secondary,
          ),
          const SizedBox(width: 12),
          _buildStatCard(
            'Penilaian',
            _penilaianCount,
            Icons.assignment_rounded,
            AppTheme.accent,
          ),
        ],
      );

  Widget _buildStatCard(String label, int value, IconData icon, Color color) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.25)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 10),
              Text(
                '$value',
                style: TextStyle(
                  color: color,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildSectionLabel(String label) => Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 2,
        ),
      );

  Widget _buildMenuGrid() => GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.1,
        children: [
          _buildMenuCard(
            'Data Karyawan',
            'Kelola data karyawan',
            Icons.people_rounded,
            AppTheme.primary,
            () => _navigateTo(context, const KaryawanScreen()),
          ),
          _buildMenuCard(
            'Kriteria',
            'Kelola kriteria SPK',
            Icons.tune_rounded,
            AppTheme.secondary,
            () => _navigateTo(context, const KriteriaScreen()),
          ),
          _buildMenuCard(
            'Matriks AHP',
            'Perbandingan berpasangan',
            Icons.grid_on_rounded,
            AppTheme.accent,
            () => _navigateTo(context, const AhpMatrixScreen()),
          ),
          _buildMenuCard(
            'Penilaian',
            'Input nilai karyawan',
            Icons.assignment_rounded,
            AppTheme.success,
            () => _navigateTo(context, const PenilaianKaryawanScreen()),
          ),
          _buildMenuCard(
            'Hasil Ranking',
            'Lihat rekomendasi SPK',
            Icons.leaderboard_rounded,
            AppTheme.warning,
            () => _navigateTo(context, const RankingScreen()),
          ),
          _buildMenuCard(
            'Reset Data',
            'Kembalikan ke default',
            Icons.restore_rounded,
            AppTheme.error,
            _confirmReset,
          ),
        ],
      );

  Widget _buildMenuCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

  Widget _buildAboutCard() => Container(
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
              'Proyek ETS SPK - 2025/2026',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
                'Mata Kuliah', 'Sistem Penunjang Keputusan (KOM6307)'),
            _buildInfoRow('Model', 'AHP + SAW + KMKK Hibrid'),
            _buildInfoRow('Kasus', 'Pemilihan Karyawan Terbaik'),
            _buildInfoRow('Dosen', 'Dr. Eneng Tita Tosida, STP, MSi., M.Kom.'),
            _buildInfoRow('Universitas', 'Universitas Pakuan'),
          ],
        ),
      );

  Widget _buildInfoRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: Text(
                label,
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
              ),
            ),
            const Text(
              ': ',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(
                    color: AppTheme.textSecondary, fontSize: 12),
              ),
            ),
          ],
        ),
      );

  Future<void> _navigateTo(BuildContext context, Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    _loadStats();
  }

  Future<void> _confirmReset() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text(
          'Reset Data',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: const Text(
          'Semua data akan direset ke default. Lanjutkan?',
          style: TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Reset', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _repo.resetAll();
      await _loadStats();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data berhasil direset ke default'),
            backgroundColor: AppTheme.success,
          ),
        );
      }
    }
  }
}
