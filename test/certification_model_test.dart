import 'package:flutter_test/flutter_test.dart';

import 'package:myportofolio_mobile/models/certification.dart';

import 'test_helpers.dart';

void main() {
  test('fromJson memetakan kunci snake_case dan field milik server', () {
    final c = Certification.fromJson(sampleCertificationJson);

    expect(c.id, '3b1f7a52-0000-4000-8000-000000000001');
    expect(c.category, CertificationCategory.swe);
    expect(c.categoryDisplay, 'Software Engineering');
    expect(c.issuedAt, DateTime(2026, 10, 5));
    expect(c.starCount, 2);
    expect(c.starredByNames, 'owner, visitor');
  });

  test('credential_url null atau kosong, dan field opsional yang hilang', () {
    final blank = Certification.fromJson({
      ...sampleCertificationJson,
      'credential_url': '',
    });
    final minimal = Certification.fromJson({
      'title': 'Minimal',
      'issuer': 'Penerbit',
      'category': 'cybersec',
      'issued_at': '2026-01-02',
    });

    expect(blank.hasCredentialUrl, isFalse);
    expect(minimal.id, isNull);
    expect(minimal.credentialUrl, isNull);
    expect(minimal.starCount, 0);
  });

  test('toJson mengirim tanggal yyyy-MM-dd dan tanpa field milik server', () {
    // DateField pada DRF menolak string datetime lengkap (2026-10-05T00:...),
    // sehingga tanpa konversi ini POST selalu gagal dengan 400.
    final json = Certification.fromJson(sampleCertificationJson).toJson();

    expect(json, {
      'title': 'Meta Backend Developer',
      'issuer': 'Coursera',
      'category': 'swe',
      'issued_at': '2026-10-05',
      'credential_url': 'https://coursera.org/verify/abc',
    });
  });
}
