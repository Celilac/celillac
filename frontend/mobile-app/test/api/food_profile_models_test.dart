import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/api/models/enums.dart';
import 'package:mobile_app/api/models/food_profile_models.dart';

void main() {
  group('Restriction model', () {
    test('serializa type e notes preenchidos no payload JSON', () {
      const restriction = Restriction(
        allergen: AllergenType.other,
        severity: SeverityLevel.high,
        type: RestrictionType.medicalRestriction,
        notes: '  Corante tartrazina  ',
      );

      expect(restriction.toJson(), {
        'allergen': 'OTHER',
        'severity': 'HIGH',
        'type': 'MEDICAL_RESTRICTION',
        'notes': 'Corante tartrazina',
      });
    });

    test('omite notes quando vazio ou apenas espaços', () {
      const restriction = Restriction(
        allergen: AllergenType.gluten,
        severity: SeverityLevel.fatal,
        type: RestrictionType.medicalRestriction,
        notes: '   ',
      );

      final json = restriction.toJson();
      expect(json['type'], 'MEDICAL_RESTRICTION');
      expect(json.containsKey('notes'), isFalse);
    });

    test('desserializa type e notes com fallback seguro para payloads legados', () {
      final legacy = Restriction.fromJson({
        'id': 'r1',
        'allergen': 'GLUTEN',
        'severity': 'FATAL',
      });
      expect(legacy.type, RestrictionType.allergy);
      expect(legacy.notes, isNull);

      final modern = Restriction.fromJson({
        'id': 'r2',
        'allergen': 'LACTOSE',
        'severity': 'LOW',
        'type': 'INTOLERANCE',
        'notes': 'Leite de vaca',
      });
      expect(modern.type, RestrictionType.intolerance);
      expect(modern.notes, 'Leite de vaca');
    });
  });
}
