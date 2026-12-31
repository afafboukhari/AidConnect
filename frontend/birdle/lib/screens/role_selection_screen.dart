import 'package:material_ui/material_ui.dart';

import '../app/app_theme.dart';
import '../core/constants/app_strings.dart';
import '../core/navigation/app_routes.dart';
import '../widgets/app_brand_header.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/role_selection_card.dart';

/// First screen: welcomes the user and lets them choose their role.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBackButton: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 4),
          const AppBrandHeader(
            title: AppStrings.welcomeTitle,
            subtitle: AppStrings.welcomeQuestion,
            // supportingText: AppStrings.welcomeDescription,
          ),
          const SizedBox(height: 20),
          RoleSelectionCard(
            icon: Icons.health_and_safety_outlined,
            title: AppStrings.roleHelpSeekerTitle,
            description: AppStrings.roleHelpSeekerDescription,
            highlighted: true,
            onTap: () {
              Navigator.of(context).pushNamed(AppRoutes.helpSeekerPhone);
            },
          ),
          const SizedBox(height: 12),
          RoleSelectionCard(
            icon: Icons.volunteer_activism_outlined,
            title: AppStrings.roleVolunteerTitle,
            description: AppStrings.roleVolunteerDescription,
            onTap: () {
              Navigator.of(context).pushNamed(AppRoutes.volunteerAuth);
            },
          ),
          const SizedBox(height: 12),
          RoleSelectionCard(
            icon: Icons.groups_outlined,
            title: AppStrings.roleAssociationTitle,
            description: AppStrings.roleAssociationDescription,
            onTap: () {
              Navigator.of(context).pushNamed(AppRoutes.associationAuth);
            },
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.verified_user_outlined,
                size: 16,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  AppStrings.privacyFooter,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}
