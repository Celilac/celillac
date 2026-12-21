import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../api/api_client.dart';
import '../../api/models/food_profile_models.dart';
import '../../core/auth/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../onboarding/widgets/food_profile_form.dart';
import 'consumer_error_messages.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, this.initialProfile});

  final FoodProfile? initialProfile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  List<Restriction> _initialRestrictions = const [];
  bool _initialAcceptsCrossContamination = false;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _loadError;
  String? _saveError;

  @override
  void initState() {
    super.initState();
    if (widget.initialProfile != null) {
      _populateFromProfile(widget.initialProfile!);
    } else {
      _loadCurrentProfile();
    }
  }

  void _populateFromProfile(FoodProfile profile) {
    _initialRestrictions = List<Restriction>.from(profile.restrictions);
    _initialAcceptsCrossContamination = profile.acceptsCrossContamination;
  }

  Future<void> _loadCurrentProfile() async {
    final userId = context.read<SessionController>().user?.id;
    if (userId == null) return;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final apiClient = context.read<ApiClient>();
      final profile = await apiClient.getFoodProfile(userId);
      if (mounted) {
        setState(() {
          _populateFromProfile(profile);
        });
      }
    } catch (err) {
      if (mounted) {
        setState(() => _loadError = ConsumerErrorMessages.generic(err));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleSave(
    List<Restriction> restrictions,
    bool acceptsCrossContamination,
  ) async {
    if (_isSaving) return;
    final userId = context.read<SessionController>().user?.id;
    if (userId == null) return;

    setState(() {
      _isSaving = true;
      _saveError = null;
    });
    try {
      final apiClient = context.read<ApiClient>();
      final payload = FoodProfilePayload(
        userId: userId,
        restrictions: restrictions,
        acceptsCrossContamination: acceptsCrossContamination,
      );

      final updated = await apiClient.updateFoodProfile(userId, payload);
      if (!mounted) return;
      setState(() => _isSaving = false);

      if (updated.requiresHistoryRevalidation) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('⚠️ Revalidação Necessária'),
            content: const Text(
              'Seu perfil agora inclui restrições FATAIS. Verificações passadas foram invalidadas por segurança.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Entendido'),
              ),
            ],
          ),
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perfil alimentar atualizado com sucesso!'),
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (err) {
      if (mounted) {
        setState(() => _saveError = ConsumerErrorMessages.saveFoodProfile(err));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil Alimentar'),
      ),
      body: _isLoading
          ? const LoadingOverlay(message: 'Carregando perfil...')
          : _loadError != null
              ? SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                            color: AppColors.error,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _loadError!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 16),
                          OutlinedButton(
                            onPressed: _loadCurrentProfile,
                            child: const Text('Tentar novamente'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              : AbsorbPointer(
                  absorbing: _isSaving,
                  child: FoodProfileForm(
                    initialRestrictions: _initialRestrictions,
                    initialAcceptsCrossContamination:
                        _initialAcceptsCrossContamination,
                    header: const Padding(
                      padding: EdgeInsets.only(bottom: 14),
                      child: Text(
                        'Ajuste seus alérgenos, o tipo de condição e o nível de gravidade.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textMutedLight,
                          height: 1.4,
                        ),
                      ),
                    ),
                    showPresets: false,
                    submitLabel: 'Salvar Alterações',
                    isSubmitting: _isSaving,
                    errorMessage: _saveError,
                    onClearError: () {
                      if (_saveError != null) setState(() => _saveError = null);
                    },
                    onSubmit: _handleSave,
                  ),
                ),
    );
  }
}
