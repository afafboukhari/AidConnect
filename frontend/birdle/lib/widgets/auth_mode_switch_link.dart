import 'package:material_ui/material_ui.dart';

import '../app/app_theme.dart';
import '../core/constants/app_strings.dart';
import '../models/auth_models.dart';

/// Footer link that switches between Login and Registration modes.
class AuthModeSwitchLink extends StatelessWidget {
  const AuthModeSwitchLink({
    super.key,
    required this.mode,
    required this.onSwitch,
  });

  final AuthMode mode;
  final ValueChanged<AuthMode> onSwitch;

  @override
  Widget build(BuildContext context) {
    final isLogin = mode == AuthMode.login;
    final prefix = isLogin
        ? AppStrings.noAccountPrefix
        : AppStrings.haveAccountPrefix;
    final actionLabel = isLogin ? AppStrings.register : AppStrings.login;
    final targetMode = isLogin ? AuthMode.register : AuthMode.login;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        Text(
          prefix,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: () => onSwitch(targetMode),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}
