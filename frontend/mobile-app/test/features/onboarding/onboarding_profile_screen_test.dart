import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/api/api_client.dart';
import 'package:mobile_app/api/api_exception.dart';
import 'package:mobile_app/core/auth/session_controller.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/features/onboarding/onboarding_profile_screen.dart';
import 'package:provider/provider.dart';

import '../account/account_test_harness.dart';

class _FakeSession extends SessionController {
  @override
  SessionUser? get user => const SessionUser(id: 'user-1', role: 'CELIACO');
}

Future<void> _pumpOnboarding(
  WidgetTester tester, {
  required RecordingHttp http,
  VoidCallback? onComplete,
  VoidCallback? onLogout,
  Size viewport = const Size(430, 932),
}) async {
  tester.view.physicalSize = viewport;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: http.client(token: 'tok')),
        ChangeNotifierProvider<SessionController>(
          create: (_) => _FakeSession(),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.dark,
        home: OnboardingProfileScreen(
          onComplete: onComplete ?? () {},
          onLogout: onLogout,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('CTA Salvar e Começar fica visível acima da dobra no iPhone e inicia desabilitado', (
    tester,
  ) async {
    final http = RecordingHttp((_) async => jsonResponse({}, 200));
    await _pumpOnboarding(tester, http: http);

    final submitFinder = find.byKey(const Key('food-profile-submit'));
    expect(submitFinder, findsOneWidget);

    final rect = tester.getRect(submitFinder);
    expect(rect.bottom, lessThanOrEqualTo(932));
    expect(rect.top, greaterThan(0));

    final button = tester.widget<ElevatedButton>(submitFinder);
    expect(button.onPressed, isNull);
  });

  testWidgets('selecionar alérgeno manualmente exige escolha de gravidade antes de habilitar envio', (
    tester,
  ) async {
    final http = RecordingHttp((_) async => jsonResponse({}, 200));
    await _pumpOnboarding(tester, http: http);

    await tester.tap(find.text('Glúten'));
    await tester.pumpAndSettle();

    expect(find.text('Escolha a gravidade'), findsOneWidget);
    expect(
      tester.widget<ElevatedButton>(find.byKey(const Key('food-profile-submit'))).onPressed,
      isNull,
    );

    final fatalChip = find.byKey(const Key('severity-chip-FATAL'));
    await tester.ensureVisible(fatalChip);
    await tester.pumpAndSettle();
    await tester.tap(fatalChip);
    await tester.pumpAndSettle();

    expect(
      tester.widget<ElevatedButton>(find.byKey(const Key('food-profile-submit'))).onPressed,
      isNotNull,
    );
  });

  testWidgets('atalho Doença Celíaca configura Glúten FATAL (Restrição médica) e envia payload completo', (
    tester,
  ) async {
    var completed = false;
    final http = RecordingHttp((req) async {
      return jsonResponse({
        'id': 'fp-1',
        'userId': 'user-1',
        'isActive': true,
        'requiresHistoryRevalidation': true,
        'acceptsCrossContamination': false,
        'restrictions': [
          {
            'id': 'r1',
            'allergen': 'GLUTEN',
            'severity': 'FATAL',
            'type': 'MEDICAL_RESTRICTION',
          },
        ],
      }, 201);
    });

    await _pumpOnboarding(
      tester,
      http: http,
      onComplete: () => completed = true,
    );

    await tester.tap(find.byKey(const Key('preset-celiac')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('food-profile-submit')));
    await tester.pumpAndSettle();

    expect(find.text('⚠️ Atenção'), findsOneWidget);
    await tester.tap(find.text('Entendido'));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    expect(http.requests, hasLength(1));
    final body = jsonDecode(http.requests.single.body) as Map<String, dynamic>;
    expect(body['userId'], 'user-1');
    expect(body['acceptsCrossContamination'], isFalse);
    expect(body['restrictions'], [
      {
        'allergen': 'GLUTEN',
        'severity': 'FATAL',
        'type': 'MEDICAL_RESTRICTION',
      },
    ]);
  });

  testWidgets('RN-CONSUMER-05: Castanhas (ALLERGY) + Baixa ajusta tipo para INTOLERANCE no payload', (
    tester,
  ) async {
    var completed = false;
    final http = RecordingHttp((req) async {
      return jsonResponse({
        'id': 'fp-1',
        'userId': 'user-1',
        'isActive': true,
        'requiresHistoryRevalidation': false,
        'acceptsCrossContamination': false,
        'restrictions': [
          {
            'id': 'r1',
            'allergen': 'NUTS',
            'severity': 'LOW',
            'type': 'INTOLERANCE',
          },
        ],
      }, 201);
    });

    await _pumpOnboarding(
      tester,
      http: http,
      onComplete: () => completed = true,
      viewport: const Size(430, 1400),
    );

    await tester.tap(find.text('Castanhas'));
    await tester.pumpAndSettle();

    final lowChip = find.byKey(const Key('severity-chip-LOW'));
    await tester.ensureVisible(lowChip);
    await tester.pumpAndSettle();
    await tester.tap(lowChip);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('tipo ajustado para Intolerância'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('food-profile-submit')));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
    final body = jsonDecode(http.requests.single.body) as Map<String, dynamic>;
    expect(body['restrictions'], [
      {
        'allergen': 'NUTS',
        'severity': 'LOW',
        'type': 'INTOLERANCE',
      },
    ]);
  });

  testWidgets('erro 503/rede mostra banner inline com mensagem amigável de indisponibilidade', (
    tester,
  ) async {
    final http = RecordingHttp(
      (_) async => throw const SocketException('Connection refused'),
    );
    await _pumpOnboarding(tester, http: http);

    await tester.tap(find.byKey(const Key('preset-lactose')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('food-profile-submit')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('food-profile-error')), findsOneWidget);
    expect(
      find.text(ApiException.serviceUnavailableMessage),
      findsOneWidget,
    );
  });

  testWidgets('409 Conflict sincroniza o perfil chamando onComplete', (
    tester,
  ) async {
    var completed = false;
    final http = RecordingHttp(
      (_) async => jsonResponse({'error': 'Este usuário já possui um perfil.'}, 409),
    );
    await _pumpOnboarding(
      tester,
      http: http,
      onComplete: () => completed = true,
    );

    await tester.tap(find.byKey(const Key('preset-lactose')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('food-profile-submit')));
    await tester.pumpAndSettle();

    expect(completed, isTrue);
  });

  testWidgets('botão Sair pede confirmação e aciona onLogout', (tester) async {
    var loggedOut = false;
    final http = RecordingHttp((_) async => jsonResponse({}, 200));
    await _pumpOnboarding(
      tester,
      http: http,
      onLogout: () => loggedOut = true,
    );

    await tester.tap(find.byKey(const Key('onboarding-logout')));
    await tester.pumpAndSettle();
    expect(find.text('Sair da conta'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Sair'),
      ),
    );
    await tester.pumpAndSettle();

    expect(loggedOut, isTrue);
  });
}
