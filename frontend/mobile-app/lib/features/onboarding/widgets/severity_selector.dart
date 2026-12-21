import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models/enums.dart';
import '../../../core/theme/app_colors.dart';
import '../allergen_catalog.dart';

class SeveritySelector extends StatelessWidget {
  const SeveritySelector({
    super.key,
    required this.selected,
    required this.onSelect,
    this.selectedType,
    this.onTypeSelected,
    this.adjustmentNotice,
  });

  final SeverityLevel? selected;
  final ValueChanged<SeverityLevel> onSelect;
  final RestrictionType? selectedType;
  final ValueChanged<RestrictionType>? onTypeSelected;
  final String? adjustmentNotice;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final animDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 160);
    final selectedStyle = selected != null ? severityStyles[selected!]! : null;
    final description =
        selected != null ? severityDescriptions[selected!] : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Gravidade',
                style: TextStyle(
                  color: AppColors.textMutedLight,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.3,
                ),
              ),
              if (selected == null) ...[
                const SizedBox(width: 8),
                const Text(
                  '• Escolha uma opção',
                  style: TextStyle(
                    color: AppColors.brandLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: onboardingSeverities.map((severity) {
              final style = severityStyles[severity]!;
              final isActive = selected == severity;
              final desc = severityDescriptions[severity] ?? '';
              return Semantics(
                button: true,
                selected: isActive,
                label: '${severity.label}. $desc',
                excludeSemantics: true,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: Key('severity-chip-${severity.wireValue}'),
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(severity);
                    },
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 44,
                        minWidth: 44,
                      ),
                      child: AnimatedContainer(
                        duration: animDuration,
                        padding: const EdgeInsets.symmetric(
                          vertical: 10,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isActive
                                ? style.fillColor
                                : style.borderColor.withValues(alpha: 0.65),
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          color: isActive
                              ? style.fillColor
                              : Colors.white.withValues(alpha: 0.03),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              style.icon,
                              size: 16,
                              color: isActive
                                  ? style.onFillColor
                                  : style.borderColor,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              severity.label,
                              style: TextStyle(
                                color: isActive
                                    ? style.onFillColor
                                    : AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          if (description != null && selectedStyle != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: selectedStyle.borderColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: selectedStyle.borderColor.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    selectedStyle.icon,
                    size: 16,
                    color: selectedStyle.borderColor,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      description,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.brand.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.brand.withValues(alpha: 0.35),
                ),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.touch_app_outlined,
                    size: 16,
                    color: AppColors.brandLight,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Toque no nível de gravidade para definir como o CeLiLac avalia ingredientes e traços.',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12.5,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (selectedType != null && onTypeSelected != null) ...[
            const SizedBox(height: 14),
            const Text(
              'Tipo de condição',
              style: TextStyle(
                color: AppColors.textMutedLight,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: onboardingRestrictionTypes.map((type) {
                  final isActive = selectedType == type;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Semantics(
                      button: true,
                      selected: isActive,
                      label: 'Tipo: ${type.label}',
                      excludeSemantics: true,
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          key: Key('restriction-type-chip-${type.wireValue}'),
                          borderRadius: BorderRadius.circular(10),
                          onTap: () {
                            HapticFeedback.selectionClick();
                            onTypeSelected!(type);
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: 44,
                              minWidth: 44,
                            ),
                            child: AnimatedContainer(
                              duration: animDuration,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.brand.withValues(alpha: 0.2)
                                    : Colors.white.withValues(alpha: 0.04),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: isActive
                                      ? AppColors.brand
                                      : Colors.white.withValues(alpha: 0.14),
                                  width: isActive ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isActive) ...[
                                    const Icon(
                                      Icons.check,
                                      size: 15,
                                      color: AppColors.brandLight,
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                  Text(
                                    type.label,
                                    style: TextStyle(
                                      color: isActive
                                          ? AppColors.brandLight
                                          : AppColors.textPrimary,
                                      fontSize: 13,
                                      fontWeight: isActive
                                          ? FontWeight.w600
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
          if (adjustmentNotice != null) ...[
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 15,
                    color: AppColors.brandLight,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      adjustmentNotice!,
                      style: const TextStyle(
                        color: AppColors.brandLight,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
