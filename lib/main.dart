import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'halaman_daftar.dart';
import 'halaman_form.dart';
import 'halaman_statistik.dart';
import 'pengelola_tugas.dart';

void main() => runApp(const PlannerApp());

/// Rute aplikasi. Daftar dan statistik berada di dalam kerangka navigasi
/// (StatefulShellRoute), sedangkan form dibuka layar penuh di atasnya.
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          KerangkaNavigasi(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HalamanDaftar(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/statistik',
              builder: (context, state) => const HalamanStatistik(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(path: '/tambah', builder: (context, state) => const HalamanForm()),
  ],
);

/// Akar aplikasi. PengelolaTugas disediakan di sini sehingga bisa
/// diakses oleh semua halaman (state bersama).
class PlannerApp extends StatelessWidget {
  const PlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PengelolaTugas(),
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,   // <- baris baru
        title: 'Planner Tugas Kuliah',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}

/// Kerangka dengan navigasi bawah dan badge jumlah tugas aktif.
class KerangkaNavigasi extends StatelessWidget {
  const KerangkaNavigasi({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    // select: bagian ini hanya dibangun ulang bila jumlahAktif berubah.
    final jumlahAktif = context.select(
      (PengelolaTugas p) => p.jumlahAktif,
    );
    final ikonTugas = Badge.count(
      count: jumlahAktif,
      isLabelVisible: jumlahAktif > 0,
      child: const Icon(Icons.checklist),
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          // Menekan tab yang sedang aktif kembali ke halaman awal tab itu.
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(icon: ikonTugas, label: 'Tugas'),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
        ],
      ),
    );
  }
}