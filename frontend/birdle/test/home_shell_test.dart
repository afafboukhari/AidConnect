import 'package:birdle/app/app_theme.dart';
import 'package:birdle/core/constants/app_strings.dart';
import 'package:birdle/main.dart';
import 'package:birdle/models/auth_models.dart';
import 'package:birdle/screens/home/role_home_shell_screen.dart';
import 'package:birdle/services/auth_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _SuccessfulAuthService implements AuthApiService {
  @override
  Future<void> sendHelpSeekerOtp(SendOtpRequest request) async {}

  @override
  Future<void> verifyHelpSeekerOtp(VerifyOtpRequest request) async {}

  @override
  Future<void> login(LoginRequest request) async {}

  @override
  Future<void> registerHelpSeeker(
    HelpSeekerRegistrationRequest request,
  ) async {}

  @override
  Future<void> registerVolunteer(VolunteerRegistrationRequest request) async {}

  @override
  Future<void> registerAssociation(
    AssociationRegistrationRequest request,
  ) async {}
}

Widget _wrapShell(UserRole role) {
  return MaterialApp(
    theme: AppTheme.light(),
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => Directionality(
      textDirection: TextDirection.rtl,
      child: child ?? const SizedBox.shrink(),
    ),
    home: RoleHomeShellScreen(role: role),
  );
}

void main() {
  group('RoleHomeShellScreen', () {
    testWidgets('help seeker renders 4 approved tabs and switches content', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapShell(UserRole.helpSeeker));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationDestination), findsNWidgets(4));
      expect(find.text(AppStrings.roleBadgeHelpSeeker), findsOneWidget);
      expect(find.text(AppStrings.hsTabHome), findsWidgets);
      expect(find.text(AppStrings.hsTabRequests), findsWidgets);
      expect(find.text(AppStrings.hsTabNotifications), findsWidgets);
      expect(find.text(AppStrings.hsTabProfile), findsWidgets);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(AppStrings.hsTabRequests),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.hsTabRequestsDescription), findsOneWidget);
    });

    testWidgets('volunteer renders 4 approved tabs and switches content', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapShell(UserRole.volunteer));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationDestination), findsNWidgets(4));
      expect(find.text(AppStrings.roleBadgeVolunteer), findsOneWidget);
      expect(find.text(AppStrings.volTabHome), findsWidgets);
      expect(find.text(AppStrings.volTabOpportunities), findsWidgets);
      expect(find.text(AppStrings.volTabParticipations), findsWidgets);
      expect(find.text(AppStrings.volTabProfile), findsWidgets);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(AppStrings.volTabOpportunities),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(AppStrings.volTabOpportunitiesDescription),
        findsOneWidget,
      );
    });

    testWidgets('association renders 4 approved tabs and switches content', (
      tester,
    ) async {
      await tester.pumpWidget(_wrapShell(UserRole.association));
      await tester.pumpAndSettle();

      expect(find.byType(NavigationDestination), findsNWidgets(4));
      expect(find.text(AppStrings.roleBadgeAssociation), findsOneWidget);
      expect(find.text(AppStrings.assocTabRequests), findsWidgets);
      expect(find.text(AppStrings.assocTabResources), findsWidgets);
      expect(find.text(AppStrings.assocTabVolunteers), findsWidgets);
      expect(find.text(AppStrings.assocTabProfile), findsWidgets);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(AppStrings.assocTabResources),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text(AppStrings.assocTabResourcesDescription),
        findsOneWidget,
      );
    });

    testWidgets('successful volunteer registration redirects to /home shell', (
      tester,
    ) async {
      await tester.pumpWidget(
        AidConnectApp(authService: _SuccessfulAuthService()),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(AppStrings.roleVolunteerTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.roleVolunteerTitle));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'أحمد');
      await tester.enterText(fields.at(1), 'بن علي');
      await tester.enterText(fields.at(2), '0550123456');
      await tester.enterText(fields.at(4), 'Secret123');
      await tester.enterText(fields.at(5), 'Secret123');

      await tester.ensureVisible(find.text(AppStrings.createAccount));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.createAccount));
      await tester.pumpAndSettle();

      expect(find.byType(RoleHomeShellScreen), findsOneWidget);
      expect(find.text(AppStrings.roleBadgeVolunteer), findsOneWidget);
      expect(find.text(AppStrings.volTabOpportunities), findsWidgets);
    });
  });
}
