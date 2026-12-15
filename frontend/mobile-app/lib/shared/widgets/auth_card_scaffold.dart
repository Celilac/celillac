import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'brand_backdrop.dart';

/// Moldura das telas de acesso secundárias: ramos da marca ao fundo, botão
/// voltar e card translúcido centralizado, no mesmo padrão do login/cadastro.
class AuthCardScaffold extends StatelessWidget {
  const AuthCardScaffold({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(backgroundColor: Colors.transparent),
      body: BrandBackdrop(
        scale: 1.35,
        opacity: 0.22,
        drift: true,
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) => Opacity(
                  opacity: t,
                  child: Transform.translate(
                    offset: Offset(0, (1 - t) * 24),
                    child: child,
                  ),
                ),
                child: _buildCard(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(28, 28, 28, 16),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: AutofillGroup(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}

/// Botão principal dourado. Desabilitado fica neutro, exceto durante o envio.
ButtonStyle authPrimaryButtonStyle({required bool isLoading}) {
  return ElevatedButton.styleFrom(
    backgroundColor: AppColors.brand,
    foregroundColor: AppColors.onBrand,
    disabledBackgroundColor: isLoading
        ? AppColors.brand.withValues(alpha: 0.7)
        : AppColors.border.withValues(alpha: 0.6),
    disabledForegroundColor: isLoading
        ? AppColors.onBrand
        : AppColors.textMutedLight,
  );
}

final authFocusedBorder = OutlineInputBorder(
  borderRadius: BorderRadius.circular(10),
  borderSide: const BorderSide(color: AppColors.brand, width: 2),
);

/// Campo com label flutuante, como no login/cadastro.
InputDecoration authInputDecoration(
  String label, {
  Widget? suffixIcon,
  String? errorText,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: AppColors.textMutedLight),
    floatingLabelStyle: const TextStyle(color: AppColors.brandLight),
    suffixIcon: suffixIcon,
    errorText: errorText,
    errorStyle: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12.5),
    focusedBorder: authFocusedBorder,
  );
}
