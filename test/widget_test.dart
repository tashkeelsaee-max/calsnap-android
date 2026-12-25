
import 'package:flutter_test/flutter_test.dart';
import 'package:calsnap/main.dart';

void main() {
  testWidgets('CalSnap app loads', (WidgetTester tester) async {
    await tester.pumpWidget(const CalSnapApp());

    expect(find.text('CalSnap'), findsOneWidget);
    expect(find.text('Explore Food'), findsOneWidget);
    expect(find.text('Scan Your Food'), findsOneWidget);
  });
}

