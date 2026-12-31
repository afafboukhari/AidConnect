import 'package:material_ui/material_ui.dart';

import '../../app/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_routes.dart';
import '../../models/auth_models.dart';
import '../../widgets/auth_scaffold.dart';
import '../../widgets/role_selection_card.dart';

/// Step 3 of the Help Seeker flow: shown after SMS phone verification.
///
/// Offers two clear paths:
/// 1. Send a help request now (`إرسال طلب مساعدة الآن`).
/// 2. Not now (`ليس الآن`) → complete normal registration with verified phone.
class HelpSeekerChoiceScreen extends StatelessWidget {
  const HelpSeekerChoiceScreen({
    super.key,
    required this.verifiedPhoneNumber,
  });

  final String verifiedPhoneNumber;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthScaffold(
      title: AppStrings.helpSeekerChoiceTitle,
      headerIcon: Icons.verified_user_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.softGreen,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.softGreenBorder),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppStrings.phoneVerifiedMessage,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          verifiedPhoneNumber,
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            AppStrings.helpSeekerChoiceHeading,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.helpSeekerChoiceSubtitle,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          RoleSelectionCard(
            icon: Icons.send_rounded,
            title: AppStrings.sendHelpRequestNow,
            description: AppStrings.sendHelpRequestNowDescription,
            highlighted: true,
            onTap: () {
              Navigator.of(context).pushNamed(
                AppRoutes.helpSeekerLaunch,
                arguments: verifiedPhoneNumber,
              );
            },
          ),
          const SizedBox(height: 14),
          RoleSelectionCard(
            icon: Icons.person_add_alt_1_outlined,
            title: AppStrings.notNow,
            description: AppStrings.notNowDescription,
            onTap: () {
              Navigator.of(context).pushNamed(
                AppRoutes.helpSeekerAuth,
                arguments: HelpSeekerAuthArgs(
                  initialMode: AuthMode.register,
                  verifiedPhoneNumber: verifiedPhoneNumber,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
