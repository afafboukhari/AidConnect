import 'package:material_ui/material_ui.dart';

import '../app/app_theme.dart';

enum NoticeBannerTone { info, error }

/// Calm, readable Arabic banner for guidance notes, errors, and backend status.
class AuthNoticeBanner extends StatelessWidget {
  const AuthNoticeBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = NoticeBannerTone.info,
    this.icon,
  });

  final String message;
  final String? title;
  final NoticeBannerTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final isError = tone == NoticeBannerTone.error;
    final bgColor = isError ? AppColors.errorSurface : AppColors.infoSurface;
    final borderColor = isError ? AppColors.errorBorder : AppColors.infoBorder;
    final accentColor = isError ? AppColors.error : AppColors.primary;
    final effectiveIcon = icon ??
        (isError ? Icons.error_outline_rounded : Icons.info_outline_rounded);

    return Semantics(
      liveRegion: isError,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(effectiveIcon, color: accentColor, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) ...[
                    Text(
                      title!,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 13.2,
                      height: 1.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
