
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

    await tester.pumpAndSettle();

    expect(find.text('Create Your Profile'), findsOneWidget);
    expect(find.text('Save Profile & Continue'), findsOneWidget);
  });
}

