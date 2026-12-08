import 'package:alcohol_health_app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders AlcoholHealthApp foundation shell', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AlcoholHealthApp()));

    expect(find.text('Alcohol & Health Tracker'), findsOneWidget);
    expect(find.text('Phase 01 Foundation Ready'), findsOneWidget);
  });
}
