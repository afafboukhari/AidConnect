import 'package:material_ui/material_ui.dart';

import '../../app/app_theme.dart';
import '../../models/auth_models.dart';
import '../../models/navigation_models.dart';
import '../../widgets/tab_placeholder_view.dart';

/// Shared post-authentication screen containing a role-based 4-item bottom
/// horizontal navigation bar.
///
/// The destinations adapt automatically based on [role] (Help Seeker,
/// Volunteer, or Association) while preserving tab state via [IndexedStack].
class RoleHomeShellScreen extends StatefulWidget {
  const RoleHomeShellScreen({
    super.key,
    required this.role,
    this.initialTabIndex = 0,
    this.tabBuilders,
  });

  final UserRole role;
  final int initialTabIndex;

  /// Optional per-tab content builders to plug in real screens as they are
  /// built without modifying the shared shell layout.
  final Map<String, WidgetBuilder>? tabBuilders;

  @override
  State<RoleHomeShellScreen> createState() => _RoleHomeShellScreenState();
}

class _RoleHomeShellScreenState extends State<RoleHomeShellScreen> {
  late final List<RoleTabItem> _tabs = roleTabsFor(widget.role);
  late int _currentIndex =
      widget.initialTabIndex.clamp(0, _tabs.length - 1);

  @override
  Widget build(BuildContext context) {
    final activeTab = _tabs[_currentIndex];

    return Scaffold(
      backgroundColor: AppColors.pageTint,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        centerTitle: false,
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.volunteer_activism_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                activeTab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.softGreen,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.softGreenBorder),
              ),
              child: Text(
                roleDisplayLabel(widget.role),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1, color: AppColors.border),
        ),
      ),
      body: SafeArea(
        top: false,
        child: IndexedStack(
          index: _currentIndex,
          children: [
            for (final tab in _tabs)
              widget.tabBuilders?[tab.id]?.call(context) ??
                  TabPlaceholderView(tab: tab),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                if (_currentIndex == index) return;
                setState(() => _currentIndex = index);
              },
              destinations: [
                for (final tab in _tabs)
                  NavigationDestination(
                    icon: Icon(tab.icon),
                    selectedIcon: Icon(tab.selectedIcon),
                    label: tab.label,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
