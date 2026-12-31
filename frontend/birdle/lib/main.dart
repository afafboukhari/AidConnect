import 'package:material_ui/material_ui.dart';

import 'app/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'core/navigation/app_routes.dart';
import 'models/auth_models.dart';
import 'models/navigation_models.dart';
import 'screens/association/association_auth_screen.dart';
import 'screens/help_seeker/help_seeker_auth_screen.dart';
import 'screens/help_seeker/help_seeker_choice_screen.dart';
import 'screens/help_seeker/help_seeker_launch_screen.dart';
import 'screens/help_seeker/help_seeker_otp_screen.dart';
import 'screens/help_seeker/help_seeker_phone_screen.dart';
import 'screens/home/role_home_shell_screen.dart';
import 'screens/role_selection_screen.dart';
import 'screens/volunteer/volunteer_auth_screen.dart';
import 'services/auth_api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AidConnectApp());
}

/// Root widget for Aid Connect configured for Arabic RTL authentication flows.
class AidConnectApp extends StatelessWidget {
  const AidConnectApp({
    super.key,
    this.authService = const FastApiAuthService(),
  });

  final AuthApiService authService;

  @override
  Widget build(BuildContext context) {
    return AuthServiceScope(
      service: authService,
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        initialRoute: AppRoutes.roleSelection,
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    final Widget screen = switch (settings.name) {
      AppRoutes.roleSelection => const RoleSelectionScreen(),
      AppRoutes.helpSeekerPhone => const HelpSeekerPhoneScreen(),
      AppRoutes.helpSeekerVerifyOtp => HelpSeekerOtpScreen(
          phoneNumber: args is String ? args : '',
        ),
      AppRoutes.helpSeekerChoice => HelpSeekerChoiceScreen(
          verifiedPhoneNumber: args is String ? args : '',
        ),
      AppRoutes.helpSeekerLaunch => HelpSeekerLaunchScreen(
          verifiedPhoneNumber: args is String ? args : null,
        ),
      AppRoutes.helpSeekerAuth => () {
          if (args is HelpSeekerAuthArgs) {
            return HelpSeekerAuthScreen(
              initialMode: args.initialMode,
              verifiedPhoneNumber: args.verifiedPhoneNumber,
            );
          }
          return HelpSeekerAuthScreen(
            initialMode: args is AuthMode ? args : AuthMode.login,
          );
        }(),
      AppRoutes.volunteerAuth => VolunteerAuthScreen(
          initialMode: args is AuthMode ? args : AuthMode.register,
        ),
      AppRoutes.associationAuth => AssociationAuthScreen(
          initialMode: args is AuthMode ? args : AuthMode.register,
        ),
      AppRoutes.home => () {
          if (args is RoleHomeArgs) {
            return RoleHomeShellScreen(
              role: args.role,
              initialTabIndex: args.initialTabIndex,
            );
          }
          if (args is UserRole) {
            return RoleHomeShellScreen(role: args);
          }
          return const RoleSelectionScreen();
        }(),
      _ => const RoleSelectionScreen(),
    };

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => screen,
    );
  }
}
