import 'package:json_annotation/json_annotation.dart';
import 'package:myportofolio_mobile/utils/date_format.dart';

part 'certification.g.dart';

/// Kategori sertifikasi, sama dengan pilihan `CATEGORY` pada model Django.
///
/// [name] (`swe`, `sde`, ...) adalah kode yang dikirim dan diterima API,
/// sedangkan [label] adalah teks untuk pengguna.
enum CertificationCategory {
  swe('Software Engineering'),
  sde('Software Development'),
  dsai('Data Science and AI'),
  cybersec('Cyber Security');

  const CertificationCategory(this.label);

  final String label;
}

/// Sertifikasi yang disinkronkan dengan API Django REST Framework.
///
/// Kolomnya mengikuti `CertificationSerializer` pada backend. Field milik
/// server (id, label kategori, dan data star) tidak ikut dikirim pada body
/// `POST`.
@JsonSerializable(fieldRename: FieldRename.snake)
class Certification {
  const Certification({
    required this.title,
    required this.issuer,
    required this.category,
    required this.issuedAt,
    this.credentialUrl,
    this.id,
    this.categoryDisplay = '',
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  factory Certification.fromJson(Map<String, dynamic> json) =>
      _$CertificationFromJson(json);

  /// Ditetapkan oleh server, sehingga tidak dikirim pada body `POST`.
  @JsonKey(includeToJson: false)
  final String? id;
  final String title;
  final String issuer;
  final CertificationCategory category;

  /// Label kategori dari server; read-only.
  @JsonKey(includeToJson: false, defaultValue: '')
  final String categoryDisplay;

  /// `DateField` pada DRF hanya menerima `yyyy-MM-dd`, bukan datetime lengkap,
  /// sehingga tanggal diserialisasi dengan [formatIsoDate].
  @JsonKey(fromJson: DateTime.parse, toJson: formatIsoDate)
  final DateTime issuedAt;

  /// Opsional; server dapat mengirim `null` atau string kosong.
  final String? credentialUrl;

  @JsonKey(includeToJson: false, defaultValue: 0)
  final int starCount;
  @JsonKey(includeToJson: false, defaultValue: false)
  final bool isStarred;

  /// Nama pemberi star, dipisah koma (string, bukan list).
  @JsonKey(includeToJson: false, defaultValue: '')
  final String starredByNames;

  Map<String, dynamic> toJson() => _$CertificationToJson(this);

  String get issuedAtText => formatIsoDate(issuedAt);

  String get categoryLabel =>
      categoryDisplay.isNotEmpty ? categoryDisplay : category.label;

  bool get hasCredentialUrl => credentialUrl?.isNotEmpty ?? false;
}
