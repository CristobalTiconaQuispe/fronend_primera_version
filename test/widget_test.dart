import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fronend/app.dart';

void main() {
  testWidgets('App renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: App()),
    );
    expect(find.text('Mesa de Ayuda'), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
