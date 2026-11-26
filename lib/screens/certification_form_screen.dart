import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/certification.dart';
import 'package:myportofolio_mobile/screens/certification_list_screen.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/utils/date_format.dart';
import 'package:myportofolio_mobile/utils/validators.dart';
import 'package:myportofolio_mobile/widgets/authenticated_request.dart';
import 'package:myportofolio_mobile/widgets/certification_summary_dialog.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Formulir tambah sertifikasi yang dikirim ke backend Django lewat `POST`.
///
/// Kolomnya mengikuti `CertificationSerializer`. Mengirim data membutuhkan
/// login, sehingga [runAuthenticated] meminta login lebih dulu bila perlu.
///
/// Berupa StatefulWidget karena menyimpan isian, kategori, tanggal terpilih,
/// dan status mengirim.
class CertificationFormScreen extends StatefulWidget {
  const CertificationFormScreen({super.key});

  @override
  State<CertificationFormScreen> createState() =>
      _CertificationFormScreenState();
}

class _CertificationFormScreenState extends State<CertificationFormScreen> {
  static const _defaultCategory = CertificationCategory.swe;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _issuerController = TextEditingController();
  final _dateController = TextEditingController();
  final _urlController = TextEditingController();

  CertificationCategory _category = _defaultCategory;
  DateTime? _issuedAt;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    _dateController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // lastDate hari ini: sertifikat tidak mungkin terbit di masa depan.
    final picked = await showDatePicker(
      context: context,
      initialDate: _issuedAt ?? now,
      firstDate: DateTime(1990),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      _issuedAt = picked;
      _dateController.text = formatIsoDate(picked);
    });
  }

  Certification _buildCertification() {
    final url = _urlController.text.trim();
    return Certification(
      title: _titleController.text.trim(),
      issuer: _issuerController.text.trim(),
      category: _category,
      issuedAt: _issuedAt!,
      credentialUrl: url.isEmpty ? null : url,
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final apiClient = context.read<ApiClient>();
    final certification = _buildCertification();

    // Status mengirim berakhir sebelum dialog sukses muncul, sehingga spinner
    // tidak ikut berputar di belakang dialog.
    final created = await runAuthenticated(
      context,
      (token) => apiClient.createCertification(certification, token: token),
      onBusyChanged: (busy) {
        if (mounted) setState(() => _isSubmitting = busy);
      },
    );
    if (created == null || !mounted) return;

    final viewList = await showDialog<bool>(
      context: context,
      builder: (_) => CertificationSummaryDialog(certification: created),
    );
    if (!mounted) return;

    if (viewList ?? false) {
      // Daftar baru memuat ulang dari server sehingga entri yang baru dibuat
      // langsung muncul; formulir diganti, bukan ditumpuk.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const CertificationListScreen(),
        ),
      );
    } else {
      _resetForm();
    }
  }

  // reset() hanya mengosongkan kolom teks; kategori dan tanggal disimpan di
  // variabel state sehingga dikembalikan secara manual.
  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _category = _defaultCategory;
      _issuedAt = null;
    });
  }

  InputDecoration _decoration(String label, String hint, IconData icon) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
    );
  }

  Widget _requiredTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String fieldName,
  }) {
    return TextFormField(
      controller: controller,
      textInputAction: TextInputAction.next,
      decoration: _decoration(label, hint, icon),
      validator: (value) => validateRequiredText(value, fieldName: fieldName),
    );
  }

  Widget _categoryField() {
    return DropdownButtonFormField<CertificationCategory>(
      // isExpanded mencegah overflow saat label kategori panjang.
      isExpanded: true,
      initialValue: _defaultCategory,
      decoration: _decoration('Kategori', '', Icons.category_outlined),
      items: [
        for (final category in CertificationCategory.values)
          DropdownMenuItem(value: category, child: Text(category.label)),
      ],
      onChanged: (value) {
        setState(() => _category = value ?? _defaultCategory);
      },
    );
  }

  Widget _dateField() {
    return TextFormField(
      controller: _dateController,
      // Tanggal dipilih lewat date picker, bukan diketik.
      readOnly: true,
      onTap: _pickDate,
      decoration: _decoration(
        'Tanggal Terbit',
        'Pilih tanggal',
        Icons.event_outlined,
      ),
      validator: (value) =>
          validateRequiredDate(value, fieldName: 'Tanggal terbit'),
    );
  }

  Widget _urlField() {
    return TextFormField(
      controller: _urlController,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.done,
      decoration: _decoration(
        'Bukti Sertifikasi (opsional)',
        'https://coursera.org/verify/...',
        Icons.link,
      ),
      validator: (value) =>
          validateOptionalUrl(value, fieldName: 'Bukti sertifikasi'),
    );
  }

  Widget _buttons(ColorScheme colorScheme) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isSubmitting ? null : _resetForm,
            child: const Text('Reset'),
          ),
        ),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: _isSubmitting ? null : _save,
            child: _isSubmitting
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Add Certification Form',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        // Error muncul setelah kolom disentuh dan hilang saat isian diperbaiki.
        autovalidateMode: AutovalidateMode.onUserInteraction,
        // Scroll menjaga semua kolom dan tombol terjangkau di layar sempit
        // atau saat papan ketik tampil.
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    _requiredTextField(
                      controller: _titleController,
                      label: 'Nama Sertifikasi',
                      hint: 'Meta Backend Developer',
                      icon: Icons.workspace_premium_outlined,
                      fieldName: 'Nama sertifikasi',
                    ),
                    _requiredTextField(
                      controller: _issuerController,
                      label: 'Nama Penerbit',
                      hint: 'Coursera',
                      icon: Icons.business_outlined,
                      fieldName: 'Nama penerbit',
                    ),
                    _categoryField(),
                    _dateField(),
                    _urlField(),
                    const SizedBox(height: 8),
                    _buttons(colorScheme),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
