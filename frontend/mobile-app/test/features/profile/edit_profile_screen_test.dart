import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/api/api_client.dart';
import 'package:mobile_app/api/models/enums.dart';
import 'package:mobile_app/api/models/food_profile_models.dart';
import 'package:mobile_app/core/auth/session_controller.dart';
import 'package:mobile_app/core/theme/app_theme.dart';
import 'package:mobile_app/features/profile/edit_profile_screen.dart';
import 'package:provider/provider.dart';

import '../account/account_test_harness.dart';

class _FakeSession extends SessionController {
  @override
  SessionUser? get user => const SessionUser(id: 'u1', role: 'CELIACO');
}

Future<void> _pumpEdit(
  WidgetTester tester, {
  required RecordingHttp http,
  FoodProfile? initialProfile,
}) async {
  tester.view.physicalSize = const Size(430, 1400);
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
        home: EditProfileScreen(initialProfile: initialProfile),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('preserva type, notes e acceptsCrossContamination ao salvar via PUT', (
    tester,
  ) async {
    final http = RecordingHttp((req) async {
      return jsonResponse({
        'id': 'fp-1',
        'userId': 'u1',
        'isActive': true,
        'requiresHistoryRevalidation': false,
        'acceptsCrossContamination': true,
        'restrictions': [
          {
            'id': 'r1',
            'allergen': 'OTHER',
            'severity': 'MEDIUM',
            'type': 'INTOLERANCE',
            'notes': 'Corante',
          },
        ],
      }, 200);
    });

    const initial = FoodProfile(
      id: 'fp-1',
      userId: 'u1',
      isActive: true,
      requiresHistoryRevalidation: false,
      acceptsCrossContamination: true,
      restrictions: [
        Restriction(
          id: 'r1',
          allergen: AllergenType.other,
          severity: SeverityLevel.medium,
          type: RestrictionType.intolerance,
          notes: 'Corante',
        ),
      ],
    );

    await _pumpEdit(tester, http: http, initialProfile: initial);

    await tester.tap(find.byKey(const Key('food-profile-submit')));
    await tester.pumpAndSettle();

    expect(http.requests, hasLength(1));
    expect(http.requests.single.method, 'PUT');
    final body = jsonDecode(http.requests.single.body) as Map<String, dynamic>;
    expect(body['acceptsCrossContamination'], isTrue);
    expect(body['restrictions'], [
      {
        'allergen': 'OTHER',
        'severity': 'MEDIUM',
        'type': 'INTOLERANCE',
        'notes': 'Corante',
      },
    ]);
  });

  testWidgets('exibe estado de erro com Tentar novamente quando carga inicial falha', (
    tester,
  ) async {
    final http = RecordingHttp(
      (_) async => throw const SocketException('Connection refused'),
    );
    await _pumpEdit(tester, http: http);

    expect(find.text('Tentar novamente'), findsOneWidget);
    expect(find.byKey(const Key('food-profile-submit')), findsNothing);
  });
}
