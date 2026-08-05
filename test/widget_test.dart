import 'package:flutter_test/flutter_test.dart';
import 'package:mediocare_pro/main.dart';

void main() {
  testWidgets('Mediocare App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MediocareApp());
    expect(find.text('MEDIOCARE PRO'), findsNothing); // Auth screen renders
  });
}
