import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/certification.dart';

/// Dialog konfirmasi setelah sertifikasi berhasil dibuat di server, berisi
/// seluruh isiannya.
///
/// Menutup dengan hasil `true` bila pengguna memilih melihat daftar, dan
/// `false` bila memilih menambah lagi.
class CertificationSummaryDialog extends StatelessWidget {
  const CertificationSummaryDialog({super.key, required this.certification});

  final Certification certification;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Sertifikasi berhasil ditambahkan!'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama Sertifikasi: ${certification.title}'),
            Text('Penerbit: ${certification.issuer}'),
            Text('Kategori: ${certification.categoryLabel}'),
            Text('Tanggal Terbit: ${certification.issuedAtText}'),
            Text(
              'Bukti Sertifikasi: '
              '${certification.hasCredentialUrl ? certification.credentialUrl : '-'}',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Tambah Lagi'),
          onPressed: () => Navigator.pop(context, false),
        ),
        FilledButton(
          child: const Text('Lihat Daftar'),
          onPressed: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
