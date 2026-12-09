import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'format_tanggal.dart';
import 'pengelola_tugas.dart';

/// Halaman form tambah tugas.
///
/// Semua state di sini bersifat lokal (ephemeral): isi kolom teks dan
/// tanggal terpilih. Kedua controller dibuat di initState dan dibuang
/// di dispose agar tidak bocor memori.
class HalamanForm extends StatefulWidget {
  const HalamanForm({super.key});

  @override
  State<HalamanForm> createState() => _HalamanFormState();
}

class _HalamanFormState extends State<HalamanForm> {
  final _kunciForm = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _mataKuliahController;
  DateTime? _tenggat;
  bool _tenggatKosong = false;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController();
    _mataKuliahController = TextEditingController();
  }

  @override
  void dispose() {
    _judulController.dispose();
    _mataKuliahController.dispose();
    super.dispose();
  }

  /// Membuka pemilih tanggal lalu menyimpan hasilnya.
  Future<void> _pilihTanggal() async {
    final sekarang = DateTime.now();
    final dipilih = await showDatePicker(
      context: context,
      initialDate: _tenggat ?? sekarang,
      firstDate: DateTime(sekarang.year - 1),
      lastDate: DateTime(sekarang.year + 5),
    );
    // Setelah await, pastikan halaman masih ada sebelum memakai setState.
    if (!mounted || dipilih == null) return;
    setState(() {
      _tenggat = dipilih;
      _tenggatKosong = false;
    });
  }

  /// Memvalidasi isian, menambah tugas ke state bersama, lalu kembali.
  void _simpan() {
    final formValid = _kunciForm.currentState!.validate();
    final tenggat = _tenggat;
    setState(() => _tenggatKosong = tenggat == null);
    if (!formValid || tenggat == null) return;

    context.read<PengelolaTugas>().tambah(
      judul: _judulController.text.trim(),
      mataKuliah: _mataKuliahController.text.trim(),
      tenggat: tenggat,
    );
    context.pop();
  }

  String? _wajibIsi(String? nilai, String pesan) {
    return (nilai == null || nilai.trim().isEmpty) ? pesan : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Tugas')),
      body: Form(
        key: _kunciForm,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _judulController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Judul tugas',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _wajibIsi(v, 'Judul tidak boleh kosong'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mataKuliahController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Mata kuliah',
                border: OutlineInputBorder(),
              ),
              validator: (v) => _wajibIsi(v, 'Mata kuliah tidak boleh kosong'),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pilihTanggal,
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tenggat',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: const OutlineInputBorder(),
                  errorText: _tenggatKosong ? 'Pilih tenggat dulu' : null,
                ),
                child: Text(
                  _tenggat == null ? 'Pilih tanggal' : formatTanggal(_tenggat!),
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save),
              label: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}