import 'dart:convert';

import 'package:birdle/models/auth_models.dart';
import 'package:birdle/services/auth_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const sampleRequest = AssociationRegistrationRequest(
    associationName: 'جمعية الإحسان',
    contactFirstName: 'سارة',
    contactLastName: 'مرابط',
    phoneNumber: '+213550123456',
    email: 'contact@ihsan.dz',
    password: 'Password123',
  );

  group('FastApiAuthService.registerAssociation', () {
    test('POSTs JSON payload to /api/v1/auth/register/association and succeeds on 201', () async {
      late http.Request capturedRequest;

      final mockClient = MockClient((request) async {
        capturedRequest = request;
        return http.Response(
          jsonEncode({'message': 'تم إنشاء حساب الجمعية بنجاح.'}),
          201,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = FastApiAuthService(
        baseUrl: 'http://localhost:8000',
        client: mockClient,
      );

      await service.registerAssociation(sampleRequest);

      expect(capturedRequest.method, 'POST');
      expect(
        capturedRequest.url.toString(),
        'http://localhost:8000/api/v1/auth/register/association',
      );
      final body = jsonDecode(capturedRequest.body) as Map<String, dynamic>;
      expect(body['association_name'], 'جمعية الإحسان');
      expect(body['contact_first_name'], 'سارة');
      expect(body['contact_last_name'], 'مرابط');
      expect(body['phone_number'], '+213550123456');
      expect(body['email'], 'contact@ihsan.dz');
      expect(body['password'], 'Password123');
      expect(body['role'], 'association');
    });

    test('surfaces Arabic detail message on 409 Conflict', () async {
      final mockClient = MockClient((_) async {
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'detail': 'يوجد حساب مسجل بهذا البريد الإلكتروني بالفعل.',
            }),
          ),
          409,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      final service = FastApiAuthService(
        baseUrl: 'http://localhost:8000',
        client: mockClient,
      );

      await expectLater(
        () => service.registerAssociation(sampleRequest),
        throwsA(
          isA<AuthApiException>()
              .having((e) => e.statusCode, 'statusCode', 409)
              .having(
                (e) => e.userMessage,
                'userMessage',
                'يوجد حساب مسجل بهذا البريد الإلكتروني بالفعل.',
              ),
        ),
      );
    });

    test('surfaces friendly Arabic error when server is unreachable', () async {
      final mockClient = MockClient((_) async {
        throw http.ClientException('Connection refused');
      });

      final service = FastApiAuthService(
        baseUrl: 'http://localhost:8000',
        client: mockClient,
      );

      await expectLater(
        () => service.registerAssociation(sampleRequest),
        throwsA(
          isA<AuthApiException>().having(
            (e) => e.userMessage,
            'userMessage',
            contains('تعذّر الاتصال بخادم Aid Connect'),
          ),
        ),
      );
    });
  });
}
