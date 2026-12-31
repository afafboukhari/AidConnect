import 'package:material_ui/material_ui.dart';

import '../app/app_theme.dart';
import '../core/constants/app_strings.dart';

/// Shared responsive RTL scaffold for every authentication screen.
///
/// On mobile screens it uses the full width with comfortable side padding.
/// On wider screens (tablets/web) it centers the content inside a calm card
/// container with a subtle green-tinted backdrop.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.child,
    this.title,
    this.showBackButton = true,
    this.headerIcon,
    this.onBack,
  });

  final Widget child;
  final String? title;
  final bool showBackButton;
  final IconData? headerIcon;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final isWide = mediaQuery.size.width >= 600;
    final horizontalPadding = mediaQuery.size.width < 360 ? 16.0 : 22.0;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: isWide ? AppColors.pageTint : AppColors.surface,
        appBar: (showBackButton || title != null)
            ? AppBar(
                automaticallyImplyLeading: false,
                leading: showBackButton
                    ? Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: IconButton(
                          tooltip: AppStrings.backTooltip,
                          icon: const Icon(Icons.arrow_back_rounded),
                          style: IconButton.styleFrom(
                            backgroundColor: isWide
                                ? AppColors.surface
                                : AppColors.softGreen,
                            foregroundColor: AppColors.primaryDark,
                          ),
                          onPressed:
                              onBack ?? () => Navigator.of(context).maybePop(),
                        ),
                      )
                    : null,
                title: title != null
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (headerIcon != null) ...[
                            Icon(
                              headerIcon,
                              size: 20,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Text(
                              title!,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      )
                    : null,
              )
            : null,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 24 : horizontalPadding,
                vertical: isWide ? 18 : 14,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxContentWidth,
                ),
                child: isWide
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 30,
                          vertical: 24,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.border),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primaryDark.withValues(
                                alpha: 0.06,
                              ),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: child,
                      )
                    : child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
