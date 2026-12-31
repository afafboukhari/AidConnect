import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import 'auth_models.dart';

/// Arguments passed when navigating to the shared post-auth shell screen.
class RoleHomeArgs {
  const RoleHomeArgs({
    required this.role,
    this.initialTabIndex = 0,
  });

  final UserRole role;
  final int initialTabIndex;
}

/// Configuration for a single destination in the role-based bottom menu.
class RoleTabItem {
  const RoleTabItem({
    required this.id,
    required this.label,
    required this.description,
    required this.icon,
    required this.selectedIcon,
  });

  final String id;
  final String label;
  final String description;
  final IconData icon;
  final IconData selectedIcon;
}

/// Display badge text for the active user role in the shared shell header.
String roleDisplayLabel(UserRole role) => switch (role) {
      UserRole.helpSeeker => AppStrings.roleBadgeHelpSeeker,
      UserRole.volunteer => AppStrings.roleBadgeVolunteer,
      UserRole.association => AppStrings.roleBadgeAssociation,
    };

/// Returns the 4 approved bottom navigation tabs for [role].
List<RoleTabItem> roleTabsFor(UserRole role) => switch (role) {
      UserRole.helpSeeker => const [
          RoleTabItem(
            id: 'hs_home',
            label: AppStrings.hsTabHome,
            description: AppStrings.hsTabHomeDescription,
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
          ),
          RoleTabItem(
            id: 'hs_requests',
            label: AppStrings.hsTabRequests,
            description: AppStrings.hsTabRequestsDescription,
            icon: Icons.assignment_outlined,
            selectedIcon: Icons.assignment_rounded,
          ),
          RoleTabItem(
            id: 'hs_notifications',
            label: AppStrings.hsTabNotifications,
            description: AppStrings.hsTabNotificationsDescription,
            icon: Icons.notifications_outlined,
            selectedIcon: Icons.notifications_rounded,
          ),
          RoleTabItem(
            id: 'hs_profile',
            label: AppStrings.hsTabProfile,
            description: AppStrings.hsTabProfileDescription,
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
          ),
        ],
      UserRole.volunteer => const [
          RoleTabItem(
            id: 'vol_home',
            label: AppStrings.volTabHome,
            description: AppStrings.volTabHomeDescription,
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
          ),
          RoleTabItem(
            id: 'vol_opportunities',
            label: AppStrings.volTabOpportunities,
            description: AppStrings.volTabOpportunitiesDescription,
            icon: Icons.volunteer_activism_outlined,
            selectedIcon: Icons.volunteer_activism_rounded,
          ),
          RoleTabItem(
            id: 'vol_participations',
            label: AppStrings.volTabParticipations,
            description: AppStrings.volTabParticipationsDescription,
            icon: Icons.task_alt_outlined,
            selectedIcon: Icons.task_alt_rounded,
          ),
          RoleTabItem(
            id: 'vol_profile',
            label: AppStrings.volTabProfile,
            description: AppStrings.volTabProfileDescription,
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
          ),
        ],
      UserRole.association => const [
          RoleTabItem(
            id: 'assoc_requests',
            label: AppStrings.assocTabRequests,
            description: AppStrings.assocTabRequestsDescription,
            icon: Icons.inbox_outlined,
            selectedIcon: Icons.inbox_rounded,
          ),
          RoleTabItem(
            id: 'assoc_resources',
            label: AppStrings.assocTabResources,
            description: AppStrings.assocTabResourcesDescription,
            icon: Icons.inventory_2_outlined,
            selectedIcon: Icons.inventory_2_rounded,
          ),
          RoleTabItem(
            id: 'assoc_volunteers',
            label: AppStrings.assocTabVolunteers,
            description: AppStrings.assocTabVolunteersDescription,
            icon: Icons.groups_outlined,
            selectedIcon: Icons.groups_rounded,
          ),
          RoleTabItem(
            id: 'assoc_profile',
            label: AppStrings.assocTabProfile,
            description: AppStrings.assocTabProfileDescription,
            icon: Icons.apartment_outlined,
            selectedIcon: Icons.apartment_rounded,
          ),
        ],
    };
