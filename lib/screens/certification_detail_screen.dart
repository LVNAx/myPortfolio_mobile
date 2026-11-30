import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/authenticated_request.dart';
import 'package:myportofolio_mobile/widgets/detail_section.dart';
import 'package:provider/provider.dart';

/// Detail sebuah sertifikasi: seluruh field yang dikirim server.
///
/// Tombol hapus di AppBar mengirim `DELETE` dengan token. Setelah berhasil,
/// layar ini menutup dengan hasil `true` agar daftar memuat ulang.
class CertificationDetailScreen extends StatefulWidget {
  const CertificationDetailScreen({required this.certification, super.key});

  final Certification certification;

  @override
  State<CertificationDetailScreen> createState() =>
      _CertificationDetailScreenState();
}

class _CertificationDetailScreenState extends State<CertificationDetailScreen> {
  bool _isDeleting = false;

  Future<bool> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus sertifikasi?'),
        content: Text(
          '"${widget.certification.title}" akan dihapus dari server dan '
          'tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            child: const Text('Batal'),
            onPressed: () => Navigator.pop(context, false),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _delete(String id) async {
    if (!await _confirmDelete() || !mounted) return;

    final apiClient = context.read<ApiClient>();
    final messenger = ScaffoldMessenger.of(context);
    final title = widget.certification.title;

    final deleted = await runAuthenticated(
      context,
      (token) async {
        await apiClient.deleteCertification(id, token: token);
        return true;
      },
      onBusyChanged: (busy) {
        if (mounted) setState(() => _isDeleting = busy);
      },
    );
    if (deleted != true || !mounted) return;

    Navigator.pop(context, true);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('"$title" dihapus.')));
  }

  @override
  Widget build(BuildContext context) {
    final certification = widget.certification;
    final id = certification.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          certification.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          if (id != null)
            IconButton(
              tooltip: 'Delete',
              icon: _isDeleting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
              onPressed: _isDeleting ? null : () => _delete(id),
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text(
                certification.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              Text(certification.issuer),
              DetailSection(
                title: 'Category',
                child: Text(certification.categoryLabel),
              ),
              DetailSection(
                title: 'Issued At',
                child: Text(certification.issuedAtText),
              ),
              DetailSection(
                title: 'Credential URL',
                child: certification.hasCredentialUrl
                    ? SelectableText(certification.credentialUrl!)
                    : const Text('-'),
              ),
              DetailSection(
                title: 'Stars',
                child: Text(
                  certification.starredByNames.isEmpty
                      ? '${certification.starCount}'
                      : '${certification.starCount} '
                            '(${certification.starredByNames})',
                ),
              ),
              if (id != null)
                DetailSection(title: 'ID', child: SelectableText(id)),
            ],
          ),
        ),
      ),
    );
  }
}
