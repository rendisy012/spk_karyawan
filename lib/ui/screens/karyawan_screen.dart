// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../core/constants/app_theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/spk_repository.dart';

class KaryawanScreen extends StatefulWidget {
  const KaryawanScreen({super.key});
  @override
  State<KaryawanScreen> createState() => _KaryawanScreenState();
}

class _KaryawanScreenState extends State<KaryawanScreen> {
  final _repo = SpkRepository();
  List<Karyawan> _karyawanList = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _karyawanList = await _repo.getKaryawan();
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Data Karyawan'),
        backgroundColor: AppTheme.bgDeep,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // ... (Bagian atas Scaffold tetap sama)
      floatingActionButton: Container(
        margin: const EdgeInsets.only(
            bottom: 10, right: 4), // Memberi sedikit jarak dari pojok
        child: FloatingActionButton.extended(
          onPressed: () => _showForm(context, null),
          // Menyesuaikan elevasi agar ada efek shadow cyan yang halus
          elevation: 4,
          highlightElevation: 8,
          // Mengatur bentuk tombol agar lebih modern (StadiumBorder)
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          icon: const Icon(Icons.person_add_rounded, size: 22),
          label: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Tambah',
              style: TextStyle(
                fontWeight: FontWeight.w800, // Lebih tebal agar jelas
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
          ),
          backgroundColor: AppTheme.primary,
          foregroundColor: AppTheme.bgDeep,
        ),
      ),
      // ... (Bagian body ke bawah tetap sama)
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primary),
            )
          : _karyawanList.isEmpty
              ? _buildEmpty()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _karyawanList.length,
                  itemBuilder: (_, i) => _buildCard(_karyawanList[i]),
                ),
    );
  }

  Widget _buildEmpty() => const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline_rounded,
                size: 64, color: AppTheme.textMuted),
            SizedBox(height: 16),
            Text(
              'Belum ada karyawan',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
            SizedBox(height: 8),
            Text(
              'Tambahkan karyawan untuk memulai',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
            ),
          ],
        ),
      );

  Widget _buildCard(Karyawan k) {
    final colors = [
      AppTheme.primary,
      AppTheme.secondary,
      AppTheme.accent,
      AppTheme.success,
      AppTheme.warning,
    ];
    final color = colors[_karyawanList.indexOf(k) % colors.length];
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
          CircleAvatar(
            radius: 26,
            backgroundColor: color.withOpacity(0.15),
            child: Text(
              k.initials,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  k.nama,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${k.jabatan} · ${k.divisi}',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            color: AppTheme.bgSurface,
            onSelected: (val) {
              if (val == 'edit') _showForm(context, k);
              if (val == 'hapus') _hapus(k);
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

  Future<void> _showForm(BuildContext context, Karyawan? existing) async {
    final namaCtrl = TextEditingController(text: existing?.nama ?? '');
    final divisiCtrl = TextEditingController(text: existing?.divisi ?? '');
    final jabatanCtrl = TextEditingController(text: existing?.jabatan ?? '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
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
              existing == null ? 'Tambah Karyawan' : 'Edit Karyawan',
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),
            _field('Nama Lengkap', namaCtrl, Icons.person_rounded),
            const SizedBox(height: 12),
            _field('Divisi', divisiCtrl, Icons.business_rounded),
            const SizedBox(height: 12),
            _field('Jabatan', jabatanCtrl, Icons.work_rounded),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (namaCtrl.text.trim().isEmpty) return;
                  final k = Karyawan(
                    id: existing?.id,
                    nama: namaCtrl.text.trim(),
                    divisi: divisiCtrl.text.trim(),
                    jabatan: jabatanCtrl.text.trim(),
                  );
                  if (existing == null) {
                    await _repo.tambahKaryawan(k);
                  } else {
                    await _repo.editKaryawan(k);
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
    );
  }

  Widget _field(String label, TextEditingController ctrl, IconData icon) =>
      TextField(
        controller: ctrl,
        style: const TextStyle(color: AppTheme.textPrimary),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.textMuted, size: 20),
        ),
      );

  Future<void> _hapus(Karyawan k) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        title: const Text(
          'Hapus Karyawan',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: Text(
          'Hapus ${k.nama}?',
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
      await _repo.hapusKaryawan(k.id!);
      await _load();
    }
  }
}
