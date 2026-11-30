import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'test_helpers.dart';

List<http.Request> certificationPosts(List<http.Request> log) =>
    postsTo(log, '/api/v1/certifications/');

void main() {
  testWidgets('dari kartu: layar login muncul dulu, lalu form terbuka', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester, apiClient: backendApiClient());
    await tester.ensureVisible(find.text('Tambah Sertifikasi'));
    await tester.tap(find.text('Tambah Sertifikasi'));
    await tester.pumpAndSettle();

    // Menambah sertifikasi butuh login, jadi layar login muncul lebih dulu.
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(find.text('Add Certification Form'), findsNothing);

    await submitLogin(tester);

    expect(find.text('Add Certification Form'), findsOneWidget);
  });

  testWidgets('isian kosong ditolak dan tidak ada yang dikirim ke API', (
    WidgetTester tester,
  ) async {
    final log = <http.Request>[];
    await openFromCard(tester, api: backendApiClient(log: log));

    await tapSave(tester);

    expect(find.text('Nama sertifikasi tidak boleh kosong!'), findsOneWidget);
    expect(find.text('Tanggal terbit wajib dipilih!'), findsOneWidget);
    expect(certificationPosts(log), isEmpty);
  });

  testWidgets('input valid: POST dengan token, dialog dari data server', (
    WidgetTester tester,
  ) async {
    final log = <http.Request>[];
    await openFromCard(tester, api: backendApiClient(log: log));
    await fillValidForm(tester);

    await tapSave(tester);

    final post = certificationPosts(log).single;
    final body = jsonDecode(post.body) as Map<String, dynamic>;
    expect(post.headers['Authorization'], 'Token tok-1');
    expect(body['title'], 'Meta Backend Developer');
    expect(body['category'], 'swe');
    expect(body['issued_at'], todayText());

    expect(find.text('Sertifikasi berhasil ditambahkan!'), findsOneWidget);
    expect(find.text('Penerbit: Coursera'), findsOneWidget);
  });

  testWidgets('Lihat Daftar membuka daftar yang memuat ulang dari server', (
    WidgetTester tester,
  ) async {
    final log = <http.Request>[];
    await openFromCard(tester, api: backendApiClient(log: log));
    await fillValidForm(tester);
    await tapSave(tester);

    await tester.tap(find.text('Lihat Daftar'));
    await tester.pumpAndSettle();

    expect(find.text('View Certifications'), findsOneWidget);
    final listCalls = log.where(
      (r) => r.method == 'GET' && r.url.path == '/api/v1/certifications/',
    );
    expect(listCalls, hasLength(1));
  });

  testWidgets('401: sesi diakhiri dan pengguna diminta login ulang', (
    WidgetTester tester,
  ) async {
    final log = <http.Request>[];
    await openFromCard(
      tester,
      api: backendApiClient(log: log, certificationStatus: 401),
    );
    await fillValidForm(tester);

    await tapSave(tester);

    expect(find.text('Session expired. Please log in again.'), findsOneWidget);
    expect(postsTo(log, '/api/v1/auth/logout/'), hasLength(1));
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
  });
}
