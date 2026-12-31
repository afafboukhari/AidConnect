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

/// Volunteer login and registration screen.
///
/// Volunteers must complete standard authentication; no anonymous bypass is
/// provided on this screen.
class VolunteerAuthScreen extends StatefulWidget {
  const VolunteerAuthScreen({
    super.key,
    this.initialMode = AuthMode.register,
  });

  final AuthMode initialMode;

  @override
  State<VolunteerAuthScreen> createState() => _VolunteerAuthScreenState();
}

class _VolunteerAuthScreenState extends State<VolunteerAuthScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  final _identifierController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late AuthMode _mode = widget.initialMode;
  bool _isLoading = false;
  String? _statusTitle;
  String? _statusMessage;
  NoticeBannerTone _statusTone = NoticeBannerTone.info;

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
          role: UserRole.volunteer,
          identifier: identifier,
          password: _loginPasswordController.text,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (_) => false,
        arguments: const RoleHomeArgs(role: UserRole.volunteer),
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

    final normalizedPhone =
        AppValidators.normalizeAlgerianMobile(_phoneController.text);
    if (normalizedPhone == null) return;

    final emailText = _emailController.text.trim();

    setState(() => _isLoading = true);

    try {
      await AuthServiceScope.of(context).registerVolunteer(
        VolunteerRegistrationRequest(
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
        arguments: const RoleHomeArgs(role: UserRole.volunteer),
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
        _statusTitle = 'تعذّر إنشاء حساب المتطوع';
        _statusMessage =
            'حدث خطأ غير متوقع أثناء محاولة التسجيل. يرجى المحاولة لاحقاً.';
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
      title: AppStrings.volunteerAuthTitle,
      headerIcon: Icons.volunteer_activism_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isLogin ? AppStrings.login : AppStrings.register,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            isLogin
                ? AppStrings.volunteerLoginSubtitle
                : AppStrings.volunteerRegisterSubtitle,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          const AuthNoticeBanner(
            icon: Icons.verified_user_outlined,
            message: AppStrings.volunteerRequirementNote,
          ),
          const SizedBox(height: 20),
          AuthModeToggle(mode: _mode, onChanged: _setMode),
          const SizedBox(height: 22),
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
                  AlgerianPhoneField(controller: _phoneController),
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
                    icon: Icons.how_to_reg_rounded,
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
