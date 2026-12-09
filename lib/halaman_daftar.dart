import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'format_tanggal.dart';
import 'pengelola_tugas.dart';
import 'tugas_kuliah.dart';

/// Pilihan filter daftar tugas.
enum FilterTugas { semua, aktif, selesai }

/// Halaman daftar tugas.
///
/// Dua jenis state dipakai di sini:
/// - state bersama (daftar tugas) dibaca dari PengelolaTugas lewat Provider;
/// - state lokal (filter terpilih) adalah ephemeral state yang diatur
///   dengan setState karena hanya dipakai halaman ini.
class HalamanDaftar extends StatefulWidget {
  const HalamanDaftar({super.key});

  @override
  State<HalamanDaftar> createState() => _HalamanDaftarState();
}

class _HalamanDaftarState extends State<HalamanDaftar> {
  FilterTugas _filter = FilterTugas.semua;

  static const Map<FilterTugas, String> _labelFilter = {
    FilterTugas.semua: 'Semua',
    FilterTugas.aktif: 'Aktif',
    FilterTugas.selesai: 'Selesai',
  };

  /// Menyaring daftar sesuai filter yang sedang dipilih.
  List<TugasKuliah> _terapkanFilter(List<TugasKuliah> semua) {
    return switch (_filter) {
      FilterTugas.semua => semua,
      FilterTugas.aktif => semua.where((t) => !t.selesai).toList(),
      FilterTugas.selesai => semua.where((t) => t.selesai).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    // watch: halaman dibangun ulang setiap daftar tugas berubah.
    final daftar = _terapkanFilter(context.watch<PengelolaTugas>().daftar);

    return Scaffold(
      appBar: AppBar(title: const Text('Planner Tugas Kuliah')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 8,
              children: [
                for (final f in FilterTugas.values)
                  FilterChip(
                    label: Text(_labelFilter[f]!),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
              ],
            ),
          ),
          Expanded(
            child: daftar.isEmpty
                ? Center(
                    child: Text(
                      _filter == FilterTugas.semua
                          ? 'Belum ada tugas. Tekan tombol Tugas untuk menambah.'
                          : 'Tidak ada tugas pada filter ini.',
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: daftar.length,
                    itemBuilder: (context, i) {
                      final tugas = daftar[i];
                      return ListTile(
                        key: ValueKey(tugas.id),
                        leading: Checkbox(
                          value: tugas.selesai,
                          // read: di dalam callback tidak perlu mendengarkan.
                          onChanged: (nilai) => context
                              .read<PengelolaTugas>()
                              .tandaiSelesai(tugas.id, nilai ?? false),
                        ),
                        title: Text(
                          tugas.judul,
                          style: tugas.selesai
                              ? const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                )
                              : null,
                        ),
                        subtitle: Text(
                          '${tugas.mataKuliah} · ${formatTanggal(tugas.tenggat)}',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Hapus tugas',
                          onPressed: () =>
                              context.read<PengelolaTugas>().hapus(tugas.id),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tambah'),
        icon: const Icon(Icons.add),
        label: const Text('Tugas'),
      ),
    );
  }
}