import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pm_tugas_07_4243550002/main.dart';

void main() {
  testWidgets('daftar kosong tampil, lalu tab Statistik bisa dibuka', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const PlannerApp());

    expect(find.text('Planner Tugas Kuliah'), findsOneWidget);
    expect(find.textContaining('Belum ada tugas'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Statistik'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total tugas'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
  });
}