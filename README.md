# Tugas Rutin 7 Pemrograman Mobile: Planner Tugas Kuliah dengan State Management

## Identitas

- Nama: Muhammad Rois Lukman Damanik
- NIM: 4243550002
- Kelas: PSIK 24 C

## Deskripsi Singkat

Aplikasi pencatat tugas kuliah dengan tiga halaman: daftar tugas, form tambah tugas, dan statistik. Daftar tugas disimpan di satu state bersama (`PengelolaTugas`, memakai `ChangeNotifier` dan Provider) sehingga perubahan dari satu halaman langsung terlihat di halaman lain. State yang hanya dipakai satu halaman, seperti filter dan isi form, dikelola secara lokal dengan `setState`.

## Fitur

- **Tambah tugas.** Form meminta judul, mata kuliah, dan tenggat (dipilih lewat `showDatePicker`). Kolom yang kosong ditolak dengan pesan kesalahan, dan setelah disimpan aplikasi kembali ke daftar.
- **Tandai selesai.** Kotak centang di setiap tugas mengubah status selesai. Judul tugas yang selesai dicoret.
- **Hapus tugas.** Tombol tempat sampah di setiap tugas menghapusnya dari daftar.
- **Filter daftar.** `FilterChip` Semua, Aktif, dan Selesai menyaring tampilan daftar.
- **Statistik.** Halaman statistik menampilkan total tugas, jumlah selesai, dan persentase selesai, dan angkanya ikut berubah otomatis.
- **Badge tugas aktif.** Ikon tab Tugas di navigasi bawah menampilkan jumlah tugas yang belum selesai.
- **Navigasi.** `go_router` dengan `StatefulShellRoute` untuk dua tab (Tugas dan Statistik), sedangkan form dibuka di rute `/tambah`.
- **Pengujian otomatis.** Empat unit test untuk `PengelolaTugas` dan satu widget test yang membuka aplikasi lalu pindah ke tab Statistik.

Batasan: data hanya tersimpan di memori, jadi semua tugas hilang saat aplikasi ditutup atau halaman di browser dimuat ulang. Aplikasi belum punya fitur ubah tugas, pencarian, pengurutan, maupun pengingat, dan tenggat hanya dicatat tanpa notifikasi.

## Tangkapan Layar

| Daftar | Form | Statistik |
|---|---|---|
| ![Halaman daftar](screenshot/daftar.png) | ![Halaman form](screenshot/form.png) | ![Halaman statistik](screenshot/statistik.png) |

## Peta State pada Aplikasi

Diagram berikut menunjukkan posisi setiap state di pohon widget. Warna hijau adalah state bersama dan warna kuning adalah state lokal.

```mermaid
flowchart TD
    A["PlannerApp<br/>ChangeNotifierProvider(PengelolaTugas)<br/>STATE BERSAMA: daftar tugas"]
    B["MaterialApp.router (_router)"]
    C["KerangkaNavigasi<br/>context.select: jumlahAktif untuk badge"]
    D["HalamanDaftar<br/>context.watch: daftar<br/>STATE LOKAL: _filter lewat setState"]
    E["HalamanStatistik<br/>context.watch: total, selesai, persentase"]
    F["HalamanForm (rute /tambah)<br/>context.read: tambah<br/>STATE LOKAL: controller, tanggal"]

    A --> B
    B --> C
    B --> F
    C --> D
    C --> E

    classDef bersama fill:#c8e6c9,stroke:#2e7d32,color:#000
    classDef lokal fill:#fff9c4,stroke:#f9a825,color:#000
    class A bersama
    class D,F lokal
```

| State | Jenis | Lokasi | Alasan |
|---|---|---|---|
| Daftar tugas | Bersama | `PengelolaTugas`, disediakan oleh `ChangeNotifierProvider` di `PlannerApp` | Dipakai halaman daftar, halaman statistik, dan badge navigasi, serta diubah dari halaman form |
| Filter Semua/Aktif/Selesai | Lokal (ephemeral) | `_HalamanDaftarState._filter` dengan `setState` | Hanya memengaruhi tampilan halaman daftar |
| Isi kolom judul dan mata kuliah | Lokal (ephemeral) | `_judulController` dan `_mataKuliahController` di `_HalamanFormState` | Hanya dipakai form; dibuat di `initState` dan dibuang di `dispose` |
| Tanggal terpilih | Lokal (ephemeral) | `_HalamanFormState._tenggat` | Baru menjadi data bersama setelah tombol Simpan ditekan |

## Penjelasan Lifecycle dan Pemilihan Provider

