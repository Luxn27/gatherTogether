import 'package:flutter_test/flutter_test.dart';
import 'package:gathertogether/main.dart';
import 'package:gathertogether/strings.dart';

void main() {
  testWidgets('shows group actions without Supabase config', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const GatherTogetherApp(supabaseConfigured: false),
    );

    expect(find.text(AppStrings.appTitle), findsOneWidget);
    expect(find.text(AppStrings.groupsTitle), findsOneWidget);
    expect(find.text(AppStrings.backendNotConfigured), findsOneWidget);
    expect(find.text(AppStrings.createGroup), findsOneWidget);
    expect(find.text(AppStrings.joinGroup), findsOneWidget);
  });
}
