import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

void main() {
  testWidgets('menampilkan loading, lalu daftar sertifikasi dari API', (
    WidgetTester tester,
  ) async {
    final response = Completer<http.Response>();
    await pumpApp(
      tester,
      apiClient: fakeApiClient(handler: (_) => response.future),
    );

    await tester.ensureVisible(find.text('Lihat Sertifikasi'));
    await tester.tap(find.text('Lihat Sertifikasi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.complete(jsonResponse([sampleCertificationJson], 200));
    await tester.pumpAndSettle();

    expect(find.text('Meta Backend Developer'), findsOneWidget);
    expect(
      find.textContaining('Coursera - Software Engineering'),
      findsOneWidget,
    );
  });

  testWidgets('daftar kosong menampilkan pesan No certifications found.', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    await openListFromCard(tester);

    expect(find.text('No certifications found.'), findsOneWidget);
  });

  testWidgets('galat server menampilkan pesan ramah dan Retry memuat ulang', (
    WidgetTester tester,
  ) async {
    var calls = 0;
    await pumpApp(
      tester,
      apiClient: fakeApiClient(
        handler: (_) async {
          calls++;
          return calls == 1
              ? jsonResponse({'detail': 'boom'}, 500)
              : jsonResponse([sampleCertificationJson], 200);
        },
      ),
    );
    await openListFromCard(tester);

    expect(
      find.textContaining('Failed to load certifications'),
      findsOneWidget,
    );
    // Body mentah dari server tidak boleh bocor ke layar.
    expect(find.textContaining('boom'), findsNothing);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Meta Backend Developer'), findsOneWidget);
  });

  testWidgets('mengetuk item membuka detail dengan seluruh field', (
    WidgetTester tester,
  ) async {
    await pumpApp(
      tester,
      apiClient: fakeApiClient(certifications: [sampleCertificationJson]),
    );
    await openListFromCard(tester);

    await tester.tap(find.text('Meta Backend Developer'));
    await tester.pumpAndSettle();

    expect(find.text('Coursera'), findsOneWidget);
    expect(find.text('2026-10-05'), findsOneWidget);
    expect(find.text('https://coursera.org/verify/abc'), findsOneWidget);
    expect(find.text('2 (owner, visitor)'), findsOneWidget);
  });

  testWidgets(
    'hapus: login dulu, DELETE dengan token, lalu daftar dimuat ulang',
    (WidgetTester tester) async {
      final log = <http.Request>[];
      final items = [Map<String, dynamic>.of(sampleCertificationJson)];
      final api = fakeApiClient(
        handler: (request) async {
          log.add(request);
          if (request.url.path == '/api/v1/auth/token/') {
            return jsonResponse({'token': 'tok-1'}, 200);
          }
          if (request.method == 'DELETE') {
            items.clear();
            return http.Response('', 204);
          }
          return jsonResponse(List.of(items), 200);
        },
      );
      await pumpApp(tester, apiClient: api);
      await openListFromCard(tester);
      await tester.tap(find.text('Meta Backend Developer'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hapus'));
      await tester.pumpAndSettle();
      // Menghapus butuh login, jadi layar login muncul sebelum DELETE dikirim.
      await submitLogin(tester);

      final delete = log.singleWhere((r) => r.method == 'DELETE');
      expect(delete.headers['Authorization'], 'Token tok-1');
      expect(delete.url.path, endsWith('${sampleCertificationJson['id']}/'));
      expect(find.text('No certifications found.'), findsOneWidget);
    },
  );
}
