import 'package:material_ui/material_ui.dart';

import '../app/app_theme.dart';

/// Places two form fields side by side when space allows and stacks them
/// vertically on narrow screens so Arabic labels never feel cramped.
class ResponsiveFieldPair extends StatelessWidget {
  const ResponsiveFieldPair({
    super.key,
    required this.first,
    required this.second,
    this.breakpoint = 380,
  });

  final Widget first;
  final Widget second;
  final double breakpoint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: first),
              const SizedBox(width: AppSpacing.md),
              Expanded(child: second),
            ],
          );
        }
        return Column(
          children: [
            first,
            const SizedBox(height: AppSpacing.md),
            second,
          ],
        );
      },
    );
  }
}
