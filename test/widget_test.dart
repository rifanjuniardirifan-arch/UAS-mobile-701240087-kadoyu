import 'package:flutter_test/flutter_test.dart';
import 'package:kadoyu_uas/main.dart';

void main() {
  testWidgets('KADOYU app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const KadoyuApp());

    expect(find.byType(KadoyuApp), findsOneWidget);
  });
}