// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/spk_repository.dart';

class KriteriaScreen extends StatefulWidget {
  const KriteriaScreen({super.key});
  @override
  State<KriteriaScreen> createState() => _KriteriaScreenState();
}

class _KriteriaScreenState extends State<KriteriaScreen> {
  final _repo = SpkRepository();
  List<Kriteria> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _list = await _repo.getKriteria();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Kriteria Penilaian'),
          backgroundColor: AppTheme.bgDeep,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        // ... (Bagian AppBar tetap sama)
        floatingActionButton: Container(
          margin: const EdgeInsets.only(bottom: 10, right: 4),
          child: FloatingActionButton.extended(
            onPressed: () => _showForm(context, null),
            // Memberikan elevasi agar terlihat kontras di atas daftar kriteria
            elevation: 4,
            focusElevation: 8,
            // Memastikan bentuk tombol tetap konsisten (Stadium Shape)
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            icon: const Icon(Icons.add_rounded, size: 24),
            label: const Padding(
              padding: EdgeInsets.only(
                  left: 4, right: 8), // Padding ekstra untuk teks panjang
              child: Text(
                'Tambah Kriteria',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            backgroundColor: AppTheme.secondary,
            foregroundColor: Colors.white,
          ),
        ),
        // ... (Bagian body tetap sama)
        body: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primary),
              )
            : Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: _list.isEmpty
                        ? const Center(
                            child: Text(
                              'Belum ada kriteria',
                              style: TextStyle(color: AppTheme.textSecondary),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _list.length,
                            itemBuilder: (_, i) => _buildCard(_list[i], i),
                          ),
                  ),
                ],
              ),
      );

  Widget _buildHeader() => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.secondary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.secondary.withOpacity(0.3)),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: AppTheme.secondary,
              size: 20,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Bobot akan dihitung otomatis melalui AHP. Anda hanya perlu menentukan nama dan tipe kriteria.',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _buildCard(Kriteria k, int idx) {
    final isBenefit = k.tipe == 'benefit';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.secondary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'C${idx + 1}',
                style: const TextStyle(
                  color: AppTheme.secondary,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  k.nama,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _typeBadge(k.tipe, isBenefit),
                    const SizedBox(width: 8),
                    if (k.bobot > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Bobot: ${(k.bobot * 100).toStringAsFixed(1)}%',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: AppTheme.bgSurface,
            onSelected: (v) {
              if (v == 'edit') _showForm(context, k);
              if (v == 'hapus') _hapus(k);
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_rounded, color: AppTheme.primary, size: 18),
                    SizedBox(width: 8),
                    Text('Edit', style: TextStyle(color: AppTheme.textPrimary)),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'hapus',
                child: Row(
                  children: [
                    Icon(Icons.delete_rounded, color: AppTheme.error, size: 18),
                    SizedBox(width: 8),
                    Text('Hapus', style: TextStyle(color: AppTheme.error)),
                  ],
                ),
              ),
            ],
            child: const Icon(
              Icons.more_vert_rounded,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeBadge(String tipe, bool isBenefit) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color:
              (isBenefit ? AppTheme.success : AppTheme.error).withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isBenefit
                  ? Icons.trending_up_rounded
                  : Icons.trending_down_rounded,
              color: isBenefit ? AppTheme.success : AppTheme.error,
              size: 12,
            ),
            const SizedBox(width: 4),
            Text(
              isBenefit ? 'Benefit' : 'Cost',
              style: TextStyle(
                color: isBenefit ? AppTheme.success : AppTheme.error,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );

  Future<void> _showForm(BuildContext context, Kriteria? existing) async {
    final namaCtrl = TextEditingController(text: existing?.nama ?? '');
    String tipe = existing?.tipe ?? 'benefit';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existing == null ? 'Tambah Kriteria' : 'Edit Kriteria',
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: namaCtrl,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  labelText: 'Nama Kriteria',
                  prefixIcon: Icon(
                    Icons.label_rounded,
                    color: AppTheme.textMuted,
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tipe Kriteria',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _tipeBtn(
                    'benefit',
                    'Benefit',
                    Icons.trending_up_rounded,
                    AppTheme.success,
                    tipe,
                    (v) => setModalState(() => tipe = v),
                  ),
                  const SizedBox(width: 12),
                  _tipeBtn(
                    'cost',
                    'Cost',
                    Icons.trending_down_rounded,
                    AppTheme.error,
                    tipe,
                    (v) => setModalState(() => tipe = v),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    if (namaCtrl.text.trim().isEmpty) return;
                    final k = Kriteria(
                      id: existing?.id,
                      nama: namaCtrl.text.trim(),
                      tipe: tipe,
                    );
                    if (existing == null) {
                      await _repo.tambahKriteria(k);
                    } else {
                      await _repo.editKriteria(k);
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                    await _load();
                  },
                  child: Text(existing == null ? 'Tambah' : 'Simpan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tipeBtn(
    String value,
    String label,
    IconData icon,
    Color color,
    String current,
    Function(String) onTap,
  ) {
    final isSelected = current == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.15) : AppTheme.bgSurface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : AppTheme.borderColor,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isSelected ? color : AppTheme.textMuted,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? color : AppTheme.textMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _hapus(Kriteria k) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text(
          'Hapus Kriteria',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: Text(
          'Hapus "${k.nama}"?',
          style: const TextStyle(color: AppTheme.textSecondary),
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
            child: const Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _repo.hapusKriteria(k.id!);
      await _load();
    }
  }
}
