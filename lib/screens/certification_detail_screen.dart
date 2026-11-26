import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/widgets/detail_section.dart';

/// Detail sebuah sertifikasi: seluruh field yang dikirim server.
class CertificationDetailScreen extends StatelessWidget {
  const CertificationDetailScreen({required this.certification, super.key});

  final Certification certification;

  @override
  Widget build(BuildContext context) {
    final certification = this.certification;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          certification.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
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
              if (certification.id != null)
                DetailSection(
                  title: 'ID',
                  child: SelectableText(certification.id!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
