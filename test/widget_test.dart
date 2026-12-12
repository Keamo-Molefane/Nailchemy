import 'package:flutter_test/flutter_test.dart';
import 'package:nailchemy_v1/main.dart';

void main() {
  testWidgets('Nailchemy app loads with navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NailchemyApp());

    expect(find.text('Nailchemy'), findsAtLeastNWidgets(1));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Add appointment'), findsOneWidget);
  });
}
