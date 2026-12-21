import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../api/api_client.dart';
import '../../api/api_exception.dart';
import '../../api/models/food_profile_models.dart';
import '../../core/auth/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/brand_backdrop.dart';
import '../../shared/widgets/brand_logo.dart';
import '../profile/consumer_error_messages.dart';
import 'widgets/food_profile_form.dart';

class OnboardingProfileScreen extends StatefulWidget {
  const OnboardingProfileScreen({
    super.key,
    required this.onComplete,
    this.onLogout,
  });

  final VoidCallback onComplete;
  final VoidCallback? onLogout;

  @override
  State<OnboardingProfileScreen> createState() =>
      _OnboardingProfileScreenState();
}

class _OnboardingProfileScreenState extends State<OnboardingProfileScreen> {
  bool _isSubmitting = false;
  String? _error;

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _handleSave(
    List<Restriction> restrictions,
    bool acceptsCrossContamination,
  ) async {
    if (_isSubmitting) return;
    final session = context.read<SessionController>();
    final userId = session.user?.id;
    if (userId == null) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });
    try {
      final apiClient = context.read<ApiClient>();
      final profile = await apiClient.createFoodProfile(
        FoodProfilePayload(
          userId: userId,
          restrictions: restrictions,
          acceptsCrossContamination: acceptsCrossContamination,
        ),
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (profile.requiresHistoryRevalidation) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('⚠️ Atenção'),
            content: const Text(
              'Seu perfil contém restrições FATAIS. Verificações anteriores de produtos devem ser refeitas.',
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
      if (mounted) widget.onComplete();
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.isConflict) {
        // Perfil já existe no backend (ex.: criado em outro dispositivo): sincroniza o gate.
        widget.onComplete();
        return;
      }
      setState(() => _error = ConsumerErrorMessages.saveFoodProfile(e));
    } catch (err) {
      if (mounted) {
        setState(() => _error = ConsumerErrorMessages.saveFoodProfile(err));
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _confirmLogout() async {
    final onLogout = widget.onLogout;
    if (onLogout == null || _isSubmitting) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta'),
        content: const Text(
          'Deseja encerrar a sessão e entrar com outra conta?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'Sair',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      onLogout();
    }
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.brand.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.brand.withValues(alpha: 0.4),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: 14,
                  color: AppColors.brandLight,
                ),
                SizedBox(width: 6),
                Text(
                  'Passo 2 de 2',
                  style: TextStyle(
                    color: AppColors.brandLight,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          if (widget.onLogout != null)
            TextButton.icon(
              key: const Key('onboarding-logout'),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
                foregroundColor: AppColors.textMutedLight,
              ),
              onPressed: _isSubmitting ? null : _confirmLogout,
              icon: const Icon(Icons.logout, size: 18),
              label: const Text(
                'Sair',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 18),
      child: Column(
        children: [
          Center(child: BrandLogo(size: 44)),
          Text(
            'Seu Perfil Alimentar',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Escolha o que evitar e o nível de risco.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textMutedLight,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BrandBackdrop(
        scale: 1.35,
        opacity: 0.11,
        drift: false,
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [0.0, 0.35, 1.0],
                      colors: [
                        AppColors.background.withValues(alpha: 0.78),
                        AppColors.background.withValues(alpha: 0.25),
                        AppColors.background.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  _buildTopBar(),
                  Expanded(
                    child: AbsorbPointer(
                      absorbing: _isSubmitting,
                      child: FoodProfileForm(
                        header: _buildHeader(),
                        showPresets: true,
                        submitLabel: 'Salvar e Começar',
                        isSubmitting: _isSubmitting,
                        errorMessage: _error,
                        onClearError: _clearError,
                        onSubmit: _handleSave,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
