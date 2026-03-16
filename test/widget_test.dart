import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakuro_solver/app.dart';
import 'package:kakuro_solver/features/home/presentation/home_screen.dart';

void main() {
  testWidgets('home screen renders and import button exists', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: KakuroSolverApp()));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Import Puzzle'), findsOneWidget);
  });

  testWidgets('navigates to correction screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: KakuroSolverApp()));
    await tester.tap(find.text('Import Puzzle'));
    await tester.pumpAndSettle();
    expect(find.text('Hybrid Correction'), findsOneWidget);
  });
}
