import 'package:birdle/core/constants/app_strings.dart';
import 'package:birdle/core/utils/validators.dart';
import 'package:birdle/main.dart';
import 'package:birdle/models/auth_models.dart';
import 'package:birdle/services/auth_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Test-only service allowing widget tests to walk through post-SMS screens
/// without altering production behavior.
class _FakeOtpVerifiedAuthService implements AuthApiService {
  @override
  Future<void> sendHelpSeekerOtp(SendOtpRequest request) async {}

  @override
  Future<void> verifyHelpSeekerOtp(VerifyOtpRequest request) async {}

  @override
  Future<void> login(LoginRequest request) async {
    throw AuthBackendNotReadyException(
      endpoint: '/api/v1/auth/login',
      payload: request.toJson(),
    );
  }

  @override
  Future<void> registerHelpSeeker(
    HelpSeekerRegistrationRequest request,
  ) async {
    throw AuthBackendNotReadyException(
      endpoint: '/api/v1/auth/register/help-seeker',
      payload: request.toJson(),
    );
  }

  @override
  Future<void> registerVolunteer(VolunteerRegistrationRequest request) async {
    throw AuthBackendNotReadyException(
      endpoint: '/api/v1/auth/register/volunteer',
      payload: request.toJson(),
    );
  }

  @override
  Future<void> registerAssociation(
    AssociationRegistrationRequest request,
  ) async {
    throw AuthBackendNotReadyException(
      endpoint: '/api/v1/auth/register/association',
      payload: request.toJson(),
    );
  }
}

