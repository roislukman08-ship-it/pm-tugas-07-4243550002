/// Satu tugas kuliah. Objek ini tidak dapat diubah (immutable);
/// perubahan dilakukan dengan membuat salinan lewat [copyWith].
class TugasKuliah {
  const TugasKuliah({
    required this.id,
    required this.judul,
    required this.mataKuliah,
    required this.tenggat,
    this.selesai = false,
  });

  /// Pengenal unik, dipakai untuk rute detail dan operasi ubah/hapus.
  final int id;
  final String judul;
  final String mataKuliah;
  final DateTime tenggat;
  final bool selesai;

  /// Membuat salinan dengan status selesai yang diganti.
  TugasKuliah copyWith({bool? selesai}) {
    return TugasKuliah(
      id: id,
      judul: judul,
      mataKuliah: mataKuliah,
      tenggat: tenggat,
      selesai: selesai ?? this.selesai,
    );
  }
}