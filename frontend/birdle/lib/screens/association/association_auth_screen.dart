import 'package:material_ui/material_ui.dart';

import '../../app/app_theme.dart';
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

/// Association login and registration screen.
///
/// Associations must complete standard authentication before accessing their
/// future dashboard.
class AssociationAuthScreen extends StatefulWidget {
  const AssociationAuthScreen({
    super.key,
    this.initialMode = AuthMode.register,
  });

  final AuthMode initialMode;

  @override
  State<AssociationAuthScreen> createState() => _AssociationAuthScreenState();
}

class _AssociationAuthScreenState extends State<AssociationAuthScreen> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  final _identifierController = TextEditingController();
  final _loginPasswordController = TextEditingController();

  final _associationNameController = TextEditingController();
  final _contactFirstNameController = TextEditingController();
  final _contactLastNameController = TextEditingController();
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
    _associationNameController.dispose();
    _contactFirstNameController.dispose();
    _contactLastNameController.dispose();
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
          role: UserRole.association,
          identifier: identifier,
          password: _loginPasswordController.text,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (_) => false,
        arguments: const RoleHomeArgs(role: UserRole.association),
      );
    } on AuthBackendNotReadyException catch (error) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.info;
        _statusTitle = AppStrings.backendNotReadyTitle;
        _statusMessage = error.userMessage;
      });
    } on AuthApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.error;
        _statusTitle = 'تعذّر تسجيل الدخول';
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

    setState(() => _isLoading = true);

    try {
      await AuthServiceScope.of(context).registerAssociation(
        AssociationRegistrationRequest(
          associationName: _associationNameController.text.trim(),
          contactFirstName: _contactFirstNameController.text.trim(),
          contactLastName: _contactLastNameController.text.trim(),
          phoneNumber: normalizedPhone,
          email: _emailController.text.trim(),
          password: _passwordController.text,
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.home,
        (_) => false,
        arguments: const RoleHomeArgs(role: UserRole.association),
      );
    } on AuthBackendNotReadyException catch (error) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.info;
        _statusTitle = AppStrings.backendNotReadyTitle;
        _statusMessage = error.userMessage;
      });
    } on AuthApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.error;
        _statusTitle = 'تعذّر تسجيل الجمعية';
        _statusMessage = error.userMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _statusTone = NoticeBannerTone.error;
        _statusTitle = 'تعذّر تسجيل الجمعية';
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
      title: AppStrings.associationAuthTitle,
      headerIcon: Icons.groups_outlined,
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
                ? AppStrings.associationLoginSubtitle
                : AppStrings.associationRegisterSubtitle,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          const AuthNoticeBanner(
            icon: Icons.admin_panel_settings_outlined,
            message: AppStrings.associationRequirementNote,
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
                  AuthTextField(
                    controller: _associationNameController,
                    label: AppStrings.associationName,
                    hintText: AppStrings.associationNameHint,
                    prefixIcon: Icons.apartment_rounded,
                    autofillHints: const [AutofillHints.organizationName],
                    validator: AppValidators.validateAssociationName,
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.pageTint,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: AppColors.softGreenBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.contact_page_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                AppStrings.contactPersonSection,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ResponsiveFieldPair(
                          first: AuthTextField(
                            controller: _contactFirstNameController,
                            label: AppStrings.contactFirstName,
                            hintText: AppStrings.firstNameHint,
                            autofillHints: const [AutofillHints.givenName],
                            validator: (value) => AppValidators.validateName(
                              value,
                              label: AppStrings.contactFirstName,
                            ),
                          ),
                          second: AuthTextField(
                            controller: _contactLastNameController,
                            label: AppStrings.contactLastName,
                            hintText: AppStrings.lastNameHint,
                            autofillHints: const [AutofillHints.familyName],
                            validator: (value) => AppValidators.validateName(
                              value,
                              label: AppStrings.contactLastName,
                            ),
                          ),
                        ),
                      ],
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
                    autocorrect: false,
                    validator: (value) =>
                        AppValidators.validateEmail(value, required: true),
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
                    icon: Icons.domain_add_rounded,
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
