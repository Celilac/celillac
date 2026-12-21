import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/api/models/enums.dart';
import 'package:mobile_app/features/onboarding/allergen_catalog.dart';
import 'package:mobile_app/features/onboarding/widgets/severity_selector.dart';

void main() {
  testWidgets('exibe a descrição clínica da severidade selecionada', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SeveritySelector(
            selected: SeverityLevel.fatal,
            onSelect: (_) {},
          ),
        ),
      ),
    );

    expect(
      find.text(severityDescriptions[SeverityLevel.fatal]!),
      findsOneWidget,
    );
  });

  testWidgets('orienta a escolha quando nenhuma severidade está definida', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SeveritySelector(
            selected: null,
            onSelect: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('• Escolha uma opção'), findsOneWidget);
    expect(find.textContaining('Toque no nível de gravidade'), findsOneWidget);
  });

  testWidgets('alvos de toque de gravidade e condição têm altura >= 44pt', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: SeveritySelector(
              selected: SeverityLevel.high,
              selectedType: RestrictionType.allergy,
              onSelect: (_) {},
              onTypeSelected: (_) {},
              adjustmentNotice: 'Aviso de ajuste automático.',
            ),
          ),
        ),
      ),
    );

    expect(find.text('Aviso de ajuste automático.'), findsOneWidget);

    for (final severity in onboardingSeverities) {
      final chip = find.byKey(Key('severity-chip-${severity.wireValue}'));
      expect(chip, findsOneWidget);
      final size = tester.getSize(chip);
      expect(
        size.height,
        greaterThanOrEqualTo(44),
        reason: 'Chip ${severity.label} menor que 44pt',
      );
      expect(size.width, greaterThanOrEqualTo(44));
    }

    for (final type in onboardingRestrictionTypes) {
      final chip = find.byKey(Key('restriction-type-chip-${type.wireValue}'));
      expect(chip, findsOneWidget);
      final size = tester.getSize(chip);
      expect(
        size.height,
        greaterThanOrEqualTo(44),
        reason: 'Chip de condição ${type.label} menor que 44pt',
      );
      expect(size.width, greaterThanOrEqualTo(44));
    }
  });
}
