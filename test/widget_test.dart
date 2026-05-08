import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartschool/main.dart';

void main() {
  testWidgets('SmartSchool smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SmartSchoolApp()));
    await tester.pump();
    // Cukup pastikan tidak crash saat startup
    expect(tester.takeException(), isNull);
  });
}
