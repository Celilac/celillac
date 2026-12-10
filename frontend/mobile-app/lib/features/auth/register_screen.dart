import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../api/models/auth_models.dart';
import '../../api/models/enums.dart';
import '../../api/api_exception.dart';
import '../../core/auth/session_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/validation/password_policy.dart';
import '../legal/privacy_screen.dart';
import '../legal/terms_screen.dart';
import '../../shared/widgets/brand_backdrop.dart';
import '../../shared/widgets/brand_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.onNavigateToLogin});

  final VoidCallback onNavigateToLogin;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isLoading = false;
  bool _showPassword = false;
  bool _showConfirm = false;
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  bool _consentAccepted = false;
  String? _error;
  final _termsTap = TapGestureRecognizer();
  final _privacyTap = TapGestureRecognizer();

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(() => setState(() {}));
    _confirmController.addListener(() => setState(() {}));
    _emailController.addListener(() => setState(() {}));
    _termsTap.onTap = () => _openLegal(const TermsScreen());
    _privacyTap.onTap = () => _openLegal(const PrivacyScreen());
  }

  void _openLegal(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  String get _passwordStrengthMessage {
    final password = _passwordController.text;
    if (password.isNotEmpty && !isStrongPassword(password)) {
      return passwordPolicyHint;
    }
    return '';
  }

  String get _confirmMessage {
    final confirm = _confirmController.text;
    if (confirm.isNotEmpty && _passwordController.text != confirm) {
      return 'As senhas devem ser iguais.';
    }
    return '';
  }

  bool get _isSubmitDisabled {
    return _isLoading ||
        !_consentAccepted ||
        _emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty ||
        _confirmController.text.trim().isEmpty ||
        _passwordStrengthMessage.isNotEmpty ||
        _confirmMessage.isNotEmpty;
  }

  Future<void> _handleRegister() async {
    if (_isLoading || !_consentAccepted) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'Preencha todos os campos.');
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'As senhas não coincidem.');
      return;
    }
    if (!isStrongPassword(password)) {
      setState(
        () => _error = 'Use uma senha forte com 8+ caracteres, letra maiúscula, minúscula, número e símbolo.',
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await context.read<SessionController>().register(
        RegisterPayload(
          email: email.toLowerCase(),
          password: password,
          role: UserRole.celiaco,
          termsAccepted: _consentAccepted,
        ),
      );
      // SessionController navega automaticamente após login bem-sucedido.
    } catch (err) {
      final msg = (err is ApiException && err.isServiceUnavailable)
          ? ApiException.serviceUnavailableMessage
          : err.toString().contains('já está em uso')
          ? 'Este e-mail já possui uma conta. Faça login.'
          : 'Não foi possível criar a conta. Tente novamente.';
      if (mounted) setState(() => _error = msg);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  InputDecoration _decoration(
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.brand, width: 2),
      ),
    );
  }

  Widget _visibilityToggle(bool visible, VoidCallback onPressed) {
    return IconButton(
      tooltip: visible ? 'Ocultar senha' : 'Mostrar senha',
      icon: Icon(
        visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
        color: AppColors.textMutedLight,
      ),
      onPressed: onPressed,
    );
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
    final confirmMessage = _confirmMessage;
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
              children: [
                const Center(child: BrandLogo(size: 88)),
                const Text(
                  'Criar conta',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sua jornada segura começa aqui',
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.textMutedLight,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _emailController,
                  enabled: !_isLoading,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.none,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => _clearError(),
                  onSubmitted: (_) => _passwordFocus.requestFocus(),
                  decoration: _decoration('E-mail'),
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  enabled: !_isLoading,
                  obscureText: !_showPassword,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => _clearError(),
                  onSubmitted: (_) => _confirmFocus.requestFocus(),
                  decoration: _decoration(
                    'Senha',
                    suffixIcon: _visibilityToggle(
                      _showPassword,
                      () => setState(() => _showPassword = !_showPassword),
                    ),
                  ),
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 10),
                _PasswordChecklist(password: _passwordController.text),
                const SizedBox(height: 14),
                TextField(
                  controller: _confirmController,
                  focusNode: _confirmFocus,
                  enabled: !_isLoading,
                  obscureText: !_showConfirm,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => _clearError(),
                  onSubmitted: (_) => FocusScope.of(context).unfocus(),
                  decoration: _decoration(
                    'Confirmar senha',
                    errorText: confirmMessage.isEmpty ? null : confirmMessage,
                    suffixIcon: _visibilityToggle(
                      _showConfirm,
                      () => setState(() => _showConfirm = !_showConfirm),
                    ),
                  ),
                  style: const TextStyle(color: AppColors.textPrimary),
                ),
                const SizedBox(height: 16),
                const _RoleBadge(),
                const SizedBox(height: 8),
                Material(
                  type: MaterialType.transparency,
                  child: CheckboxListTile(
                    key: const Key('register-consent'),
                    value: _consentAccepted,
                    onChanged: _isLoading
                        ? null
                        : (value) => setState(() {
                            _consentAccepted = value ?? false;
                            _error = null;
                          }),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    activeColor: AppColors.brand,
                    checkColor: AppColors.onBrand,
                    side: const BorderSide(
                      color: AppColors.textMutedLight,
                      width: 1.5,
                    ),
                    title: Text.rich(
                      TextSpan(
                        style: const TextStyle(
                          color: AppColors.textMutedLight,
                          fontSize: 12.5,
                          height: 1.45,
                        ),
                        children: [
                          const TextSpan(text: 'Li e concordo com os '),
                          TextSpan(
                            text: 'Termos de Uso',
                            recognizer: _termsTap,
                            style: _linkStyle,
                          ),
                          const TextSpan(text: ' e a '),
                          TextSpan(
                            text: 'Política de Privacidade',
                            recognizer: _privacyTap,
                            style: _linkStyle,
                          ),
                          const TextSpan(text: ', e dou meu '),
                          const TextSpan(
                            text: 'consentimento expresso (LGPD Art. 11)',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const TextSpan(
                            text: ' para o tratamento dos meus dados de saúde e restrições alimentares com a finalidade exclusiva de segurança alimentar.',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      key: const Key('register-error'),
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
                            _error!,
                            style: const TextStyle(
                              color: Color(0xFFFCA5A5),
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  key: const Key('register-submit'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: AppColors.onBrand,
                    disabledBackgroundColor: _isLoading
                        ? AppColors.brand.withValues(alpha: 0.7)
                        : AppColors.border.withValues(alpha: 0.6),
                    disabledForegroundColor: _isLoading
                        ? AppColors.onBrand
                        : AppColors.textMutedLight,
                  ),
                  onPressed: _isSubmitDisabled ? null : _handleRegister,
                  child: _isLoading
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
                            Text('Criando conta…'),
                          ],
                        )
                      : const Text('Cadastrar e Entrar'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('login-link'),
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  onPressed: _isLoading ? null : widget.onNavigateToLogin,
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        color: AppColors.textMutedLight,
                        fontSize: 14,
                      ),
                      children: [
                        TextSpan(text: 'Já tem conta? '),
                        TextSpan(
                          text: 'Fazer login',
                          style: TextStyle(
                            color: AppColors.brandLight,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

const _linkStyle = TextStyle(
  color: AppColors.brandLight,
  fontWeight: FontWeight.w600,
  decoration: TextDecoration.underline,
);

/// Indica o perfil com que a conta será criada (informativo).
class _RoleBadge extends StatelessWidget {
  const _RoleBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.brand.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.brand.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.verified_user_outlined,
            size: 18,
            color: AppColors.brandLight,
          ),
          const SizedBox(width: 8),
          RichText(
            text: const TextSpan(
              style: TextStyle(color: AppColors.textMutedLight, fontSize: 13),
              children: [
                TextSpan(text: 'Conta criada como '),
                TextSpan(
                  text: 'Consumidor',
                  style: TextStyle(
                    color: AppColors.brandLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Checklist em tempo real da regra de senha forte (mesma regra de
/// `isStrongPassword`, apenas decomposta para dar feedback antes do envio).
class _PasswordChecklist extends StatelessWidget {
  const _PasswordChecklist({required this.password});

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
