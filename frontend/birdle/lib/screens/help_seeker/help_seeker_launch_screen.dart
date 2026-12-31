import 'package:material_ui/material_ui.dart';

import '../../app/app_theme.dart';
import '../../core/constants/app_strings.dart';
import '../../widgets/auth_scaffold.dart';

/// Placeholder screen for sending a help request (`إرسال طلب مساعدة`).
///
/// Request submission fields and backend integration will be added later.
class HelpSeekerLaunchScreen extends StatelessWidget {
  const HelpSeekerLaunchScreen({
    super.key,
    this.verifiedPhoneNumber,
  });

  final String? verifiedPhoneNumber;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthScaffold(
      title: AppStrings.launchScreenTitle,
      headerIcon: Icons.send_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.softGreenBorder),
              ),
              child: const Icon(
                Icons.send_rounded,
                color: AppColors.primary,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            AppStrings.launchPlaceholderHeading,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          Text(
            AppStrings.launchPlaceholderMessage,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
          if (verifiedPhoneNumber != null &&
              verifiedPhoneNumber!.isNotEmpty) ...[
            const SizedBox(height: 22),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.softGreen,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.softGreenBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      AppStrings.phoneVerifiedBadge,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        verifiedPhoneNumber!,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back_rounded, size: 19),
            label: const Text(AppStrings.backTooltip),
          ),
        ],
      ),
    );
  }
}
