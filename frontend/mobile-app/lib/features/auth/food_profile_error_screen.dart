import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../api/api_exception.dart';
import '../../core/theme/app_colors.dart';
import '../../shared/widgets/auth_card_scaffold.dart';
import '../../shared/widgets/brand_backdrop.dart';
import '../../shared/widgets/brand_logo.dart';

/// Tela exibida quando a sessão está autenticada, mas a consulta inicial do
/// perfil alimentar falha. Oferece "Tentar novamente" e "Sair da conta" para
/// que o usuário nunca fique travado em uma sessão sem saída.
class FoodProfileErrorScreen extends StatelessWidget {
  const FoodProfileErrorScreen({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onLogout,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onLogout;

  static String resolveMessage(Object error) {
    if (error is ApiException) {
      if (error.isServiceUnavailable) {
        return ApiException.serviceUnavailableMessage;
      }
      if (error.isUnauthorized) {
        return 'Sua sessão expirou ou é inválida. Entre novamente para continuar.';
      }
    }
    return 'Verifique sua conexão e tente novamente.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BrandBackdrop(
        scale: 1.35,
        opacity: 0.22,
        drift: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
                    decoration: BoxDecoration(
                      color: AppColors.surface.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Center(child: BrandLogo(size: 88)),
                        const SizedBox(height: 8),
                        const Text(
                          'Não foi possível verificar seu perfil alimentar.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          resolveMessage(error),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textMutedLight,
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          key: const Key('food-profile-retry'),
                          style: authPrimaryButtonStyle(isLoading: false),
                          onPressed: onRetry,
                          child: const Text('Tentar novamente'),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          key: const Key('food-profile-logout'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.textPrimary,
                            side: const BorderSide(
                              color: AppColors.textMutedLight,
                            ),
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onPressed: onLogout,
                          child: const Text('Sair da conta'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
