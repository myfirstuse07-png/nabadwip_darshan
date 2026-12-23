import 'package:flutter_test/flutter_test.dart';
import 'package:nabadwip_darshan/app.dart';
void main() {
  testWidgets('home screen renders key sections', (tester) async {
    await tester.pumpWidget(const NabadwipDarshanApp());
    expect(find.text('NABADWIP\nDARSHAN'), findsOneWidget);
    expect(find.text('Discover More'), findsOneWidget);
  });
}
