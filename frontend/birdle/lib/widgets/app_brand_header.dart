import 'package:material_ui/material_ui.dart';

import '../app/app_theme.dart';
import '../core/constants/app_strings.dart';

/// Branded Aid Connect mark used on the initial welcome/role-selection screen.
class AppBrandHeader extends StatelessWidget {
  const AppBrandHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.supportingText,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final String? supportingText;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final badgeSize = compact ? 52.0 : 62.0;
    final iconSize = compact ? 26.0 : 32.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: badgeSize,
          height: badgeSize,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(compact ? 18 : 22),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.volunteer_activism_rounded,
                color: Colors.white,
                size: iconSize,
              ),
            ],
          ),
        ),
        SizedBox(height: compact ? 10 : 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.softGreen,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.softGreenBorder),
          ),
          child: const Text(
            AppStrings.appTagline,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ),
        SizedBox(height: compact ? 10 : 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: compact ? textTheme.headlineSmall : textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (supportingText != null) ...[
          const SizedBox(height: 6),
          Text(
            supportingText!,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium,
          ),
        ],
      ],
    );
  }
}
