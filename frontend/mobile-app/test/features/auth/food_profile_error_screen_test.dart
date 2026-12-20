import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/api/api_client.dart';
import 'package:mobile_app/api/api_exception.dart';
import 'package:mobile_app/app.dart';
import 'package:mobile_app/core/auth/session_controller.dart';
import 'package:mobile_app/core/links/external_link_launcher.dart';
import 'package:mobile_app/core/storage/recent_checks_storage.dart';
import 'package:mobile_app/core/storage/secure_token_storage.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/features/auth/food_profile_error_screen.dart';
import 'package:mobile_app/features/auth/login_screen.dart';
import 'package:mobile_app/features/onboarding/onboarding_profile_screen.dart';
import 'package:provider/provider.dart';

String _makeConsumerJwt() {
  String b64(Map<String, dynamic> m) =>
      base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
  return '${b64({'alg': 'HS256', 'typ': 'JWT'})}.'
      '${b64({
    'sub': 'user-1',
    'role': 'CELIACO',
    'iat': 1,
    'exp': (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 3600,
  })}.sig';
}

class _FakeStorage extends SecureTokenStorage {
  _FakeStorage([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> delete() async => token = null;
}

void _disableAnimations(WidgetTester tester) {
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
}

void main() {
  group('FoodProfileErrorScreen', () {
    testWidgets('exibe mensagem de serviço indisponível em falha de rede/503', (tester) async {
      _disableAnimations(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: FoodProfileErrorScreen(
            error: ApiException.serviceUnavailable(),
            onRetry: () {},
            onLogout: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Não foi possível verificar seu perfil alimentar.'), findsOneWidget);
      expect(find.text(ApiException.serviceUnavailableMessage), findsOneWidget);
      expect(find.byKey(const Key('food-profile-retry')), findsOneWidget);
      expect(find.byKey(const Key('food-profile-logout')), findsOneWidget);
    });

    testWidgets('exibe mensagem de sessão expirada em 401 sem vazar erro do backend', (tester) async {
      _disableAnimations(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: FoodProfileErrorScreen(
            error: const ApiException('Token revogado na blacklist', statusCode: 401),
            onRetry: () {},
            onLogout: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sua sessão expirou ou é inválida. Entre novamente para continuar.'), findsOneWidget);
      expect(find.textContaining('blacklist'), findsNothing);
    });

    testWidgets('exibe mensagem genérica em 500 sem expor texto técnico', (tester) async {
      _disableAnimations(tester);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: FoodProfileErrorScreen(
            error: const ApiException('Postgres relation missing', statusCode: 500),
            onRetry: () {},
            onLogout: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verifique sua conexão e tente novamente.'), findsOneWidget);
      expect(find.textContaining('Postgres'), findsNothing);
    });

    testWidgets('aciona onRetry e onLogout ao tocar nos botões', (tester) async {
      _disableAnimations(tester);
      var retried = false;
      var loggedOut = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: FoodProfileErrorScreen(
            error: ApiException.serviceUnavailable(),
            onRetry: () => retried = true,
            onLogout: () => loggedOut = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('food-profile-retry')));
      expect(retried, isTrue);

      await tester.tap(find.byKey(const Key('food-profile-logout')));
      expect(loggedOut, isTrue);
    });
  });

  group('AuthGate — recuperação de erro ao verificar perfil alimentar', () {
    testWidgets('usuário não fica travado: "Sair da conta" limpa a sessão e volta ao login', (tester) async {
      _disableAnimations(tester);
      final storage = _FakeStorage(_makeConsumerJwt());
      final api = ApiClient(
        baseUrl: 'http://api.test',
        httpClient: MockClient((_) async => throw const SocketException('Connection refused')),
      );
      final session = SessionController(apiClient: api, storage: storage);
      await session.restoreSession();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<ApiClient>.value(value: api),
            Provider<RecentChecksStorage>(create: (_) => RecentChecksStorage()),
            Provider<ExternalLinkLauncher>(create: (_) => ExternalLinkLauncher()),
            ChangeNotifierProvider<SessionController>.value(value: session),
          ],
          child: MaterialApp(theme: AppTheme.dark, home: const AuthGate()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FoodProfileErrorScreen), findsOneWidget);
      expect(find.text(ApiException.serviceUnavailableMessage), findsOneWidget);

      await tester.tap(find.byKey(const Key('food-profile-logout')));
      await tester.pumpAndSettle();

      expect(session.isAuthenticated, isFalse);
      expect(storage.token, isNull);
      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('"Tentar novamente" reconsulta o perfil e avança quando a API volta', (tester) async {
      _disableAnimations(tester);
      var shouldFail = true;
      final storage = _FakeStorage(_makeConsumerJwt());
      final api = ApiClient(
        baseUrl: 'http://api.test',
        httpClient: MockClient((_) async {
          if (shouldFail) throw const SocketException('Connection refused');
          return http.Response(jsonEncode({'error': 'Perfil alimentar não encontrado.'}), 400);
        }),
      );
      final session = SessionController(apiClient: api, storage: storage);
      await session.restoreSession();

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<ApiClient>.value(value: api),
            Provider<RecentChecksStorage>(create: (_) => RecentChecksStorage()),
            Provider<ExternalLinkLauncher>(create: (_) => ExternalLinkLauncher()),
            ChangeNotifierProvider<SessionController>.value(value: session),
          ],
          child: MaterialApp(theme: AppTheme.dark, home: const AuthGate()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FoodProfileErrorScreen), findsOneWidget);

      shouldFail = false;
      await tester.tap(find.byKey(const Key('food-profile-retry')));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingProfileScreen), findsOneWidget);
    });
  });

  test('AppTheme.dark dá padding horizontal ao ElevatedButton para não cortar rótulos', () {
    final padding = AppTheme.dark.elevatedButtonTheme.style?.padding?.resolve({});
    final resolved = padding?.resolve(TextDirection.ltr);
    expect(resolved, isNotNull);
    expect(resolved!.left, greaterThanOrEqualTo(16));
    expect(resolved.right, greaterThanOrEqualTo(16));
  });
}
