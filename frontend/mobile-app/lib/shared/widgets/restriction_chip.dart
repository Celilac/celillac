import 'package:material_ui/material_ui.dart';

import '../../api/models/enums.dart';
import '../../core/theme/app_colors.dart';
import '../../features/onboarding/allergen_catalog.dart';
import 'allergen_pictogram.dart';

/// Pill de alérgeno + badge de severidade colorido com contraste WCAG AA.
/// Widget puramente de exibição — apenas allergen/severity, nada bruto do catálogo.
class RestrictionChip extends StatelessWidget {
  const RestrictionChip({
    super.key,
    required this.allergen,
    required this.severity,
    this.margin = const EdgeInsets.only(right: 8, bottom: 8),
  });

  final AllergenType allergen;
  final SeverityLevel severity;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final style = severityStyles[severity]!;
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: style.borderColor.withValues(alpha: 0.75)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AllergenPictogram(
            allergen: allergen,
            size: 18,
            color: AppColors.textPrimary,
          ),
          const SizedBox(width: 6),
          Text(
            allergen.label,
            style: const TextStyle(
              color: Color(0xFFE2E8F0),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: style.fillColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(style.icon, size: 12, color: style.onFillColor),
                const SizedBox(width: 3),
                Text(
                  severity.label,
                  style: TextStyle(
                    color: style.onFillColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
