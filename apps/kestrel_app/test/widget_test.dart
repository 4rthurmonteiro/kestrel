import 'package:flutter_test/flutter_test.dart';
import 'package:kestrel_app/main.dart';
import 'package:kestrel_core/kestrel_core.dart';

void main() {
  testWidgets('shows the app name and the core version', (tester) async {
    await tester.pumpWidget(const KestrelApp());
    expect(find.text('Kestrel'), findsOneWidget);
    expect(find.text('Version $kestrelVersion'), findsOneWidget);
  });
}
