import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kidstv_player/main.dart';

void main() {
  testWidgets('KidsTVApp initializes without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: KidsTVApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle(const Duration(milliseconds: 3000));
    expect(find.byType(KidsTVApp), findsOneWidget);
  });
}
