import 'package:flutter_test/flutter_test.dart';
import 'package:chalo_together/main.dart';

void main() {
  testWidgets('shows ChaLo ToGeTheR home screen', (tester) async {
    await tester.pumpWidget(const ChaloApp());
    expect(find.text('ChaLo ToGeTheR'), findsOneWidget);
    expect(find.text('Offer'), findsOneWidget);
    expect(find.text('Find'), findsOneWidget);
  });
}
