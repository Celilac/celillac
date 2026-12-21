import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models/enums.dart';
import '../../../api/models/food_profile_models.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/allergen_pictogram.dart';
import '../../../shared/widgets/auth_card_scaffold.dart';
import '../../../shared/widgets/restriction_chip.dart';
import '../allergen_catalog.dart';
import 'allergen_toggle_tile.dart';

class _DraftRestriction {
  _DraftRestriction({
    required this.type,
    this.severity,
    this.notes = '',
  });

  RestrictionType type;
  SeverityLevel? severity;
  String notes;
  String? adjustmentNotice;
}

/// Editor unificado de perfil alimentar (usado no Onboarding e na Edição).
/// Mantém o CTA principal fixo no rodapé (sticky footer), orienta a regra
/// RN-CONSUMER-05 antes do submit e explicita a proteção contra traços.
class FoodProfileForm extends StatefulWidget {
  const FoodProfileForm({
    super.key,
    this.initialRestrictions = const [],
    this.initialAcceptsCrossContamination = false,
    this.header,
    this.showPresets = false,
    required this.submitLabel,
    this.isSubmitting = false,
    this.errorMessage,
    required this.onSubmit,
    this.onClearError,
  });

  final List<Restriction> initialRestrictions;
  final bool initialAcceptsCrossContamination;
  final Widget? header;
  final bool showPresets;
  final String submitLabel;
  final bool isSubmitting;
  final String? errorMessage;
  final Future<void> Function(
    List<Restriction> restrictions,
    bool acceptsCrossContamination,
  ) onSubmit;
  final VoidCallback? onClearError;

  @override
  State<FoodProfileForm> createState() => _FoodProfileFormState();
}

class _FoodProfileFormState extends State<FoodProfileForm> {
  final Map<AllergenType, _DraftRestriction> _drafts = {};
  final Set<AllergenType> _expanded = {};
  late bool _acceptsCrossContamination;

  @override
  void initState() {
    super.initState();
    _acceptsCrossContamination = widget.initialAcceptsCrossContamination;
    _hydrate(widget.initialRestrictions);
  }

