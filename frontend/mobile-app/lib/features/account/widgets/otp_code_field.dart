import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';

const otpLength = 6;

/// Campo de código OTP de 6 dígitos (apenas números). O valor nunca é logado
/// nem persistido; vive só no controller da tela.
class OtpCodeField extends StatelessWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    required this.enabled,
    this.hint = '000000',
    this.label,
    this.focusedBorder,
  });

  final TextEditingController controller;
  final bool enabled;
  final String hint;
  final String? label;
  final InputBorder? focusedBorder;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(otpLength),
      ],
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textMutedLight),
        floatingLabelStyle: const TextStyle(color: AppColors.brandLight),
        hintText: hint,
        counterText: '',
        focusedBorder: focusedBorder,
      ),
      style: const TextStyle(
        color: AppColors.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 6,
      ),
    );
  }
}
