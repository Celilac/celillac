import 'package:material_ui/material_ui.dart';

import '../../../api/models/enums.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/allergen_pictogram.dart';
import 'severity_selector.dart';

class AllergenToggleTile extends StatelessWidget {
  const AllergenToggleTile({
    super.key,
    required this.allergen,
    required this.selectedSeverity,
    required this.onToggle,
    required this.onSeveritySelected,
  });

  final AllergenType allergen;
  final SeverityLevel? selectedSeverity;
  final VoidCallback onToggle;
  final ValueChanged<SeverityLevel> onSeveritySelected;

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedSeverity != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.brand.withValues(alpha: 0.10)
            : AppColors.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? AppColors.brand.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.08),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Semantics(
            button: true,
            selected: isSelected,
            label: allergen.label,
            excludeSemantics: true,
            child: InkWell(
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: AllergenPictogram(allergen: allergen, size: 26),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        allergen.label,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? AppColors.brand : Colors.transparent,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.brand
                              : AppColors.textMutedLight.withValues(alpha: 0.6),
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        isSelected ? Icons.check : Icons.add,
                        size: 18,
                        color: isSelected
                            ? AppColors.onBrand
                            : AppColors.textMutedLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (isSelected)
            SeveritySelector(selected: selectedSeverity, onSelect: onSeveritySelected),
        ],
      ),
    );
  }
}
