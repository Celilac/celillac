import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Checklist em tempo real da regra de senha forte (mesma regra de
/// `isStrongPassword`, apenas decomposta para dar feedback antes do envio).
class PasswordChecklist extends StatelessWidget {
  const PasswordChecklist({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final rules = <(String, bool)>[
      ('8+ caracteres', password.length >= 8),
      ('Maiúscula', RegExp(r'[A-Z]').hasMatch(password)),
      ('Minúscula', RegExp(r'[a-z]').hasMatch(password)),
      ('Número', RegExp(r'\d').hasMatch(password)),
      ('Símbolo', RegExp(r'[^A-Za-z\d]').hasMatch(password)),
    ];
    final met = rules.where((r) => r.$2).length;
    final started = password.isNotEmpty;

    return Semantics(
      container: true,
      label: 'Requisitos da senha: $met de ${rules.length} atendidos',
      child: Column(
        key: const Key('password-checklist'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: met / rules.length,
              minHeight: 4,
              backgroundColor: AppColors.border,
              color: met == rules.length ? AppColors.success : AppColors.brand,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final (label, ok) in rules)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      ok ? Icons.check_circle : Icons.circle_outlined,
                      size: 14,
                      color: ok
                          ? AppColors.success
                          : started
                          ? AppColors.textMutedLight
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: ok
                            ? AppColors.textPrimary
                            : AppColors.textMutedLight,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
