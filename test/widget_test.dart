import 'package:flutter_test/flutter_test.dart';
import 'package:cantine_universitaire/app/app.dart';

void main() {
  testWidgets('App should render', (WidgetTester tester) async {
    await tester.pumpWidget(const CantineApp(firebaseReady: false));
    expect(find.text('Cantine Universitaire'), findsOneWidget);
  });
}
