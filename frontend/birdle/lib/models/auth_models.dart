/// User roles supported by Aid Connect.
enum UserRole {
  helpSeeker,
  volunteer,
  association;

  /// Matches future FastAPI role identifiers.
  String get apiValue => switch (this) {
        UserRole.helpSeeker => 'help_seeker',
        UserRole.volunteer => 'volunteer',
        UserRole.association => 'association',
      };
}

/// Whether an auth screen opens in login or registration mode.
enum AuthMode {
  login,
  register,
}

/// Arguments passed to the Help Seeker auth screen.
class HelpSeekerAuthArgs {
  const HelpSeekerAuthArgs({
    this.initialMode = AuthMode.login,
    this.verifiedPhoneNumber,
  });

  final AuthMode initialMode;
  final String? verifiedPhoneNumber;
}

/// Request payload to send an SMS verification OTP to a Help Seeker phone.
///
/// Aligns with future FastAPI endpoint `POST /api/v1/auth/help-seeker/send-otp`.
class SendOtpRequest {
  const SendOtpRequest({required this.phoneNumber});

  final String phoneNumber;

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'role': UserRole.helpSeeker.apiValue,
      };
}

/// Request payload to verify the 4-digit SMS OTP for a Help Seeker phone.
///
/// Aligns with future FastAPI endpoint `POST /api/v1/auth/help-seeker/verify-otp`.
class VerifyOtpRequest {
  const VerifyOtpRequest({
    required this.phoneNumber,
    required this.code,
  });

  final String phoneNumber;
  final String code;

  Map<String, dynamic> toJson() => {
        'phone_number': phoneNumber,
        'code': code,
        'role': UserRole.helpSeeker.apiValue,
      };
}

/// Request payload for standard login across all roles.
///
/// Aligns with future FastAPI endpoint `POST /api/v1/auth/login`.
class LoginRequest {
  const LoginRequest({
    required this.role,
    required this.identifier,
    required this.password,
  });

  final UserRole role;
  final String identifier;
  final String password;

  Map<String, dynamic> toJson() => {
        'role': role.apiValue,
        'identifier': identifier,
        'password': password,
      };
}

/// Request payload for Help Seeker normal registration.
///
/// Mirrors `backend/app/models/users.py` (`User` + `HelpSeeker`).
class HelpSeekerRegistrationRequest {
  const HelpSeekerRegistrationRequest({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    this.email,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String? email;
  final String password;

  Map<String, dynamic> toJson() => {
        'first_name': firstName,
        'last_name': lastName,
        'phone_number': phoneNumber,
        if (email != null && email!.isNotEmpty) 'email': email,
        'password': password,
        'role': UserRole.helpSeeker.apiValue,
      };
}

/// Request payload for Volunteer registration.
///
/// Mirrors `backend/app/models/users.py` (`User` + `Volunteer`).
class VolunteerRegistrationRequest {
  const VolunteerRegistrationRequest({
    required this.firstName,
    required this.lastName,
    required this.phoneNumber,
    this.email,
    required this.password,
  });

  final String firstName;
  final String lastName;
  final String phoneNumber;
  final String? email;
  final String password;

  Map<String, dynamic> toJson() => {
        'first_name': firstName,
        'last_name': lastName,
        'phone_number': phoneNumber,
        if (email != null && email!.isNotEmpty) 'email': email,
        'password': password,
        'role': UserRole.volunteer.apiValue,
      };
}

/// Request payload for Association registration.
///
/// Mirrors `backend/app/models/associations.py` (`Association` +
/// `AssociationUser`) and `backend/app/models/users.py` (`User`).
class AssociationRegistrationRequest {
  const AssociationRegistrationRequest({
    required this.associationName,
    required this.contactFirstName,
    required this.contactLastName,
    required this.phoneNumber,
    required this.email,
    required this.password,
  });

  final String associationName;
  final String contactFirstName;
  final String contactLastName;
  final String phoneNumber;
  final String email;
  final String password;

  Map<String, dynamic> toJson() => {
        'association_name': associationName,
        'contact_first_name': contactFirstName,
        'contact_last_name': contactLastName,
        'phone_number': phoneNumber,
        'email': email,
        'password': password,
        'role': UserRole.association.apiValue,
      };
}
