import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'brand_backdrop.dart';
import 'brand_logo.dart';

/// Splash do Flutter exibida enquanto a sessão é restaurada. Continua a
/// abertura nativa: mesmo fundo, ramos e logo.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.message = 'Iniciando CeLiLac...'});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BrandBackdrop(
        scale: 1.35,
        opacity: 0.22,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandLogo(size: 96),
              const Text(
                'CeLiLac',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 24),
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                message,
                style: const TextStyle(
                  color: AppColors.textMutedLight,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
