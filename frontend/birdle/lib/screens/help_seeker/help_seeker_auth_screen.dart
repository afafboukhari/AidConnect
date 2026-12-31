import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../models/auth_models.dart';
import '../../models/navigation_models.dart';
import '../../services/auth_api_service.dart';
import '../../widgets/algerian_phone_field.dart';
import '../../widgets/auth_mode_switch_link.dart';
import '../../widgets/auth_mode_toggle.dart';
import '../../widgets/auth_notice_banner.dart';
import '../../widgets/auth_primary_button.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/responsive_field_pair.dart';
import '../../widgets/standard_login_form.dart';

/// Normal Help Seeker login and registration screen.
///
/// When [verifiedPhoneNumber] is provided (after SMS verification and choosing
/// "ليس الآن"), the phone field is displayed as read-only with a verified badge.
class HelpSeekerAuthScreen extends StatefulWidget {
  const HelpSeekerAuthScreen({
    super.key,
    this.initialMode = AuthMode.login,
    this.verifiedPhoneNumber,
  });

  final AuthMode initialMode;
  final String? verifiedPhoneNumber;

  @override
  State<HelpSeekerAuthScreen> createState() => _HelpSeekerAuthScreenState();
}

class _HelpSeekerAuthScreenState extends State<HelpSeekerAuthScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  final _identifierController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  late final TextEditingController _phoneController = TextEditingController(
    text: _formatLocalPhoneForField(widget.verifiedPhoneNumber),
  );
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late AuthMode _mode = widget.initialMode;
  bool _isLoading = false;
  String? _statusTitle;
  String? _statusMessage;
  NoticeBannerTone _statusTone = NoticeBannerTone.info;

  bool get _hasVerifiedPhone =>
      widget.verifiedPhoneNumber != null &&
      widget.verifiedPhoneNumber!.isNotEmpty;

  static String _formatLocalPhoneForField(String? normalized) {
    if (normalized == null || normalized.isEmpty) return '';
    if (normalized.startsWith('+213') && normalized.length == 13) {
      return '0${normalized.substring(4)}';
    }
    return normalized;
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _loginPasswordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _setMode(AuthMode mode) {
    if (_mode == mode) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _mode = mode;
      _statusTitle = null;
      _statusMessage = null;
    });
  }

  Future<void> _submitLogin() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _statusTitle = null;
      _statusMessage = null;
    });

    if (!(_loginFormKey.currentState?.validate() ?? false)) return;

    final rawIdentifier = _identifierController.text.trim();
    final identifier = rawIdentifier.contains('@')
        ? rawIdentifier
        : (AppValidators.normalizeAlgerianMobile(rawIdentifier) ??
            rawIdentifier);

    setState(() => _isLoading = true);

    try {
      await AuthServiceScope.of(context).login(
        LoginRequest(
          role: UserRole.helpSeeker,
          identifier: identifier,
          password: _loginPasswordController.text,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (_) => false,
        arguments: const RoleHomeArgs(role: UserRole.helpSeeker),
      );
    } on AuthBackendNotReadyException catch (error) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.info;
        _statusTitle = AppStrings.backendNotReadyTitle;
        _statusMessage = error.userMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.error;
        _statusTitle = 'تعذّر تسجيل الدخول';
        _statusMessage =
            'حدث خطأ غير متوقع أثناء محاولة تسجيل الدخول. يرجى المحاولة لاحقاً.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _submitRegister() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _statusTitle = null;
      _statusMessage = null;
    });

    if (!(_registerFormKey.currentState?.validate() ?? false)) return;

    final normalizedPhone = widget.verifiedPhoneNumber ??
        AppValidators.normalizeAlgerianMobile(_phoneController.text);
    if (normalizedPhone == null) return;

    final emailText = _emailController.text.trim();

    setState(() => _isLoading = true);

    try {
      await AuthServiceScope.of(context).registerHelpSeeker(
        HelpSeekerRegistrationRequest(
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          phoneNumber: normalizedPhone,
          email: emailText.isEmpty ? null : emailText,
          password: _passwordController.text,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (_) => false,
        arguments: const RoleHomeArgs(role: UserRole.helpSeeker),
      );
    } on AuthBackendNotReadyException catch (error) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.info;
        _statusTitle = AppStrings.backendNotReadyTitle;
        _statusMessage = error.userMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.error;
        _statusTitle = 'تعذّر إنشاء الحساب';
        _statusMessage =
            'حدث خطأ غير متوقع أثناء محاولة إنشاء الحساب. يرجى المحاولة لاحقاً.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLogin = _mode == AuthMode.login;

    return AuthScaffold(
      title: isLogin
          ? AppStrings.helpSeekerAuthTitle
          : (_hasVerifiedPhone
              ? AppStrings.helpSeekerCompleteRegistrationTitle
              : AppStrings.helpSeekerAuthTitle),
      headerIcon: Icons.health_and_safety_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isLogin
                ? AppStrings.login
                : (_hasVerifiedPhone
                    ? AppStrings.helpSeekerCompleteRegistrationTitle
                    : AppStrings.register),
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            isLogin
                ? AppStrings.helpSeekerLoginSubtitle
                : AppStrings.helpSeekerRegisterSubtitle,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          if (!_hasVerifiedPhone) ...[
            AuthModeToggle(mode: _mode, onChanged: _setMode),
            const SizedBox(height: 22),
          ],
          if (isLogin)
            StandardLoginForm(
              formKey: _loginFormKey,
              identifierController: _identifierController,
              passwordController: _loginPasswordController,
              isLoading: _isLoading,
              onSubmit: _submitLogin,
            )
          else
            Form(
              key: _registerFormKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ResponsiveFieldPair(
                    first: AuthTextField(
                      controller: _firstNameController,
                      label: AppStrings.firstName,
                      hintText: AppStrings.firstNameHint,
                      prefixIcon: Icons.badge_outlined,
                      autofillHints: const [AutofillHints.givenName],
                      validator: (value) => AppValidators.validateName(
                        value,
                        label: AppStrings.firstName,
                      ),
                    ),
                    second: AuthTextField(
                      controller: _lastNameController,
                      label: AppStrings.lastName,
                      hintText: AppStrings.lastNameHint,
                      prefixIcon: Icons.person_outline_rounded,
                      autofillHints: const [AutofillHints.familyName],
                      validator: (value) => AppValidators.validateName(
                        value,
                        label: AppStrings.lastName,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AlgerianPhoneField(
                    controller: _phoneController,
                    readOnly: _hasVerifiedPhone,
                    verified: _hasVerifiedPhone,
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _emailController,
                    label: AppStrings.email,
                    hintText: AppStrings.emailHint,
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    forceLtrInput: true,
                    isOptional: true,
                    autocorrect: false,
                    validator: (value) =>
                        AppValidators.validateEmail(value, required: false),
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _passwordController,
                    label: AppStrings.password,
                    hintText: AppStrings.passwordHint,
                    prefixIcon: Icons.lock_outline_rounded,
                    isPassword: true,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: (value) => AppValidators.validatePassword(value),
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _confirmPasswordController,
                    label: AppStrings.confirmPassword,
                    hintText: AppStrings.confirmPasswordHint,
                    prefixIcon: Icons.lock_reset_rounded,
                    isPassword: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: (value) => AppValidators.validateConfirmPassword(
                      value,
                      _passwordController.text,
                    ),
                    onFieldSubmitted: (_) {
                      if (!_isLoading) _submitRegister();
                    },
                  ),
                  const SizedBox(height: 24),
                  AuthPrimaryButton(
                    label: AppStrings.createAccount,
                    icon: Icons.person_add_alt_1_rounded,
                    isLoading: _isLoading,
                    onPressed: _submitRegister,
                  ),
                ],
              ),
            ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 18),
            AuthNoticeBanner(
              title: _statusTitle,
              message: _statusMessage!,
              tone: _statusTone,
            ),
          ],
          const SizedBox(height: 18),
          AuthModeSwitchLink(mode: _mode, onSwitch: _setMode),
        ],
      ),
    );
  }
}
