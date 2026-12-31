import 'package:material_ui/material_ui.dart';

import '../../app/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../models/auth_models.dart';
import '../../services/auth_api_service.dart';
import '../../widgets/algerian_phone_field.dart';
import '../../widgets/auth_notice_banner.dart';
import '../../widgets/auth_primary_button.dart';
import '../../widgets/auth_scaffold.dart';

/// Step 1 of the Help Seeker flow: enter Algerian phone number for SMS OTP.
///
/// Returning help seekers can jump straight to normal login via the footer link.
class HelpSeekerPhoneScreen extends StatefulWidget {
  const HelpSeekerPhoneScreen({super.key});

  @override
  State<HelpSeekerPhoneScreen> createState() => _HelpSeekerPhoneScreenState();
}

class _HelpSeekerPhoneScreenState extends State<HelpSeekerPhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  bool _isLoading = false;
  String? _statusTitle;
  String? _statusMessage;
  NoticeBannerTone _statusTone = NoticeBannerTone.info;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _statusTitle = null;
      _statusMessage = null;
    });

    if (!(_formKey.currentState?.validate() ?? false)) return;

    final normalizedPhone =
        AppValidators.normalizeAlgerianMobile(_phoneController.text);
    if (normalizedPhone == null) return;

    setState(() => _isLoading = true);

    try {
      await AuthServiceScope.of(context).sendHelpSeekerOtp(
        SendOtpRequest(phoneNumber: normalizedPhone),
      );
      if (!mounted) return;
      Navigator.of(context).pushNamed(
        AppRoutes.helpSeekerVerifyOtp,
        arguments: normalizedPhone,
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
        _statusTitle = 'تعذّر إرسال رمز التحقق';
        _statusMessage =
            'حدث خطأ غير متوقع. يرجى التحقق من اتصالك بالإنترنت والمحاولة مجدداً.';
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthScaffold(
      title: AppStrings.helpSeekerPhoneTitle,
      headerIcon: Icons.health_and_safety_outlined,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.sms_outlined,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              AppStrings.helpSeekerPhoneHeading,
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.helpSeekerPhoneSubtitle,
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            AlgerianPhoneField(
              controller: _phoneController,
              prominent: true,
              textInputAction: TextInputAction.done,
              helperText: AppStrings.phoneFormatHint,
              onFieldSubmitted: (_) {
                if (!_isLoading) _sendCode();
              },
            ),
            const SizedBox(height: 22),
            AuthPrimaryButton(
              label: AppStrings.sendVerificationCode,
              icon: Icons.sms_outlined,
              isLoading: _isLoading,
              onPressed: _sendCode,
            ),
            if (_statusMessage != null) ...[
              const SizedBox(height: 18),
              AuthNoticeBanner(
                title: _statusTitle,
                message: _statusMessage!,
                tone: _statusTone,
              ),
            ],
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.helpSeekerAuth,
                    arguments: const HelpSeekerAuthArgs(
                      initialMode: AuthMode.login,
                    ),
                  );
                },
                icon: const Icon(Icons.login_rounded, size: 18),
                label: const Text(AppStrings.alreadyHaveAccountLogin),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
