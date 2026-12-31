import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_strings.dart';
import '../models/auth_models.dart';

/// Raised when an auth action is triggered before its FastAPI endpoint is built.
///
/// This guarantees the app never fakes login, registration, or OTP success.
class AuthBackendNotReadyException implements Exception {
  const AuthBackendNotReadyException({
    required this.endpoint,
    required this.payload,
    this.userMessage = AppStrings.backendNotReadyMessage,
  });

  final String endpoint;
  final Map<String, dynamic> payload;
  final String userMessage;

  @override
  String toString() =>
      'AuthBackendNotReadyException($endpoint): backend integration not implemented yet.';
}

/// Raised when a real FastAPI request fails (HTTP error, timeout, or network).
class AuthApiException implements Exception {
  const AuthApiException({
    required this.userMessage,
    this.statusCode,
  });

  final String userMessage;
  final int? statusCode;

  @override
  String toString() => 'AuthApiException($statusCode): $userMessage';
}

/// Contract for all authentication and registration API calls.
abstract class AuthApiService {
  /// Sends a 4-digit SMS verification code to the help seeker's phone number.
  Future<void> sendHelpSeekerOtp(SendOtpRequest request);

  /// Verifies the 4-digit SMS code sent to the help seeker's phone number.
  Future<void> verifyHelpSeekerOtp(VerifyOtpRequest request);

  /// Authenticates an existing help seeker, volunteer, or association account.
  Future<void> login(LoginRequest request);

  /// Registers a normal help seeker account.
  Future<void> registerHelpSeeker(HelpSeekerRegistrationRequest request);

  /// Registers a volunteer account.
  Future<void> registerVolunteer(VolunteerRegistrationRequest request);

  /// Registers an association account and its primary contact user.
  Future<void> registerAssociation(AssociationRegistrationRequest request);
}

/// FastAPI HTTP client for Aid Connect authentication flows.
///
/// Pass `--dart-define=API_BASE_URL=https://your-api.example` when building
/// against a non-local environment (for Android emulators use
/// `http://10.0.2.2:8000`).
class FastApiAuthService implements AuthApiService {
  const FastApiAuthService({
    this.baseUrl = const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8000',
    ),
    this.client,
  });

  final String baseUrl;
  final http.Client? client;

  static const Duration _requestTimeout = Duration(seconds: 15);

  static const String sendHelpSeekerOtpEndpoint =
      '/api/v1/auth/help-seeker/send-otp';
  static const String verifyHelpSeekerOtpEndpoint =
      '/api/v1/auth/help-seeker/verify-otp';
  static const String loginEndpoint = '/api/v1/auth/login';
  static const String registerHelpSeekerEndpoint =
      '/api/v1/auth/register/help-seeker';
  static const String registerVolunteerEndpoint =
      '/api/v1/auth/register/volunteer';
  static const String registerAssociationEndpoint =
      '/api/v1/auth/register/association';

  Uri _uri(String endpoint) {
    final cleanBase = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return Uri.parse('$cleanBase$endpoint');
  }

  String _extractErrorMessage(http.Response response) {
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String && detail.trim().isNotEmpty) {
          return detail.trim();
        }
        if (detail is List && detail.isNotEmpty) {
          final first = detail.first;
          if (first is Map<String, dynamic> && first['msg'] is String) {
            return (first['msg'] as String).replaceFirst('Value error, ', '');
          }
        }
      }
    } catch (_) {
      // Fall through to generic Arabic message.
    }

    if (response.statusCode == 409) {
      return 'يوجد حساب مسجل بهذه البيانات بالفعل.';
    }
    if (response.statusCode == 422) {
      return 'يرجى التحقق من صحة البيانات المُدخلة والمحاولة مجدداً.';
    }
    return 'تعذّر إتمام الطلب من الخادم (${response.statusCode}). يرجى المحاولة لاحقاً.';
  }

  @override
  Future<void> sendHelpSeekerOtp(SendOtpRequest request) async {
    // TODO(fastapi): POST $baseUrl$sendHelpSeekerOtpEndpoint
    await Future<void>.delayed(const Duration(milliseconds: 350));
    throw AuthBackendNotReadyException(
      endpoint: '$baseUrl$sendHelpSeekerOtpEndpoint',
      payload: request.toJson(),
    );
  }

  @override
  Future<void> verifyHelpSeekerOtp(VerifyOtpRequest request) async {
    // TODO(fastapi): POST $baseUrl$verifyHelpSeekerOtpEndpoint
    await Future<void>.delayed(const Duration(milliseconds: 350));
    throw AuthBackendNotReadyException(
      endpoint: '$baseUrl$verifyHelpSeekerOtpEndpoint',
      payload: request.toJson(),
    );
  }

  @override
  Future<void> login(LoginRequest request) async {
    // TODO(fastapi): POST $baseUrl$loginEndpoint
    await Future<void>.delayed(const Duration(milliseconds: 350));
    throw AuthBackendNotReadyException(
      endpoint: '$baseUrl$loginEndpoint',
      payload: request.toJson(),
    );
  }

  @override
  Future<void> registerHelpSeeker(
    HelpSeekerRegistrationRequest request,
  ) async {
    // TODO(fastapi): POST $baseUrl$registerHelpSeekerEndpoint
    await Future<void>.delayed(const Duration(milliseconds: 350));
    throw AuthBackendNotReadyException(
      endpoint: '$baseUrl$registerHelpSeekerEndpoint',
      payload: request.toJson(),
    );
  }

  @override
  Future<void> registerVolunteer(VolunteerRegistrationRequest request) async {
    // TODO(fastapi): POST $baseUrl$registerVolunteerEndpoint
    await Future<void>.delayed(const Duration(milliseconds: 350));
    throw AuthBackendNotReadyException(
      endpoint: '$baseUrl$registerVolunteerEndpoint',
      payload: request.toJson(),
    );
  }

  @override
  Future<void> registerAssociation(
    AssociationRegistrationRequest request,
  ) async {
    final uri = _uri(registerAssociationEndpoint);
    final httpClient = client ?? http.Client();
    final ownsClient = client == null;

    try {
      final response = await httpClient
          .post(
            uri,
            headers: const {
              'Content-Type': 'application/json; charset=utf-8',
              'Accept': 'application/json',
            },
            body: jsonEncode(request.toJson()),
          )
          .timeout(_requestTimeout);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }

      throw AuthApiException(
        statusCode: response.statusCode,
        userMessage: _extractErrorMessage(response),
      );
    } on AuthApiException {
      rethrow;
    } on TimeoutException {
      throw const AuthApiException(
        userMessage:
            'انتهت مهلة الاتصال بالخادم. يرجى التأكد من تشغيل خادم FastAPI والمحاولة مجدداً.',
      );
    } on http.ClientException {
      throw const AuthApiException(
        userMessage:
            'تعذّر الاتصال بخادم Aid Connect. تأكد من تشغيل الخادم على العنوان المحدد ثم أعد المحاولة.',
      );
    } finally {
      if (ownsClient) {
        httpClient.close();
      }
    }
  }
}

/// Exposes the active [AuthApiService] down the widget tree without adding
/// an external state-management dependency.
class AuthServiceScope extends InheritedWidget {
  const AuthServiceScope({
    super.key,
    required this.service,
    required super.child,
  });

  final AuthApiService service;

  static AuthApiService of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<AuthServiceScope>();
    assert(scope != null, 'AuthServiceScope is missing above this context.');
    return scope!.service;
  }

  @override
  bool updateShouldNotify(AuthServiceScope oldWidget) =>
      service != oldWidget.service;
}
