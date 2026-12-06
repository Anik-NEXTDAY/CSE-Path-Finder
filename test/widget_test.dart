import 'package:flutter_test/flutter_test.dart';
import 'package:cse_pathfinder/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('CSE Pathfinder App smoke test', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CSEPathfinderApp(hasOnboarded: true));
    await tester.pumpAndSettle();

    // Verify that the app displays CSE Path and CSE Pathfinder branding
    expect(find.textContaining('CSE Path'), findsWidgets);
  });
}
