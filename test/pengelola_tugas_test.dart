import 'package:flutter_test/flutter_test.dart';
import 'package:pm_tugas_07_4243550002/pengelola_tugas.dart';

void main() {
  late PengelolaTugas pengelola;

  setUp(() {
    pengelola = PengelolaTugas();
  });

  test('tambah menambah tugas baru berstatus belum selesai dan memberi notifikasi',
      () {
    var jumlahNotifikasi = 0;
    pengelola.addListener(() => jumlahNotifikasi++);

    pengelola.tambah(
      judul: 'TR 7',
      mataKuliah: 'Pemrograman Mobile',
      tenggat: DateTime(2026, 12, 10),
    );

    expect(pengelola.total, 1);
    expect(pengelola.daftar.first.judul, 'TR 7');
    expect(pengelola.daftar.first.selesai, isFalse);
    expect(pengelola.jumlahAktif, 1);
    expect(jumlahNotifikasi, 1);
  });

  test('tandaiSelesai mengubah status, jumlahAktif, dan persentaseSelesai', () {
    for (final judul in ['TR 3', 'TR 4', 'TR 7']) {
      pengelola.tambah(
        judul: judul,
        mataKuliah: 'Contoh',
        tenggat: DateTime(2026, 12, 10),
      );
    }

    pengelola.tandaiSelesai(1, true);
    pengelola.tandaiSelesai(3, true);

    expect(pengelola.jumlahSelesai, 2);
    expect(pengelola.jumlahAktif, 1);
    expect(pengelola.persentaseSelesai, 67); // 2 dari 3, dibulatkan
  });

  test('hapus membuang tugas dan persentase 0 saat daftar kosong', () {
    pengelola.tambah(
      judul: 'TR 4',
      mataKuliah: 'Contoh',
      tenggat: DateTime(2026, 12, 10),
    );
    final id = pengelola.daftar.first.id;

    pengelola.hapus(id);

    expect(pengelola.total, 0);
    expect(pengelola.cari(id), isNull);
    expect(pengelola.persentaseSelesai, 0); // tidak error pembagian nol
  });

  test('id tidak dikenal tidak mengubah data dan tidak memberi notifikasi', () {
    pengelola.tambah(
      judul: 'TR 3',
      mataKuliah: 'Contoh',
      tenggat: DateTime(2026, 12, 10),
    );
    var jumlahNotifikasi = 0;
    pengelola.addListener(() => jumlahNotifikasi++);

    pengelola.tandaiSelesai(999, true);
    pengelola.hapus(999);

    expect(pengelola.total, 1);
    expect(pengelola.jumlahSelesai, 0);
    expect(jumlahNotifikasi, 0);
  });
}