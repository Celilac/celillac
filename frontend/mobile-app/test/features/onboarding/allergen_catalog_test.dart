import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/api/models/enums.dart';
import 'package:mobile_app/features/onboarding/allergen_catalog.dart';

void main() {
  group('RN-CONSUMER-05 coerência de formulário', () {
    test('ALLERGY rejeita LOW e LIFESTYLE e aceita MEDIUM, HIGH e FATAL', () {
      expect(
        isSeverityAllowedForType(RestrictionType.allergy, SeverityLevel.low),
        isFalse,
      );
      expect(
        isSeverityAllowedForType(
          RestrictionType.allergy,
          SeverityLevel.lifestyle,
        ),
        isFalse,
      );
      expect(
        isSeverityAllowedForType(RestrictionType.allergy, SeverityLevel.medium),
        isTrue,
      );
      expect(
        isSeverityAllowedForType(RestrictionType.allergy, SeverityLevel.high),
        isTrue,
      );
      expect(
        isSeverityAllowedForType(RestrictionType.allergy, SeverityLevel.fatal),
        isTrue,
      );
    });

    test('resolveCompatibleType ajusta ALLERGY para tipo válido em LOW/LIFESTYLE', () {
      expect(
        resolveCompatibleType(
          currentType: RestrictionType.allergy,
          severity: SeverityLevel.low,
        ),
        RestrictionType.intolerance,
      );
      expect(
        resolveCompatibleType(
          currentType: RestrictionType.allergy,
          severity: SeverityLevel.lifestyle,
        ),
        RestrictionType.lifestyle,
      );
      expect(
        resolveCompatibleType(
          currentType: RestrictionType.allergy,
          severity: SeverityLevel.fatal,
        ),
        RestrictionType.allergy,
      );
    });

    test('resolveCompatibleSeverity eleva LOW/LIFESTYLE para MEDIUM ao mudar para ALLERGY', () {
      expect(
        resolveCompatibleSeverity(
          type: RestrictionType.allergy,
          currentSeverity: SeverityLevel.low,
        ),
        SeverityLevel.medium,
      );
      expect(
        resolveCompatibleSeverity(
          type: RestrictionType.allergy,
          currentSeverity: SeverityLevel.lifestyle,
        ),
        SeverityLevel.medium,
      );
      expect(
        resolveCompatibleSeverity(
          type: RestrictionType.allergy,
          currentSeverity: SeverityLevel.high,
        ),
        SeverityLevel.high,
      );
      expect(
        resolveCompatibleSeverity(
          type: RestrictionType.allergy,
          currentSeverity: null,
        ),
        isNull,
      );
    });

    test('todos os atalhos rápidos obedecem RN-CONSUMER-05', () {
      for (final preset in foodProfilePresets) {
        expect(
          isSeverityAllowedForType(preset.type, preset.severity),
          isTrue,
          reason: 'Preset ${preset.id} violou RN-CONSUMER-05',
        );
      }
    });

    test('todas as severidades possuem descrição clínica e estilo WCAG', () {
      for (final severity in onboardingSeverities) {
        expect(severityDescriptions[severity], isNotEmpty);
        expect(severityStyles[severity], isNotNull);
      }
    });
  });
}