void main() {
  group('Validators', () {
    test('normalizes valid Algerian mobile formats', () {
      expect(AppValidators.normalizeAlgerianMobile('0550123456'), '+213550123456');
      expect(
        AppValidators.normalizeAlgerianMobile('0661 23 45 67'),
        '+213661234567',
      );
      expect(
        AppValidators.normalizeAlgerianMobile('+213 770 12 34 56'),
        '+213770123456',
      );
      expect(
        AppValidators.normalizeAlgerianMobile('00213550123456'),
        '+213550123456',
      );
      expect(AppValidators.normalizeAlgerianMobile('550123456'), '+213550123456');
      expect(
        AppValidators.normalizeAlgerianMobile('٠٥٥٠١٢٣٤٥٦'),
        '+213550123456',
      );
    });

    test('rejects invalid phone numbers', () {
      expect(AppValidators.normalizeAlgerianMobile(''), isNull);
      expect(AppValidators.normalizeAlgerianMobile('021123456'), isNull);
      expect(AppValidators.normalizeAlgerianMobile('0550123'), isNull);
      expect(AppValidators.normalizeAlgerianMobile('0950123456'), isNull);
    });

    test('validates 4-digit OTP codes including Arabic digits', () {
      expect(AppValidators.validateOtpCode('1234'), isNull);
      expect(AppValidators.validateOtpCode('١٢٣٤'), isNull);
      expect(AppValidators.validateOtpCode(''), isNotNull);
      expect(AppValidators.validateOtpCode('123'), isNotNull);
      expect(AppValidators.validateOtpCode('12345'), isNotNull);
    });
  });

  group('AidConnectApp RTL auth flow', () {
    testWidgets('shows role selection in RTL with all three roles', (
      tester,
    ) async {
      await tester.pumpWidget(const AidConnectApp());
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.welcomeTitle), findsOneWidget);
      expect(find.text(AppStrings.welcomeQuestion), findsOneWidget);
      expect(find.text(AppStrings.roleHelpSeekerTitle), findsOneWidget);
      expect(find.text(AppStrings.roleVolunteerTitle), findsOneWidget);
      expect(find.text(AppStrings.roleAssociationTitle), findsOneWidget);

      final directionality = tester.widget<Directionality>(
        find.byType(Directionality).first,
      );
      expect(directionality.textDirection, TextDirection.rtl);
    });

    testWidgets('help seeker phone step stays blocked until backend is ready', (
      tester,
    ) async {
      await tester.pumpWidget(const AidConnectApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.roleHelpSeekerTitle));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.helpSeekerPhoneTitle), findsOneWidget);
      expect(find.text(AppStrings.alreadyHaveAccountLogin), findsOneWidget);

      // Invalid phone shows friendly Arabic error.
      await tester.enterText(find.byType(TextFormField), '12345');
      await tester.ensureVisible(find.text(AppStrings.sendVerificationCode));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.sendVerificationCode));
      await tester.pumpAndSettle();
      expect(
        find.text('يرجى إدخال رقم هاتف جزائري صحيح (مثال: 0550 12 34 56).'),
        findsOneWidget,
      );

      // Valid phone stays blocked on this screen with honest banner.
      await tester.enterText(find.byType(TextFormField), '0550123456');
      await tester.ensureVisible(find.text(AppStrings.sendVerificationCode));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.sendVerificationCode));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(AppStrings.backendNotReadyTitle), findsOneWidget);
      expect(find.text(AppStrings.otpHeading), findsNothing);
    });

    testWidgets('returning help seeker link opens login screen', (
      tester,
    ) async {
      await tester.pumpWidget(const AidConnectApp());
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.roleHelpSeekerTitle));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(AppStrings.alreadyHaveAccountLogin));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.alreadyHaveAccountLogin));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.helpSeekerAuthTitle), findsOneWidget);
      expect(find.text(AppStrings.phoneOrEmail), findsOneWidget);
    });

    testWidgets(
      'help seeker SMS OTP -> choice -> launch placeholder and read-only registration',
      (tester) async {
        await tester.pumpWidget(
          AidConnectApp(authService: _FakeOtpVerifiedAuthService()),
        );
        await tester.pumpAndSettle();

        // Step 1: phone input
        await tester.tap(find.text(AppStrings.roleHelpSeekerTitle));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField), '0550123456');
        await tester.ensureVisible(find.text(AppStrings.sendVerificationCode));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.sendVerificationCode));
        await tester.pumpAndSettle();

        // Step 2: 4-digit SMS OTP screen
        expect(find.text(AppStrings.otpHeading), findsOneWidget);
        expect(find.text('+213550123456'), findsOneWidget);
        final otpBoxes = find.byType(TextField);
        expect(otpBoxes, findsNWidgets(4));

        // Incomplete code shows error.
        await tester.ensureVisible(find.text(AppStrings.verifyCodeAction));
        await tester.tap(find.text(AppStrings.verifyCodeAction));
        await tester.pumpAndSettle();
        expect(
          find.text('يرجى إدخال رمز التحقق المكون من 4 أرقام.'),
          findsOneWidget,
        );

        // Enter 4 digits and confirm.
        await tester.enterText(otpBoxes.at(0), '1');
        await tester.enterText(otpBoxes.at(1), '2');
        await tester.enterText(otpBoxes.at(2), '3');
        await tester.enterText(otpBoxes.at(3), '4');
        await tester.ensureVisible(find.text(AppStrings.verifyCodeAction));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.verifyCodeAction));
        await tester.pumpAndSettle();

        // Step 3: choice screen with إرسال wording
        expect(find.text(AppStrings.sendHelpRequestNow), findsOneWidget);
        expect(find.text(AppStrings.notNow), findsOneWidget);

        // Step 4A: Launch placeholder screen
        await tester.ensureVisible(find.text(AppStrings.sendHelpRequestNow));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.sendHelpRequestNow));
        await tester.pumpAndSettle();
        expect(find.text(AppStrings.launchScreenTitle), findsOneWidget);
        expect(find.text(AppStrings.launchPlaceholderHeading), findsOneWidget);

        // Back to choice, then Step 4B: "ليس الآن" -> read-only verified phone
        await tester.tap(find.byTooltip(AppStrings.backTooltip));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text(AppStrings.notNow));
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppStrings.notNow));
        await tester.pumpAndSettle();

        expect(
          find.text(AppStrings.helpSeekerCompleteRegistrationTitle),
          findsWidgets,
        );
        expect(find.text(AppStrings.phoneVerifiedBadge), findsOneWidget);

        final phoneTextField = tester.widget<TextField>(
          find.descendant(
            of: find.byType(TextFormField).at(2),
            matching: find.byType(TextField),
          ),
        );
        expect(phoneTextField.readOnly, isTrue);
        expect(phoneTextField.controller?.text, '0550123456');
      },
    );

    testWidgets('volunteer screen navigates and enforces normal auth', (
      tester,
    ) async {
      await tester.pumpWidget(const AidConnectApp());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(AppStrings.roleVolunteerTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.roleVolunteerTitle));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.volunteerAuthTitle), findsOneWidget);
      expect(find.text(AppStrings.volunteerRequirementNote), findsOneWidget);
    });

    testWidgets('association screen navigates and shows organization fields', (
      tester,
    ) async {
      await tester.pumpWidget(const AidConnectApp());
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text(AppStrings.roleAssociationTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.roleAssociationTitle));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.associationAuthTitle), findsOneWidget);
      expect(find.text(AppStrings.associationName), findsOneWidget);
      expect(find.text(AppStrings.contactPersonSection), findsOneWidget);
    });
  });
}
