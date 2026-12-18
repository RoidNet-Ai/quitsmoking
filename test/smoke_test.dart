import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quitsmoking/app.dart';
import 'package:quitsmoking/core/state/app_state.dart';
import 'package:quitsmoking/data/app_spec.dart';

void main() {
  testWidgets('home renders the app name and the guide entry', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    await tester.pumpWidget(AppRoot(state: state));
    await tester.pumpAndSettle();
    expect(find.text(spec.nameEn), findsOneWidget);
    expect(find.text(spec.taglineEn), findsOneWidget);
  });
}
