
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calsnap/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('CalSnap app loads profile screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalSnapApp());

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Create Your Profile'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('PERSONAL INFORMATION'), findsOneWidget);
  });
}

