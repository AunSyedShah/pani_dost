import 'package:flutter_test/flutter_test.dart';
import 'package:paanidost/src/app.dart';

void main() {
  testWidgets('Paani Dost app loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const PaaniDostApp());

    expect(find.text('Paani Dost'), findsWidgets);
  });
}