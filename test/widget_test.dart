import 'package:flutter_test/flutter_test.dart';
import 'package:revanth_ply/main.dart';
import 'package:revanth_ply/widgets/shared_components.dart';

void main() {
  testWidgets('RevanthPlyApp shows branded logo splash with zero Supabase text',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RevanthPlyApp());
    expect(find.byType(BrandedSplashScreen), findsOneWidget);
    expect(find.textContaining('Supabase'), findsNothing);
  });
}
