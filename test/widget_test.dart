import 'package:flutter_test/flutter_test.dart';
import 'package:paws_and_puzzles/main.dart';
import 'package:shared_preferences/shared_preferences.dart'; // NEW: Import this

void main() {
  testWidgets('App starts and builds correctly', (WidgetTester tester) async {
    // THE FIX IS HERE: We need to initialize SharedPreferences for the test
    // and pass it to MyApp, just like we do in main.dart.
    
    // Set up a mock instance of SharedPreferences for the test environment.
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Now we can pump the widget with the required 'prefs' parameter.
    // We also remove the 'const' keyword.
    await tester.pumpWidget(MyApp(prefs: prefs));

    // The rest of the test can be adapted or removed if not needed.
    // For now, we'll just verify that the app builds without crashing.
    // You could add a test to find the "Paws and Puzzles" title.
    // expect(find.text('Paws and Puzzles'), findsOneWidget);
  });
}