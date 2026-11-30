import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/screens/certification_detail_screen.dart';
import 'package:myportofolio_mobile/screens/certification_form_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/async_list_body.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Daftar sertifikasi dari backend Django (terbaru lebih dulu). Daftar bisa
/// dilihat tanpa login. Tombol tambah meminta login lebih dulu.
class CertificationListScreen extends StatefulWidget {
  const CertificationListScreen({super.key});

  @override
  State<CertificationListScreen> createState() =>
      _CertificationListScreenState();
}

class _CertificationListScreenState extends State<CertificationListScreen> {
  // Dibuat di initState, bukan di build(), supaya request HTTP tidak dikirim
  // ulang setiap widget dibangun ulang.
  late Future<List<Certification>> _certificationsFuture;

  @override
  void initState() {
    super.initState();
    _certificationsFuture = context.read<ApiClient>().getCertifications();
  }

  Future<void> _reload() async {
    final future = context.read<ApiClient>().getCertifications();
    setState(() {
      _certificationsFuture = future;
    });
    await future.catchError((_) => <Certification>[]);
  }

  // Form menggantikan layar ini (bukan menumpuk), dan setelah berhasil form
  // membuka daftar baru yang langsung memuat entri terbaru.
  Future<void> _openForm() async {
    if (!await ensureLoggedIn(context)) return;
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const CertificationFormScreen()),
    );
  }

  // Detail menutup dengan hasil true setelah sertifikasi dihapus; daftar lalu
  // memuat ulang agar entri itu hilang.
  Future<void> _openDetail(Certification certification) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CertificationDetailScreen(certification: certification),
      ),
    );
    if (deleted ?? false) await _reload();
  }

  Widget _buildItem(BuildContext context, Certification certification) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.workspace_premium)),
        title: Text(
          certification.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          '${certification.issuer} - ${certification.categoryLabel}\n'
          '${certification.issuedAtText}',
        ),
        isThreeLine: true,
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _openDetail(certification),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'View Certifications',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add Certification',
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: AsyncListBody<Certification>(
            future: _certificationsFuture,
            onRefresh: _reload,
            itemBuilder: _buildItem,
            errorTitle: 'Failed to load certifications',
            emptyMessage: 'No certifications found.',
            // Ruang di bawah agar item terakhir tidak tertutup tombol tambah.
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          ),
        ),
      ),
    );
  }
}
