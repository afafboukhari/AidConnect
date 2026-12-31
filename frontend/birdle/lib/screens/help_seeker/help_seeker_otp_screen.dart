import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../models/auth_models.dart';
import '../../services/auth_api_service.dart';
import '../../widgets/auth_notice_banner.dart';
import '../../widgets/auth_primary_button.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/otp_code_field.dart';

/// Step 2 of the Help Seeker flow: verify the 4-digit SMS OTP code.
class HelpSeekerOtpScreen extends StatefulWidget {
  const HelpSeekerOtpScreen({
    super.key,
    required this.phoneNumber,
  });

  final String phoneNumber;

  @override
  State<HelpSeekerOtpScreen> createState() => _HelpSeekerOtpScreenState();
}

class _HelpSeekerOtpScreenState extends State<HelpSeekerOtpScreen> {
  static const int _otpLength = 4;
  static const int _resendCooldownSeconds = 60;

  String _code = '';
  String? _codeError;
  bool _isVerifying = false;
  bool _isResending = false;
  String? _statusTitle;
  String? _statusMessage;
  NoticeBannerTone _statusTone = NoticeBannerTone.info;

  int _secondsRemaining = _resendCooldownSeconds;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _secondsRemaining = _resendCooldownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_secondsRemaining <= 1) {
        timer.cancel();
        setState(() => _secondsRemaining = 0);
      } else {
        setState(() => _secondsRemaining -= 1);
      }
    });
  }

  Future<void> _verifyCode() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _statusTitle = null;
      _statusMessage = null;
    });

    final validationError = AppValidators.validateOtpCode(
      _code,
      length: _otpLength,
    );
    if (validationError != null) {
      setState(() => _codeError = validationError);
      return;
    }

    setState(() {
      _codeError = null;
      _isVerifying = true;
    });

    try {
      await AuthServiceScope.of(context).verifyHelpSeekerOtp(
        VerifyOtpRequest(
          phoneNumber: widget.phoneNumber,
          code: AppValidators.normalizeDigits(_code),
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.helpSeekerChoice,
        arguments: widget.phoneNumber,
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
        _statusTitle = 'تعذّر التحقق من الرمز';
        _statusMessage =
            'الرمز غير صحيح أو حدث خطأ في الاتصال. يرجى المحاولة مجدداً.';
      });
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _resendCode() async {
    if (_secondsRemaining > 0 || _isResending) return;

    setState(() {
      _isResending = true;
      _statusTitle = null;
      _statusMessage = null;
    });

    try {
      await AuthServiceScope.of(context).sendHelpSeekerOtp(
        SendOtpRequest(phoneNumber: widget.phoneNumber),
      );
      if (!mounted) return;
      _startResendTimer();
      setState(() {
        _statusTone = NoticeBannerTone.info;
        _statusTitle = null;
        _statusMessage = 'تم إرسال رمز تحقق جديد إلى رقم هاتفك.';
      });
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
        _statusTitle = 'تعذّر إعادة إرسال الرمز';
        _statusMessage =
            'حدث خطأ غير متوقع. يرجى المحاولة مجدداً بعد قليل.';
      });
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthScaffold(
      title: AppStrings.otpScreenTitle,
      headerIcon: Icons.mark_email_read_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.softGreenBorder),
              ),
              child: const Icon(
                Icons.pin_outlined,
                color: AppColors.primary,
                size: 30,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            AppStrings.otpHeading,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.otpSubtitlePrefix,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 6),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.softGreenBorder),
                ),
                child: Text(
                  widget.phoneNumber,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          OtpCodeField(
            length: _otpLength,
            errorText: _codeError,
            onChanged: (value) {
              setState(() {
                _code = value;
                if (_codeError != null) _codeError = null;
              });
            },
          ),
          const SizedBox(height: 24),
          AuthPrimaryButton(
            label: AppStrings.verifyCodeAction,
            icon: Icons.verified_outlined,
            isLoading: _isVerifying,
            onPressed: _verifyCode,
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
          Center(
            child: _secondsRemaining > 0
                ? Text(
                    '${AppStrings.resendCodeCountdownPrefix} $_secondsRemaining ${AppStrings.secondsUnit}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : TextButton.icon(
                    onPressed: _isResending ? null : _resendCode,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text(AppStrings.resendCode),
                  ),
          ),
          const SizedBox(height: 14),
          const AuthNoticeBanner(
            icon: Icons.info_outline_rounded,
            message: AppStrings.otpHintNote,
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: const Text(AppStrings.changePhoneNumber),
            ),
          ),
        ],
      ),
    );
  }
}
