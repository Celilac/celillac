import 'enums.dart';

class Restriction {
  const Restriction({
    this.id,
    required this.allergen,
    required this.severity,
    this.type = RestrictionType.allergy,
    this.notes,
  });

  factory Restriction.fromJson(Map<String, dynamic> json) => Restriction(
        id: json['id'] as String?,
        allergen: AllergenType.fromWire(json['allergen'] as String),
        severity: SeverityLevel.fromWire(json['severity'] as String),
        type: RestrictionType.fromWire(json['type'] as String?),
        notes: json['notes'] as String?,
      );

  final String? id;
  final AllergenType allergen;
  final SeverityLevel severity;
  final RestrictionType type;
  final String? notes;

  Map<String, dynamic> toJson() {
    final trimmedNotes = notes?.trim();
    return {
      'allergen': allergen.wireValue,
      'severity': severity.wireValue,
      'type': type.wireValue,
      if (trimmedNotes != null && trimmedNotes.isNotEmpty) 'notes': trimmedNotes,
    };
  }
}

class FoodProfile {
  const FoodProfile({
    required this.id,
    required this.userId,
    required this.isActive,
    required this.requiresHistoryRevalidation,
    required this.restrictions,
    required this.acceptsCrossContamination,
  });

  factory FoodProfile.fromJson(Map<String, dynamic> json) => FoodProfile(
        id: json['id'] as String,
        userId: json['userId'] as String,
        isActive: json['isActive'] as bool,
        requiresHistoryRevalidation: json['requiresHistoryRevalidation'] as bool,
        acceptsCrossContamination: json['acceptsCrossContamination'] as bool? ?? false,
        restrictions: (json['restrictions'] as List<dynamic>)
            .map((e) => Restriction.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final String id;
  final String userId;
  final bool isActive;
  final bool requiresHistoryRevalidation;
  final bool acceptsCrossContamination;
  final List<Restriction> restrictions;
}

class FoodProfilePayload {
  const FoodProfilePayload({
    required this.userId,
    required this.restrictions,
    required this.acceptsCrossContamination,
  });

  final String userId;
  final List<Restriction> restrictions;
  final bool acceptsCrossContamination;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'restrictions': restrictions.map((r) => r.toJson()).toList(),
        'acceptsCrossContamination': acceptsCrossContamination,
      };
}
