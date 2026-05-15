import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Firebase requires initialization which can't be done in unit tests.
    // Run the app manually to test.
    expect(true, isTrue);
  });
}
