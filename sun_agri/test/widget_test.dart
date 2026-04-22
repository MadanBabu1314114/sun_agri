import 'package:flutter_test/flutter_test.dart';
import 'package:sun_agri/main.dart';

void main() {
  testWidgets('App loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const SunAgriApp());
    await tester.pumpAndSettle();
    
    expect(find.text('Smart Agri AI'), findsOneWidget);
  });
}