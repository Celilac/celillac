import 'package:material_ui/material_ui.dart';

import '../../api/models/enums.dart';
import '../../core/theme/app_colors.dart';

/// Ordem de exibição dos alérgenos principais (com pictograma) no perfil alimentar.
const List<AllergenType> onboardingAllergens = [
  AllergenType.gluten,
  AllergenType.lactose,
  AllergenType.nuts,
  AllergenType.soy,
  AllergenType.eggs,
  AllergenType.shellfish,
  AllergenType.fish,
  AllergenType.sesame,
];

/// Ordem de exibição das severidades no seletor.
const List<SeverityLevel> onboardingSeverities = [
  SeverityLevel.lifestyle,
  SeverityLevel.low,
  SeverityLevel.medium,
  SeverityLevel.high,
  SeverityLevel.fatal,
];

/// Ordem de exibição dos tipos de condição no seletor.
const List<RestrictionType> onboardingRestrictionTypes = [
  RestrictionType.medicalRestriction,
  RestrictionType.allergy,
  RestrictionType.intolerance,
  RestrictionType.dietaryPreference,
  RestrictionType.lifestyle,
];

// Descreve o grau de risco/tolerância (severidade), não o diagnóstico.
// O tipo de condição (alergia, intolerância, restrição médica etc.) é
// informado separadamente pelo usuário e não deve ser inferido daqui.
const Map<SeverityLevel, String> severityDescriptions = {
  SeverityLevel.lifestyle: 'Preferência pessoal, sem risco médico',
  SeverityLevel.low: 'Risco leve — traços geralmente tolerados',
  SeverityLevel.medium: 'Risco moderado — traços geralmente tolerados',
  SeverityLevel.high: 'Risco alto ao ingerir o alérgeno',
  SeverityLevel.fatal: 'Risco crítico — zero tolerância, incluindo traços',
};

/// Tokens visuais de cada severidade com pares de contraste WCAG AA (≥ 4.5:1)
/// e ícone auxiliar para não depender apenas de cor.
class SeverityStyle {
  const SeverityStyle({
    required this.borderColor,
    required this.fillColor,
    required this.onFillColor,
    required this.icon,
  });

  final Color borderColor;
  final Color fillColor;
  final Color onFillColor;
  final IconData icon;
}

const Map<SeverityLevel, SeverityStyle> severityStyles = {
  SeverityLevel.lifestyle: SeverityStyle(
    borderColor: AppColors.severityLifestyle,
    fillColor: AppColors.severityLifestyleFill,
    onFillColor: Colors.white,
    icon: Icons.spa_outlined,
  ),
  SeverityLevel.low: SeverityStyle(
    borderColor: AppColors.severityLow,
    fillColor: AppColors.severityLow,
    onFillColor: AppColors.onBrand,
    icon: Icons.info_outline,
  ),
  SeverityLevel.medium: SeverityStyle(
    borderColor: AppColors.severityMedium,
    fillColor: AppColors.severityMedium,
    onFillColor: AppColors.onBrand,
    icon: Icons.warning_amber_rounded,
  ),
  SeverityLevel.high: SeverityStyle(
    borderColor: AppColors.severityHigh,
    fillColor: AppColors.severityHigh,
    onFillColor: AppColors.onBrand,
    icon: Icons.error_outline,
  ),
  SeverityLevel.fatal: SeverityStyle(
    borderColor: AppColors.severityFatal,
    fillColor: AppColors.severityFatalFill,
    onFillColor: Colors.white,
    icon: Icons.dangerous_outlined,
  ),
};

/// Atalho de 1 toque para perfis frequentes no onboarding.
class FoodProfilePreset {
  const FoodProfilePreset({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.allergen,
    required this.type,
    required this.severity,
  });

  final String id;
  final String label;
  final String subtitle;
  final AllergenType allergen;
  final RestrictionType type;
  final SeverityLevel severity;
}

const List<FoodProfilePreset> foodProfilePresets = [
  FoodProfilePreset(
    id: 'celiac',
    label: 'Doença Celíaca',
    subtitle: 'Glúten • FATAL',
    allergen: AllergenType.gluten,
    type: RestrictionType.medicalRestriction,
    severity: SeverityLevel.fatal,
  ),
  FoodProfilePreset(
    id: 'lactose',
    label: 'Intolerância à Lactose',
    subtitle: 'Lactose • Média',
    allergen: AllergenType.lactose,
    type: RestrictionType.intolerance,
    severity: SeverityLevel.medium,
  ),
  FoodProfilePreset(
    id: 'nuts',
    label: 'Alergia a Castanhas',
    subtitle: 'Castanhas • Alta',
    allergen: AllergenType.nuts,
    type: RestrictionType.allergy,
    severity: SeverityLevel.high,
  ),
];

/// Validação de coerência do formulário alinhada à RN-CONSUMER-05 (backend):
/// restrições do tipo ALLERGY exigem severidade mínima MEDIUM.
/// Não calcula risco alimentar de produtos (responsabilidade exclusiva do AllergenEngine).
bool isSeverityAllowedForType(RestrictionType type, SeverityLevel severity) {
  if (type != RestrictionType.allergy) return true;
  return severity != SeverityLevel.low && severity != SeverityLevel.lifestyle;
}

/// Resolve um [RestrictionType] compatível quando o usuário escolhe [severity].
RestrictionType resolveCompatibleType({
  required RestrictionType currentType,
  required SeverityLevel severity,
}) {
  if (isSeverityAllowedForType(currentType, severity)) return currentType;
  return severity == SeverityLevel.lifestyle
      ? RestrictionType.lifestyle
      : RestrictionType.intolerance;
}

/// Resolve uma [SeverityLevel] compatível quando o usuário muda para [type].
SeverityLevel? resolveCompatibleSeverity({
  required RestrictionType type,
  required SeverityLevel? currentSeverity,
}) {
  if (currentSeverity == null) return null;
  if (isSeverityAllowedForType(type, currentSeverity)) return currentSeverity;
  return SeverityLevel.medium;
}

/// Tipo inicial clinicamente coerente ao selecionar um alérgeno pela primeira vez.
RestrictionType defaultTypeForAllergen(AllergenType allergen) {
  switch (allergen) {
    case AllergenType.gluten:
      return RestrictionType.medicalRestriction;
    case AllergenType.lactose:
    case AllergenType.other:
      return RestrictionType.intolerance;
    case AllergenType.nuts:
    case AllergenType.soy:
    case AllergenType.eggs:
    case AllergenType.shellfish:
    case AllergenType.fish:
    case AllergenType.sesame:
      return RestrictionType.allergy;
  }
}
