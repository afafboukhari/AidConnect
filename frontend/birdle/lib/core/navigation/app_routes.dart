/// Named route paths for the initial Aid Connect authentication experience.
abstract final class AppRoutes {
  static const String roleSelection = '/';

  // Help seeker flow: phone -> SMS OTP -> choice -> launch OR complete registration
  static const String helpSeekerPhone = '/help-seeker/phone';
  static const String helpSeekerVerifyOtp = '/help-seeker/verify-otp';
  static const String helpSeekerChoice = '/help-seeker/choice';
  static const String helpSeekerLaunch = '/help-seeker/launch';
  static const String helpSeekerAuth = '/help-seeker/auth';

  // Volunteer & Association normal auth
  static const String volunteerAuth = '/volunteer/auth';
  static const String associationAuth = '/association/auth';

  // Shared post-authentication shell with role-based bottom navigation
  static const String home = '/home';
}
