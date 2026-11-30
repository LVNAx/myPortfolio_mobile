import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/detail_section.dart';
import 'package:provider/provider.dart';

/// Detail sebuah proyek. Gambar hanya ditampilkan bila server mengirim URL-nya.
class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({required this.project, super.key});

  final Project project;

  String get _category => project.categoryDisplay.isNotEmpty
      ? project.categoryDisplay
      : project.category;

  String get _period =>
      '${project.startedAt} - ${project.endedAt ?? 'Present'}';

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final apiClient = context.read<ApiClient>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          project.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              if (project.thumbnailUrl.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    apiClient.resolveUrl(project.thumbnailUrl),
                    height: 200,
                    fit: BoxFit.cover,
                    // Placeholder berukuran tetap saat gambar gagal dimuat.
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(
                          height: 200,
                          child: Center(
                            child: Icon(Icons.broken_image_outlined, size: 48),
                          ),
                        ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Text(
                  project.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              Text('${project.role} - $_category'),
              Text(_period),
              DetailSection(
                title: 'Description',
                child: Text(project.description),
              ),
              if (project.highlightList.isNotEmpty)
                DetailSection(
                  title: 'Highlights',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final highlight in project.highlightList)
                        Text('• $highlight'),
                    ],
                  ),
                ),
              DetailSection(
                title: 'Tech Stack',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final tech in project.techList)
                      Chip(label: Text(tech)),
                  ],
                ),
              ),
              if (project.liveUrl.isNotEmpty)
                DetailSection(
                  title: 'Live URL',
                  child: SelectableText(project.liveUrl),
                ),
              if (project.githubUrl.isNotEmpty)
                DetailSection(
                  title: 'GitHub',
                  child: SelectableText(project.githubUrl),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