Halaman form memakai `StatefulWidget` karena punya dua `TextEditingController`. Keduanya dibuat di `initState`, yang dipanggil sekali saat `_HalamanFormState` dibuat, sehingga controller tidak ikut dibuat ulang setiap `build`. Keduanya dibuang di `dispose` karena controller menyimpan sumber daya dan listener; jika tidak dibuang, objeknya tetap tertinggal di memori setelah halaman ditutup. Setelah `showDatePicker` selesai, saya memeriksa `mounted` sebelum memanggil `setState`, supaya tidak mengubah state halaman yang sudah ditutup.

Filter di `HalamanDaftar` saya simpan di `_HalamanDaftarState` dan diubah dengan `setState`, karena hanya dibutuhkan halaman itu (ephemeral state). Daftar tugas berbeda: ia dipakai halaman daftar, halaman statistik, dan badge navigasi, jadi saya simpan di `PengelolaTugas` dan saya sediakan lewat `ChangeNotifierProvider` di `PlannerApp`.

Saya memilih Provider daripada Cubit karena aplikasi ini kecil dan hanya punya satu kumpulan data bersama. Kodenya lebih ringkas, tanpa kelas state dan `emit`, dan `PengelolaTugas` tidak mengimpor pustaka UI sehingga mudah diuji dengan unit test biasa. `context.watch` saya pakai di `build` halaman daftar dan statistik, `context.read` di callback tombol, dan `context.select` di `KerangkaNavigasi` agar badge hanya dibangun ulang ketika `jumlahAktif` berubah.

## Spesifikasi yang Dipenuhi

| Spesifikasi wajib | Penerapan di kode |
|---|---|
| Model `TugasKuliah` dan state bersama dengan operasi tambah, tandai selesai, hapus | `lib/tugas_kuliah.dart`; `lib/pengelola_tugas.dart` (`PengelolaTugas extends ChangeNotifier`: `tambah`, `tandaiSelesai`, `hapus`) |
| Halaman daftar dengan `FilterChip` Semua/Aktif/Selesai yang dikelola `setState` | `lib/halaman_daftar.dart` (`_HalamanDaftarState._filter`) |
| Form dengan `TextEditingController` dibuat di `initState` dan dibuang di `dispose`; simpan menambah ke state bersama lalu kembali | `lib/halaman_form.dart` (`initState`, `dispose`, `_simpan` memakai `context.read` lalu `context.pop()`) |
| Statistik otomatis berubah dan badge tugas aktif memakai `select` | `lib/halaman_statistik.dart` (`context.watch`); `lib/main.dart` (`KerangkaNavigasi` memakai `context.select`) |
| Navigasi dengan go_router | `lib/main.dart` (`GoRouter`, `StatefulShellRoute.indexedStack`, rute `/tambah`) |
| Minimal tiga unit test untuk logika state | `test/pengelola_tugas_test.dart` (empat unit test) |
| Minimal tiga halaman yang berbagi state | `HalamanDaftar`, `HalamanForm`, `HalamanStatistik` |

## Struktur Proyek

```
lib/main.dart                    PlannerApp, rute GoRouter, KerangkaNavigasi
lib/tugas_kuliah.dart            model TugasKuliah
lib/pengelola_tugas.dart         PengelolaTugas (state bersama, ChangeNotifier)
lib/format_tanggal.dart          fungsi formatTanggal (dd/MM/yyyy)
lib/halaman_daftar.dart          HalamanDaftar dan FilterTugas
lib/halaman_form.dart            HalamanForm
lib/halaman_statistik.dart       HalamanStatistik
test/pengelola_tugas_test.dart   empat unit test untuk PengelolaTugas
test/widget_test.dart            widget test membuka aplikasi dan tab Statistik
screenshot/                      tangkapan layar tiga halaman
```

## Pernyataan Penggunaan AI

Dalam tugas ini saya memakai Claude untuk membantu membaca modul, merancang pembagian state bersama dan lokal, menulis kode awal untuk `PengelolaTugas`, tiga halaman, dan unit test, serta menyusun draf README. Di komputer saya sendiri, saya membuat proyek Flutter dan repositori GitHub, menempelkan kode ke setiap file, lalu menjalankan aplikasinya di Edge dengan tampilan ponsel untuk mencoba menambah tugas, mencentang tugas selesai, dan melihat statistik. Ketika `flutter test` gagal karena file `PengelolaTugas` salah nama dan file tesnya kosong, saya mengirim pesan errornya ke Claude, lalu memperbaikinya sampai `flutter analyze` bersih dan semua tes lulus. Tangkapan layar tiga halaman, penyesuaian README, serta commit bertahap dan push ke GitHub juga saya kerjakan sendiri.

## Cara Menjalankan

```
flutter pub get
flutter run -d edge
flutter analyze
flutter test
```