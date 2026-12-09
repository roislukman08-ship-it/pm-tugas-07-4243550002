import 'package:flutter/foundation.dart';

import 'tugas_kuliah.dart';

/// State bersama untuk seluruh aplikasi: daftar tugas beserta
/// operasi tambah, tandai selesai, dan hapus.
///
/// Kelas ini tidak mengimpor pustaka UI sehingga dapat diuji
/// dengan unit test biasa.
class PengelolaTugas extends ChangeNotifier {
  final List<TugasKuliah> _daftar = [];
  int _idBerikutnya = 1;

  /// Salinan daftar yang tidak dapat diubah, agar UI tidak memodifikasi
  /// data langsung tanpa melalui method di kelas ini.
  List<TugasKuliah> get daftar => List.unmodifiable(_daftar);

  int get total => _daftar.length;

  int get jumlahSelesai => _daftar.where((t) => t.selesai).length;

  int get jumlahAktif => total - jumlahSelesai;

  /// Persentase tugas selesai (0-100, dibulatkan).
  /// Bernilai 0 bila belum ada tugas, untuk menghindari pembagian dengan nol.
  int get persentaseSelesai =>
      total == 0 ? 0 : (jumlahSelesai * 100 / total).round();

  /// Mencari tugas berdasarkan id; null bila tidak ada.
  TugasKuliah? cari(int id) {
    for (final t in _daftar) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// Menambah tugas baru dengan status belum selesai.
  void tambah({
    required String judul,
    required String mataKuliah,
    required DateTime tenggat,
  }) {
    _daftar.add(
      TugasKuliah(
        id: _idBerikutnya++,
        judul: judul,
        mataKuliah: mataKuliah,
        tenggat: tenggat,
      ),
    );
    notifyListeners(); // beri tahu semua widget yang mendengarkan
  }

  /// Mengubah status selesai sebuah tugas. Tidak melakukan apa pun
  /// (dan tidak memberi notifikasi) bila id tidak ditemukan.
  void tandaiSelesai(int id, bool selesai) {
    final i = _daftar.indexWhere((t) => t.id == id);
    if (i == -1) return;
    _daftar[i] = _daftar[i].copyWith(selesai: selesai);
    notifyListeners();
  }

  /// Menghapus tugas berdasarkan id.
  void hapus(int id) {
    final panjangLama = _daftar.length;
    _daftar.removeWhere((t) => t.id == id);
    if (_daftar.length != panjangLama) notifyListeners();
  }
}