import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models/enums.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/allergen_pictogram.dart';
import '../../../shared/widgets/auth_card_scaffold.dart';
import '../allergen_catalog.dart';
import 'severity_selector.dart';

class AllergenToggleTile extends StatelessWidget {
  const AllergenToggleTile({
    super.key,
    required this.allergen,
    required this.selectedSeverity,
    required this.onToggle,
    required this.onSeveritySelected,
    this.isSelected,
    this.isExpanded,
    this.onExpandToggle,
    this.selectedType,
    this.onTypeSelected,
    this.adjustmentNotice,
    this.notes,
    this.onNotesChanged,
    this.showNotesField = false,
  });

  final AllergenType allergen;
  final SeverityLevel? selectedSeverity;
  final VoidCallback onToggle;
  final ValueChanged<SeverityLevel> onSeveritySelected;

  /// Permite representar um alérgeno recém-ativado que ainda aguarda escolha de gravidade.
  final bool? isSelected;
  final bool? isExpanded;
  final VoidCallback? onExpandToggle;
  final RestrictionType? selectedType;
  final ValueChanged<RestrictionType>? onTypeSelected;
  final String? adjustmentNotice;
  final String? notes;
  final ValueChanged<String>? onNotesChanged;
  final bool showNotesField;

  @override
  Widget build(BuildContext context) {
    final effectiveSelected = isSelected ?? (selectedSeverity != null);
    final effectiveExpanded = isExpanded ?? effectiveSelected;
    final severityStyle =
        selectedSeverity != null ? severityStyles[selectedSeverity!]! : null;
    final accentColor = severityStyle?.borderColor ?? AppColors.brand;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final animDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 220);

    final semanticLabel = effectiveSelected
        ? selectedSeverity != null
            ? '${allergen.label}, selecionado, gravidade ${selectedSeverity!.label}.'
            : '${allergen.label}, selecionado, aguardando escolha de gravidade.'
        : '${allergen.label}, não selecionado. Toque para adicionar.';

    final expandedContent = effectiveSelected && effectiveExpanded
        ? Column(
            children: [
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.08),
              ),
              SeveritySelector(
                selected: selectedSeverity,
                onSelect: onSeveritySelected,
                selectedType: selectedType,
                onTypeSelected: onTypeSelected,
                adjustmentNotice: adjustmentNotice,
              ),
              if (showNotesField && onNotesChanged != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: TextFormField(
                    initialValue: notes ?? '',
                    maxLength: 500,
                    maxLines: 2,
                    onChanged: onNotesChanged,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                    ),
                    decoration: authInputDecoration(
                      'Especifique o alérgeno ou observações (opcional)',
                    ).copyWith(
                      hintText: 'Ex.: amendoim, corante tartrazina...',
                      counterStyle: const TextStyle(
                        color: AppColors.textMutedLight,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
            ],
          )
        : const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: effectiveSelected
            ? Color.alphaBlend(
                accentColor.withValues(alpha: 0.08),
                AppColors.surface.withValues(alpha: 0.94),
              )
            : AppColors.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: effectiveSelected
              ? accentColor.withValues(alpha: 0.72)
              : Colors.white.withValues(alpha: 0.10),
          width: effectiveSelected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  selected: effectiveSelected,
                  label: semanticLabel,
                  excludeSemantics: true,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        if (effectiveSelected && onExpandToggle != null) {
                          onExpandToggle!();
                        } else {
                          onToggle();
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: effectiveSelected
                                    ? accentColor.withValues(alpha: 0.16)
                                    : Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: effectiveSelected
                                      ? accentColor.withValues(alpha: 0.45)
                                      : Colors.white.withValues(alpha: 0.06),
                                ),
                              ),
                              alignment: Alignment.center,
                              child: AllergenPictogram(
                                allergen: allergen,
                                size: 24,
                                color: effectiveSelected
                                    ? (severityStyle != null
                                        ? accentColor
                                        : AppColors.brandLight)
                                    : AppColors.textMutedLight,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    allergen.label,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (effectiveSelected) ...[
                                    const SizedBox(height: 5),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        if (severityStyle != null &&
                                            selectedSeverity != null)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: severityStyle.fillColor,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  severityStyle.icon,
                                                  size: 12,
                                                  color:
                                                      severityStyle.onFillColor,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  selectedSeverity!.label,
                                                  style: TextStyle(
                                                    color: severityStyle
                                                        .onFillColor,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          )
                                        else
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.brand
                                                  .withValues(alpha: 0.22),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: AppColors.brand
                                                    .withValues(alpha: 0.6),
                                              ),
                                            ),
                                            child: const Text(
                                              'Escolha a gravidade',
                                              style: TextStyle(
                                                color: AppColors.brandLight,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        if (selectedType != null)
                                          Text(
                                            selectedType!.label,
                                            style: const TextStyle(
                                              color: AppColors.textMutedLight,
                                              fontSize: 12,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (effectiveSelected && onExpandToggle != null)
                              Icon(
                                effectiveExpanded
                                    ? Icons.expand_less
                                    : Icons.expand_more,
                                size: 22,
                                color: AppColors.textMutedLight,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Semantics(
                button: true,
                label: effectiveSelected
                    ? 'Remover ${allergen.label}'
                    : 'Adicionar ${allergen.label}',
                excludeSemantics: true,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onToggle();
                    },
                    child: SizedBox(
                      width: 52,
                      height: 56,
                      child: Center(
                        child: AnimatedContainer(
                          duration: reduceMotion
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: effectiveSelected
                                ? AppColors.brand
                                : Colors.transparent,
                            border: Border.all(
                              color: effectiveSelected
                                  ? AppColors.brand
                                  : AppColors.textMutedLight
                                      .withValues(alpha: 0.6),
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            effectiveSelected ? Icons.check : Icons.add,
                            size: 18,
                            color: effectiveSelected
                                ? AppColors.onBrand
                                : AppColors.textMutedLight,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (reduceMotion)
            expandedContent
          else
            AnimatedSize(
              duration: animDuration,
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: expandedContent,
            ),
        ],
      ),
    );
  }
}
