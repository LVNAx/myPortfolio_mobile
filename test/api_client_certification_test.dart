import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

import 'test_helpers.dart';

void main() {
  test(
    'getCertifications: GET publik tanpa token dan mengurai daftar',
    () async {
      late http.Request captured;
      final api = fakeApiClient(
        handler: (request) async {
          captured = request;
          return jsonResponse([sampleCertificationJson], 200);
        },
      );

      final items = await api.getCertifications();

      expect(captured.method, 'GET');
      expect(captured.url.path, '/api/v1/certifications/');
      expect(captured.headers.containsKey('Authorization'), isFalse);
      expect(items.single.title, 'Meta Backend Developer');
    },
  );

  test('createCertification: POST dengan token dan body snake_case', () async {
    late http.Request captured;
    final api = fakeApiClient(
      handler: (request) async {
        captured = request;
        return jsonResponse(sampleCertificationJson, 201);
      },
    );

    final created = await api.createCertification(
      Certification(
        title: 'AWS Cloud Practitioner',
        issuer: 'Amazon',
        category: CertificationCategory.swe,
        issuedAt: DateTime(2026, 3, 9),
      ),
      token: 'tok-1',
    );

    final body = jsonDecode(captured.body) as Map<String, dynamic>;
    expect(captured.method, 'POST');
    expect(captured.headers['Authorization'], 'Token tok-1');
    expect(body['issued_at'], '2026-03-09');
    expect(body.containsKey('id'), isFalse);
    expect(created.id, isNotNull);
  });

  test('createCertification: 401 melempar ApiException', () async {
    final api = fakeApiClient(
      handler: (_) async => jsonResponse({'detail': 'Invalid token.'}, 401),
    );

    await expectLater(
      api.createCertification(
        Certification(
          title: 't',
          issuer: 'i',
          category: CertificationCategory.swe,
          issuedAt: DateTime(2026, 1, 1),
        ),
        token: 'basi',
      ),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
      ),
    );
  });

  test('deleteCertification: DELETE ke /<id>/ dengan token', () async {
    late http.Request captured;
    final api = fakeApiClient(
      handler: (request) async {
        captured = request;
        return http.Response('', 204);
      },
    );

    await api.deleteCertification('abc-123', token: 'tok-1');

    expect(captured.method, 'DELETE');
    expect(captured.url.path, '/api/v1/certifications/abc-123/');
    expect(captured.headers['Authorization'], 'Token tok-1');
  });
}
