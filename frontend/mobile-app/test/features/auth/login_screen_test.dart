import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/api/api_client.dart';
import 'package:mobile_app/core/auth/session_controller.dart';
import 'package:mobile_app/features/auth/login_screen.dart';
import 'package:provider/provider.dart';

Widget _wrap(VoidCallback onRegister) {
  final api = ApiClient(baseUrl: 'http://api.test');
  return MultiProvider(
    providers: [
      Provider<ApiClient>.value(value: api),
      ChangeNotifierProvider<SessionController>(
        create: (_) => SessionController(apiClient: api),
      ),
    ],
    child: MaterialApp(home: LoginScreen(onNavigateToRegister: onRegister)),
  );
}

void main() {
  testWidgets('campos vazios mostram erro inline, sem diálogo', (tester) async {
    await tester.pumpWidget(_wrap(() {}));
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();

    expect(find.byKey(const Key('login-error')), findsOneWidget);
    expect(find.text('Preencha e-mail e senha.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('alterna visibilidade da senha com ícones (sem emoji)', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap(() {}));
    await tester.pump(const Duration(seconds: 1));

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    await tester.tap(find.byTooltip('Mostrar senha'));
    await tester.pump();
    expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
  });

  testWidgets('"Criar conta" chama a navegação para o cadastro', (
    tester,
  ) async {
    var called = false;
    await tester.pumpWidget(_wrap(() => called = true));
    await tester.pump(const Duration(seconds: 1));

    await tester.ensureVisible(find.byKey(const Key('register-link')));
    await tester.tap(find.byKey(const Key('register-link')));
    expect(called, isTrue);
  });
}
