import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/services/api_client.dart';

/// Isi layar daftar yang datanya berasal dari sebuah [Future].
///
/// Menangani empat keadaan: loading, galat (dengan tombol Retry), daftar
/// kosong, dan daftar berisi. Daftar dapat ditarik ke bawah untuk memuat ulang,
/// termasuk saat kosong.
///
/// [future] sebaiknya dibuat di `initState` pemiliknya, bukan di `build`, agar
/// request tidak dikirim ulang setiap widget dibangun ulang.
class AsyncListBody<T> extends StatelessWidget {
  const AsyncListBody({
    super.key,
    required this.future,
    required this.onRefresh,
    required this.itemBuilder,
    required this.errorTitle,
    required this.emptyMessage,
    this.padding = const EdgeInsets.all(16.0),
  });

  final Future<List<T>> future;

  /// Dipanggil oleh tarik-untuk-refresh dan tombol Retry.
  final Future<void> Function() onRefresh;
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// Awal pesan galat, mis. `Failed to load projects`.
  final String errorTitle;
  final String emptyMessage;

  /// Jarak di sekeliling daftar; dibesarkan di bawah bila ada tombol melayang.
  final EdgeInsets padding;

  String _errorText(Object? error) {
    if (error is ApiException) return error.userMessage;
    return 'Cannot reach the server. Check your connection and API address.';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<T>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _buildError(snapshot.error);
        }

        final items = snapshot.data ?? <T>[];
        if (items.isEmpty) {
          return _buildEmpty();
        }
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: padding,
            itemCount: items.length,
            itemBuilder: (context, index) => itemBuilder(context, items[index]),
          ),
        );
      },
    );
  }

  Widget _buildError(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$errorTitle: ${_errorText(error)}',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // Daftar kosong tetap harus bisa ditarik untuk refresh, jadi dibungkus
  // SingleChildScrollView yang selalu bisa di-scroll.
  Widget _buildEmpty() {
    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: SizedBox(
              height: constraints.maxHeight,
              child: Center(child: Text(emptyMessage)),
            ),
          ),
        );
      },
    );
  }
}
