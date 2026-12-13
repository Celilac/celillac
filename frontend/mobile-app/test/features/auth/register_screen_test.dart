import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/api/api_client.dart';
import 'package:mobile_app/core/auth/session_controller.dart';
import 'package:mobile_app/features/auth/register_screen.dart';
import 'package:provider/provider.dart';

Future<void> _pump(WidgetTester tester, {VoidCallback? onLogin}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final api = ApiClient(baseUrl: 'http://api.test');
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider<SessionController>(
          create: (_) => SessionController(apiClient: api),
        ),
      ],
      child: MaterialApp(
        home: RegisterScreen(onNavigateToLogin: onLogin ?? () {}),
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('alterna visibilidade das senhas com ícones (sem emoji)', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(2));
    await tester.tap(find.byTooltip('Mostrar senha').first);
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    expect(find.text('👁'), findsNothing);
  });

  testWidgets('checklist de senha acompanha o que o usuário digita', (
    tester,
  ) async {
    await _pump(tester);
    final fields = find.byType(TextField);

    expect(find.byIcon(Icons.check_circle), findsNothing);

    await tester.enterText(fields.at(1), 'abc');
    await tester.pump();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(1)); // minúscula

    await tester.enterText(fields.at(1), 'Abcdef1!');
    await tester.pump();
    expect(find.byIcon(Icons.check_circle), findsNWidgets(5));
  });

  testWidgets('confirmação diferente mostra erro no próprio campo', (
    tester,
  ) async {
    await _pump(tester);
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(1), 'Abcdef1!');
    await tester.enterText(fields.at(2), 'Abcdef1');
    await tester.pump();

    expect(find.text('As senhas devem ser iguais.'), findsOneWidget);
  });

  testWidgets('"Fazer login" chama a navegação para o login', (tester) async {
    var called = false;
    await _pump(tester, onLogin: () => called = true);

    await tester.ensureVisible(find.byKey(const Key('login-link')));
    await tester.tap(find.byKey(const Key('login-link')));
    expect(called, isTrue);
  });

  testWidgets(
    'selo de perfil diz "Consumidor" (restrições são definidas depois)',
    (tester) async {
      await _pump(tester);

      expect(find.textRange.ofSubstring('Consumidor'), findsOneWidget);
      expect(find.textRange.ofSubstring('Celíaco'), findsNothing);
    },
  );
}
