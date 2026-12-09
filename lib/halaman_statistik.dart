import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'pengelola_tugas.dart';

/// Halaman statistik: total, jumlah selesai, dan persentase selesai.
///
/// Memakai context.watch sehingga angka otomatis berubah setiap kali
/// PengelolaTugas memanggil notifyListeners().
class HalamanStatistik extends StatelessWidget {
  const HalamanStatistik({super.key});

  @override
  Widget build(BuildContext context) {
    final pengelola = context.watch<PengelolaTugas>();

    return Scaffold(
      appBar: AppBar(title: const Text('Statistik')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _KartuStatistik(label: 'Total tugas', nilai: '${pengelola.total}'),
          _KartuStatistik(
            label: 'Selesai',
            nilai: '${pengelola.jumlahSelesai}',
          ),
          _KartuStatistik(
            label: 'Persentase selesai',
            nilai: '${pengelola.persentaseSelesai}%',
          ),
        ],
      ),
    );
  }
}

/// Satu baris statistik berupa label di kiri dan angka di kanan.
class _KartuStatistik extends StatelessWidget {
  const _KartuStatistik({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(
          nilai,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}