  @override
  void didUpdateWidget(covariant FoodProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialRestrictions != widget.initialRestrictions &&
        _drafts.isEmpty &&
        widget.initialRestrictions.isNotEmpty) {
      _hydrate(widget.initialRestrictions);
      _acceptsCrossContamination = widget.initialAcceptsCrossContamination;
    }
  }

  void _hydrate(List<Restriction> restrictions) {
    for (final r in restrictions) {
      _drafts[r.allergen] = _DraftRestriction(
        type: r.type,
        severity: r.severity,
        notes: r.notes ?? '',
      );
    }
  }

  void _clearError() => widget.onClearError?.call();

  void _toggleAllergen(AllergenType allergen) {
    _clearError();
    setState(() {
      if (_drafts.containsKey(allergen)) {
        _drafts.remove(allergen);
        _expanded.remove(allergen);
      } else {
        // Sem default silencioso de severidade: evita que um celíaco salve
        // Glúten como Média (traços tolerados) por descuido.
        _drafts[allergen] = _DraftRestriction(
          type: defaultTypeForAllergen(allergen),
        );
        _expanded.add(allergen);
      }
    });
  }

  void _toggleExpand(AllergenType allergen) {
    setState(() {
      if (_expanded.contains(allergen)) {
        _expanded.remove(allergen);
      } else {
        _expanded.add(allergen);
      }
    });
  }

  void _setSeverity(AllergenType allergen, SeverityLevel severity) {
    _clearError();
    setState(() {
      final draft = _drafts.putIfAbsent(
        allergen,
        () => _DraftRestriction(type: defaultTypeForAllergen(allergen)),
      );
      final compatibleType = resolveCompatibleType(
        currentType: draft.type,
        severity: severity,
      );
      if (compatibleType != draft.type) {
        draft.type = compatibleType;
        draft.adjustmentNotice =
            'Alergias exigem gravidade Média ou superior — tipo ajustado para ${compatibleType.label}.';
      } else {
        draft.adjustmentNotice = null;
      }
      draft.severity = severity;
    });
  }

  void _setType(AllergenType allergen, RestrictionType type) {
    _clearError();
    setState(() {
      final draft = _drafts.putIfAbsent(
        allergen,
        () => _DraftRestriction(type: type),
      );
      final compatibleSeverity = resolveCompatibleSeverity(
        type: type,
        currentSeverity: draft.severity,
      );
      if (compatibleSeverity != draft.severity && compatibleSeverity != null) {
        draft.severity = compatibleSeverity;
        draft.adjustmentNotice =
            'Alergias exigem gravidade Média ou superior — gravidade ajustada para ${compatibleSeverity.label}.';
      } else {
        draft.adjustmentNotice = null;
      }
      draft.type = type;
    });
  }

  void _setNotes(AllergenType allergen, String value) {
    final draft = _drafts[allergen];
    if (draft != null) {
      draft.notes = value;
    }
  }

  bool _isPresetActive(FoodProfilePreset preset) {
    final draft = _drafts[preset.allergen];
    return draft != null &&
        draft.severity == preset.severity &&
        draft.type == preset.type;
  }

  void _togglePreset(FoodProfilePreset preset) {
    _clearError();
    HapticFeedback.selectionClick();
    setState(() {
      if (_isPresetActive(preset)) {
        _drafts.remove(preset.allergen);
        _expanded.remove(preset.allergen);
      } else {
        _drafts[preset.allergen] = _DraftRestriction(
          type: preset.type,
          severity: preset.severity,
        );
        _expanded.remove(preset.allergen);
      }
    });
  }

  List<AllergenType> get _pendingSeverityAllergens => _drafts.entries
      .where((entry) => entry.value.severity == null)
      .map((entry) => entry.key)
      .toList();

  List<Restriction> get _completedRestrictions => _drafts.entries
      .where((entry) => entry.value.severity != null)
      .map(
        (entry) => Restriction(
          allergen: entry.key,
          severity: entry.value.severity!,
          type: entry.value.type,
          notes: entry.value.notes.trim().isEmpty
              ? null
              : entry.value.notes.trim(),
        ),
      )
      .toList();

  bool get _canSubmit =>
      _completedRestrictions.isNotEmpty && _pendingSeverityAllergens.isEmpty;

  @override
  Widget build(BuildContext context) {
    final completed = _completedRestrictions;
    final pending = _pendingSeverityAllergens;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (widget.header != null) widget.header!,
              if (widget.showPresets) ...[
                _buildPresetsSection(),
                const SizedBox(height: 18),
              ],
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'ALÉRGENOS PRINCIPAIS',
                  style: TextStyle(
                    color: AppColors.textMutedLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              ...onboardingAllergens.map(_buildAllergenTile),
              const SizedBox(height: 6),
              const Padding(
                padding: EdgeInsets.only(bottom: 10),
                child: Text(
                  'OUTRA RESTRIÇÃO',
                  style: TextStyle(
                    color: AppColors.textMutedLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              _buildAllergenTile(AllergenType.other, showNotesField: true),
              const SizedBox(height: 8),
              _buildCrossContaminationCard(),
            ],
          ),
        ),
        _buildStickyFooter(completed: completed, pending: pending),
      ],
    );
  }

  Widget _buildPresetsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ATALHOS RÁPIDOS',
          style: TextStyle(
            color: AppColors.textMutedLight,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: foodProfilePresets.map((preset) {
            final active = _isPresetActive(preset);
            return Semantics(
              button: true,
              selected: active,
              label: '${preset.label}, ${preset.subtitle}',
              excludeSemantics: true,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: Key('preset-${preset.id}'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _togglePreset(preset),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.brand.withValues(alpha: 0.18)
                            : AppColors.surface.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: active
                              ? AppColors.brand
                              : Colors.white.withValues(alpha: 0.12),
                          width: active ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AllergenPictogram(
                            allergen: preset.allergen,
                            size: 18,
                            color: active
                                ? AppColors.brandLight
                                : AppColors.textMutedLight,
                          ),
                          const SizedBox(width: 8),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                preset.label,
                                style: TextStyle(
                                  color: active
                                      ? AppColors.brandLight
                                      : AppColors.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                preset.subtitle,
                                style: const TextStyle(
                                  color: AppColors.textMutedLight,
                                  fontSize: 11,
                                ),
                              ),
                            ],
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
      ],
    );
  }

  Widget _buildAllergenTile(
    AllergenType allergen, {
    bool showNotesField = false,
  }) {
    final draft = _drafts[allergen];
    return AllergenToggleTile(
      key: Key('allergen-tile-${allergen.wireValue}'),
      allergen: allergen,
      isSelected: draft != null,
      isExpanded: _expanded.contains(allergen),
      selectedSeverity: draft?.severity,
      selectedType: draft?.type,
      adjustmentNotice: draft?.adjustmentNotice,
      notes: draft?.notes,
      showNotesField: showNotesField,
      onToggle: () => _toggleAllergen(allergen),
      onExpandToggle: () => _toggleExpand(allergen),
      onSeveritySelected: (severity) => _setSeverity(allergen, severity),
      onTypeSelected: (type) => _setType(allergen, type),
      onNotesChanged: (value) => _setNotes(allergen, value),
    );
  }

  Widget _buildCrossContaminationCard() {
    final protected = !_acceptsCrossContamination;
    return Container(
      key: const Key('cross-contamination-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: protected
              ? AppColors.success.withValues(alpha: 0.40)
              : AppColors.severityMedium.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                protected
                    ? Icons.verified_user_outlined
                    : Icons.warning_amber_rounded,
                size: 20,
                color: protected
                    ? AppColors.success
                    : AppColors.severityMedium,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  protected
                      ? 'Proteção contra traços ativada'
                      : 'Tolerância a traços ativada',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            protected
                ? 'Por padrão, o CeLiLac sinaliza e bloqueia produtos com risco de contaminação cruzada conforme sua gravidade.'
                : 'Ative apenas se seu médico liberar o consumo de alimentos com traços. Restrições FATAIS continuam sempre bloqueadas.',
            style: const TextStyle(
              color: AppColors.textMutedLight,
              fontSize: 12.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 8),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              key: const Key('accepts-cross-contamination-switch'),
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(
                'Aceito traços / contaminação cruzada',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              value: _acceptsCrossContamination,
              activeThumbColor: AppColors.onBrand,
              activeTrackColor: AppColors.brand,
              onChanged: (value) {
                _clearError();
                HapticFeedback.selectionClick();
                setState(() => _acceptsCrossContamination = value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyFooter({
    required List<Restriction> completed,
    required List<AllergenType> pending,
  }) {
    final pendingNames = pending.map((a) => a.label).join(', ');
    final statusText = pending.isNotEmpty
        ? 'Defina a gravidade de: $pendingNames'
        : completed.isEmpty
            ? 'Selecione ao menos 1 restrição para continuar'
            : completed.length == 1
                ? '1 restrição configurada'
                : '${completed.length} restrições configuradas';

    return Container(
      key: const Key('food-profile-sticky-footer'),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.96),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.errorMessage != null) ...[
                Semantics(
                  liveRegion: true,
                  child: Container(
                    key: const Key('food-profile-error'),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 18,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.errorMessage!,
                            style: const TextStyle(
                              color: Color(0xFFFCA5A5),
                              fontSize: 13,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              Text(
                statusText,
                style: TextStyle(
                  color: pending.isNotEmpty
                      ? AppColors.brandLight
                      : AppColors.textMutedLight,
                  fontSize: 12.5,
                  fontWeight:
                      pending.isNotEmpty ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              if (completed.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: completed
                        .map(
                          (r) => RestrictionChip(
                            allergen: r.allergen,
                            severity: r.severity,
                            margin: const EdgeInsets.only(right: 8),
                          ),
                        )
                        .toList(),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              ElevatedButton(
                key: const Key('food-profile-submit'),
                style: authPrimaryButtonStyle(isLoading: widget.isSubmitting)
                    .copyWith(
                  minimumSize: const WidgetStatePropertyAll(Size.fromHeight(50)),
                ),
                onPressed: widget.isSubmitting || !_canSubmit
                    ? null
                    : () => widget.onSubmit(
                          completed,
                          _acceptsCrossContamination,
                        ),
                child: widget.isSubmitting
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.onBrand,
                            ),
                          ),
                          SizedBox(width: 10),
                          Text('Salvando…'),
                        ],
                      )
                    : Text(widget.submitLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
