import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:provider/provider.dart';

/// Menjalankan permintaan ke backend yang membutuhkan login.
///
/// Urutannya: pastikan pengguna sudah login ([ensureLoggedIn]), jalankan
/// [request] dengan token sesi, lalu tangani galatnya:
/// - **401**: token ditolak server, sesi lokal diakhiri dan pengguna diminta
///   login ulang;
/// - status lain: SnackBar berisi kode dan pesan ramah dari server;
/// - tanpa koneksi: SnackBar pesan umum.
///
/// Mengembalikan hasil [request], atau null bila dibatalkan atau gagal (galat
/// sudah ditampilkan). [onBusyChanged] dipanggil dengan `true` saat permintaan
/// mulai dan `false` saat selesai, mis. untuk menampilkan spinner.
Future<T?> runAuthenticated<T>(
  BuildContext context,
  Future<T> Function(String token) request, {
  void Function(bool busy)? onBusyChanged,
}) async {
  // Objek yang dibutuhkan setelah await diambil sekarang, selagi context valid.
  final auth = context.read<AuthState>();
  final messenger = ScaffoldMessenger.of(context);

  void show(String message) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  if (!await ensureLoggedIn(context)) return null;
  if (!context.mounted) return null;
  final token = auth.token;
  if (token == null) return null;

  onBusyChanged?.call(true);
  try {
    return await request(token);
  } on ApiException catch (e) {
    if (e.statusCode == 401) {
      await auth.logout();
      show('Session expired. Please log in again.');
      if (context.mounted) await ensureLoggedIn(context);
    } else {
      show('Failed (${e.statusCode}): ${e.userMessage}');
    }
  } on http.ClientException {
    show('Cannot reach the server. Check your connection.');
  } finally {
    if (context.mounted) onBusyChanged?.call(false);
  }
  return null;
}
