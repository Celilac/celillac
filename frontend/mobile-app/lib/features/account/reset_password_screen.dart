import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../api/api_client.dart';
import '../../api/models/account_models.dart';
import '../../core/theme/app_colors.dart';
import '../../core/validation/password_policy.dart';
import '../../shared/widgets/auth_card_scaffold.dart';
import '../../shared/widgets/brand_logo.dart';
import '../../shared/widgets/password_checklist.dart';
import 'account_error_messages.dart';
import 'widgets/otp_code_field.dart';
import 'widgets/busy_label.dart';
import 'widgets/status_message.dart';

/// "Redefinir senha" (rota pública): e-mail + código OTP + nova senha.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, this.initialEmail = ''});

  final String initialEmail;

  static const successMessage = 'Senha redefinida com sucesso! Entre com sua nova senha.';

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  late final TextEditingController _emailController;
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;
  bool _showConfirm = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail);
    for (final c in [_emailController, _codeController, _passwordController, _confirmController]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  String get _passwordError {
    final password = _passwordController.text;
    return password.isNotEmpty && !isStrongPassword(password) ? passwordPolicyHint : '';
  }

  String get _confirmError {
    final confirm = _confirmController.text;
    return confirm.isNotEmpty && confirm != _passwordController.text ? 'As senhas devem ser iguais.' : '';
  }

  bool get _canSubmit =>
      !_isLoading &&
      _emailController.text.trim().isNotEmpty &&
      _codeController.text.length == otpLength &&
      isStrongPassword(_passwordController.text) &&
      _passwordController.text == _confirmController.text;

  Future<void> _submit() async {
    final api = context.read<ApiClient>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      await api.confirmPasswordReset(
        ConfirmPasswordResetPayload(
          email: _emailController.text.trim().toLowerCase(),
          code: _codeController.text,
          newPassword: _passwordController.text,
        ),
      );
      if (!mounted) return;
      navigator.popUntil((route) => route.isFirst);
      messenger.showSnackBar(const SnackBar(content: Text(ResetPasswordScreen.successMessage)));
    } catch (err) {
      if (!mounted) return;
      setState(() => _errorMessage = AccountErrorMessages.passwordResetConfirm(err));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _visibilityToggle(bool visible, VoidCallback onTap) => IconButton(
    icon: Icon(
      visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
      color: AppColors.textMutedLight,
    ),
    tooltip: visible ? 'Ocultar senha' : 'Mostrar senha',
    onPressed: onTap,
  );

  @override
  Widget build(BuildContext context) {
    final passwordError = _passwordError;
    final confirmError = _confirmError;

    return AuthCardScaffold(
      children: [
        const Center(child: BrandLogo(size: 88)),
        const Text(
          'Redefinir senha',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Digite o código de 6 dígitos que você recebeu por e-mail e crie sua nova senha.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textMutedLight,
            fontSize: 14,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        TextField(
          key: const Key('reset-email'),
          controller: _emailController,
          enabled: !_isLoading,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.none,
          autofillHints: const [AutofillHints.email],
          autocorrect: false,
          enableSuggestions: false,
          decoration: authInputDecoration('E-mail'),
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 14),
        KeyedSubtree(
          key: const Key('reset-code'),
          child: OtpCodeField(
            controller: _codeController,
            enabled: !_isLoading,
            label: 'Código de 6 dígitos',
            focusedBorder: authFocusedBorder,
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('reset-password'),
          controller: _passwordController,
          enabled: !_isLoading,
          obscureText: !_showPassword,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          autocorrect: false,
          enableSuggestions: false,
          decoration: authInputDecoration(
            'Nova senha',
            suffixIcon: _visibilityToggle(
              _showPassword,
              () => setState(() => _showPassword = !_showPassword),
            ),
          ),
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 10),
        PasswordChecklist(password: _passwordController.text),
        if (passwordError.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            passwordError,
            key: const Key('password-strength-error'),
            style: const TextStyle(color: Color(0xFFFCA5A5), fontSize: 12.5),
          ),
        ],
        const SizedBox(height: 14),
        TextField(
          key: const Key('reset-confirm'),
          controller: _confirmController,
          enabled: !_isLoading,
          obscureText: !_showConfirm,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          autocorrect: false,
          enableSuggestions: false,
          onSubmitted: (_) {
            if (_canSubmit) _submit();
          },
          decoration: authInputDecoration(
            'Confirmar nova senha',
            errorText: confirmError.isEmpty ? null : confirmError,
            suffixIcon: _visibilityToggle(
              _showConfirm,
              () => setState(() => _showConfirm = !_showConfirm),
            ),
          ),
          style: const TextStyle(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 16),
        if (_errorMessage != null) ...[
          Semantics(
            liveRegion: true,
            child: StatusMessage(
              key: const Key('reset-error-message'),
              text: _errorMessage!,
              isError: true,
            ),
          ),
          const SizedBox(height: 16),
        ],
        ElevatedButton(
          style: authPrimaryButtonStyle(isLoading: _isLoading),
          onPressed: _canSubmit ? _submit : null,
          child: BusyLabel(
            label: 'Redefinir senha',
            busy: _isLoading,
            color: AppColors.onBrand,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
