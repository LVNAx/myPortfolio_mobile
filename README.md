# Aplikasi Mobile Portofolio Pribadi
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Git](https://img.shields.io/badge/Git-F05032?style=for-the-badge&logo=git&logoColor=white)
[![CI](https://github.com/LVNAx/myPortfolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/LVNAx/myPortfolio_mobile/actions/workflows/main.yaml)

`Nama: Nugraha Kautsarrizqi Caksana`
`Kelas: PBP-B`
`NPM: 2506541250`

Aplikasi mobile portofolio pribadi yang dibangun menggunakan **Flutter (Dart)**. Aplikasi ini adalah kelanjutan dari website portofolio Django ([myPortofolio](https://github.com/LVNAx/myPortofolio)) ke ranah mobile, dan dikerjakan di repositori terpisah.

## Fitur

- Halaman menu utama berupa `StatelessWidget` (`lib/screens/menu.dart`), terpisah dari `main.dart`
- 3 **InfoCard** yang menampilkan NPM, Name, dan Class
- 5 **ItemCard** (Lihat Proyek, Tambah Proyek, Lihat Sertifikasi, Tambah Sertifikasi, Logout) dengan warna latar berbeda yang disimpan di model `ItemHomepage` (tanpa if-else berdasarkan nama tombol)
- **SnackBar** "Kamu telah menekan tombol [Nama Tombol]!" saat kartu ditekan
- **Drawer** (`LeftDrawer`) dengan menu Home, Add Project, Add Certification, View Certifications, View Projects, serta Login atau Logout sesuai status sesi. Dipasang di semua halaman, dan berpindah halaman memakai `Navigator.pushReplacement`
- **Layout**: `InfoCard` dibagi rata dengan `Expanded` dan `IntrinsicHeight`, lebar konten dibatasi 800 px agar kartu tidak melebar berlebihan di layar lebar

### Integrasi backend Django (Tutorial 10)

- **Model `Project`** (`lib/models/project.dart`) dengan `@JsonSerializable(fieldRename: FieldRename.snake)`. Kolomnya mengikuti `ProjectSerializer` pada backend (`role`, `category`, `tech_stack`, `live_url`, `github_url`, `started_at`, dan seterusnya), bukan contoh pada teks tutorial. Kode serialisasi (`project.g.dart`) dihasilkan `build_runner` dan tidak di-commit
- **`ApiClient`** (`lib/services/api_client.dart`): `getProjects`, `createProject`, `obtainToken`, dan `logout`. Respons dibaca sebagai UTF-8 (DRF mengirim `application/json` tanpa charset), dan `ApiException` punya `userMessage` agar yang tampil ke pengguna adalah pesan ramah, bukan body mentah dari server
- **Daftar proyek** (`ProjectListScreen`) memakai `FutureBuilder` + `RefreshIndicator` (tarik untuk memuat ulang), dengan keadaan loading, galat + tombol Retry, dan daftar kosong. Future dibuat di `initState`, bukan di `build`. Ketuk proyek untuk membuka **detail** (`ProjectDetailScreen`); gambar hanya tampil bila server mengirim `thumbnail_url`
- **Autentikasi token**: `AuthState` (`ChangeNotifier`) menyimpan token di memori, `LoginScreen` memvalidasi dan mengirim kredensial, dan `ensureLoggedIn()` menjadi guard. `ApiClient` dan `AuthState` disisipkan ke widget tree lewat `MultiProvider`
- **Aksi terlindungi**: Tambah Proyek (kartu dan Drawer) meminta login lebih dulu. Menekan Save juga memeriksa login lagi, dan bila server menjawab **401** sesi diakhiri lalu pengguna diminta login ulang. Kartu **Logout** dan opsi Logout di Drawer mencabut token di server, dan sesi lokal tetap berakhir walau server atau jaringan gagal
- **Form proyek** (`ProjectFormScreen`) mengirim `POST /api/v1/projects/` dengan header `Authorization: Token ...`. Kolomnya: nama, peran, kategori (dropdown), deskripsi, teknologi, tautan live dan GitHub (URL opsional), tanggal mulai dan selesai (date picker dengan aturan urutan tanggal seperti di backend). Dialog sukses menampilkan data dari respons server

### Integrasi sertifikasi (Assignment 9)

Bagian portofolio kedua yang terhubung ke API Django adalah **Certifications** (`/api/v1/certifications/`). Daftar dan detailnya bisa dilihat publik, sedangkan menambah dan menghapus butuh token.

- **Model `Certification`** (`lib/models/certification.dart`) dengan `@JsonSerializable(fieldRename: FieldRename.snake)` yang mengikuti `CertificationSerializer`. `id`, label kategori, dan data star bersifat read-only (`includeToJson: false`), dan `issued_at` dikirim sebagai `yyyy-MM-dd` karena `DateField` DRF menolak datetime lengkap
- **`ApiClient`** bertambah `getCertifications` (GET publik), `createCertification` (POST + token), dan `deleteCertification` (DELETE + token). Pemanggilan GET daftar dan POST dipakai bersama oleh proyek dan sertifikasi
- **Daftar** (`CertificationListScreen`) dan **detail** (`CertificationDetailScreen`, menampilkan seluruh field). Daftar memakai `AsyncListBody`, widget bersama dengan daftar proyek: `FutureBuilder` dengan Future di `initState`, `RefreshIndicator`, loading, galat + Retry, dan daftar kosong. Terhubung ke kartu **Lihat Sertifikasi** dan menu **View Certifications** di Drawer
- **Form** (`CertificationFormScreen`) dilindungi login (kartu, Drawer, dan saat Save) dan mengirim `POST` dengan token. Setelah berhasil muncul dialog dari data server dengan pilihan **Tambah Lagi** atau **Lihat Daftar** (daftar memuat ulang dari server, jadi entri baru langsung tampil)
- **Hapus** dari layar detail (`DELETE` dengan token), dengan dialog konfirmasi. Setelah berhasil daftar memuat ulang
- **`runAuthenticated`** (`lib/widgets/authenticated_request.dart`) menyatukan alur "pastikan login, kirim dengan token, tangani 401 dan galat" yang dipakai form proyek, form sertifikasi, dan hapus
- Penyimpanan sertifikasi di memori dari Tugas 8 (`CertificationStore`) dihapus karena data sekarang hidup di server

### Fitur dari tugas sebelumnya

- **Form sertifikasi** dari Tugas 8 tetap memakai kolom, validasi (kosong atau spasi, tag HTML, panjang, URL), dan date picker yang sama, hanya tujuannya yang berubah dari memori menjadi API
- **Logika dipisah dari tampilan**: model di `lib/models/`, serta validator dan pemformat tanggal di `lib/utils/`, dengan unit test

## Tech Stack

- Flutter & Dart
- Material 3 (`ColorScheme.fromSeed`) melalui paket `material_ui`
- `http` (jaringan), `provider` (dependency injection dan state), `json_annotation` + `json_serializable` + `build_runner` (serialisasi JSON)
- GitHub Actions untuk CI/CD

## Struktur Folder

```
lib/
├── main.dart                   # entry point, MultiProvider, MaterialApp, tema
├── config.dart                 # apiBaseUrl (dapat diganti lewat --dart-define)
├── models/
│   ├── project.dart            # Project (@JsonSerializable)
│   ├── project_category.dart   # ProjectCategory
│   └── certification.dart      # Certification (@JsonSerializable), CertificationCategory
├── services/
│   ├── api_client.dart         # ApiClient, ApiException
│   └── auth_state.dart         # AuthState (token sesi)
├── screens/
│   ├── menu.dart               # MyHomePage, InfoCard, ItemHomepage
│   ├── login_screen.dart
│   ├── project_list_screen.dart
│   ├── project_detail_screen.dart
│   ├── project_form_screen.dart
│   ├── certification_form_screen.dart
│   ├── certification_list_screen.dart
│   └── certification_detail_screen.dart
├── utils/
│   ├── date_format.dart
│   └── validators.dart
└── widgets/
    ├── async_list_body.dart    # loading, galat + Retry, kosong, dan daftar (FutureBuilder)
    ├── auth_guard.dart         # ensureLoggedIn()
    ├── authenticated_request.dart  # runAuthenticated(): login, token, dan penanganan 401
    ├── date_picker_field.dart
    ├── detail_section.dart
    ├── left_drawer.dart
    ├── project_card.dart       # ItemCard
    └── certification_summary_dialog.dart
.github/workflows/main.yaml     # CI (format, analyze, test) dan CD (build APK)
```

## Instruksi Setup

1. Clone repository ini
   ```bash
   git clone https://github.com/LVNAx/myPortfolio_mobile.git
   cd myPortfolio_mobile
   ```

2. Install dependencies
   ```bash
   flutter pub get
   ```

3. Hasilkan kode serialisasi JSON (`*.g.dart` tidak di-commit, jadi langkah ini wajib setelah clone dan setiap kali model `Project` atau `Certification` diubah)
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Cek kualitas kode (harus `No issues found!`) dan jalankan test
   ```bash
   flutter analyze
   flutter test
   ```

5. Jalankan backend Django di terminal lain. Repositori backend: [LVNAx/myPortofolio](https://github.com/LVNAx/myPortofolio) (branch `main` sudah memuat endpoint token dan CORS dari Tutorial 10, jadi `django-cors-headers` perlu terpasang lewat `pip install -r requirements.txt`)
   ```bash
   python manage.py migrate
   python manage.py runserver
   ```

6. Jalankan aplikasi. Alamat API diatur lewat `API_BASE_URL`:
   ```bash
   # Chrome / Web
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000

   # Android emulator (bawaan http://10.0.2.2:8000, alamat PC host dari dalam emulator)
   flutter run
   ```
   Untuk login, menambah, dan menghapus data, pakai akun **superuser** Django (hanya pemilik portofolio yang boleh membuat dan menghapus). Daftar proyek dan sertifikasi bisa dilihat tanpa login.

> Kalau dibuka di Chrome dengan jendela lebar, kartu menu terlihat besar karena grid 3 kolom berbentuk persegi. Kecilkan jendelanya atau pakai mode perangkat di DevTools (F12 lalu Ctrl+Shift+M) untuk tampilan ala HP.

## CI/CD

Workflow `.github/workflows/main.yaml` berjalan pada push ke `main` dan pada pull request:

- **build (CI)** memakai `very_good_workflows`: menjalankan `build_runner`, memeriksa format (`dart format`), `flutter analyze`, dan `flutter test` beserta cakupan
- **build_apk (CD)** hanya berjalan setelah `build` berhasil, memakai Flutter yang dikunci ke versi 3.44.4 (yang membuat proyek ini, supaya versi Gradle dan AGP di `android/` selalu cocok), membangun APK release, dan mengunggahnya sebagai artefak `app-release-apk` pada ringkasan eksekusi Actions. APK memakai `API_BASE_URL` bawaan (`http://10.0.2.2:8000`) kecuali ditambah `--dart-define=API_BASE_URL=<url-deploy>`


### Tugas 7

## Progress Mingguan
| Hari / Tanggal | Progress |
|---|---|
| Senin, 9 November | - |
| Selasa, 10 November | - |
| Rabu, 11 November | Menyelesaikan Tutorial 8 |
| Kamis, 12 November | - |
| Jumat, 13 November | - |
| Sabtu, 14 November | - |
| Minggu, 15 November | Mengerjakan Tugas 7: mengganti data `InfoCard` dengan identitas sendiri, menambah atribut `color` pada `ItemHomepage`, dan menulis README |

## AI Disclosure
https://claude.ai/share/9a99b95f-d395-4eb3-b0e8-c896206c9a2b --> Digunakan untuk memahami kode

1. Jelaskan apa yang dimaksud dengan widget tree pada Flutter dan bagaimana hubungan induk-anak (parent-child) bekerja antar-widget!

Widget tree itu struktur pohon dari semua widget yang menyusun tampilan aplikasi. Di Flutter hampir semuanya adalah widget, mulai dari tata letak (`Column`, `Row`), elemen visual (`Text`, `Icon`), sampai aplikasinya sendiri (`MaterialApp`). Satu widget bisa punya satu anak (`child`, seperti `Padding`, `Center`, `Card`) atau banyak anak (`children`, seperti `Column`, `Row`, `GridView`).

Nah, hubungan parent-child ini bekerja dua arah. Parent memberi **constraints** (batas ukuran) ke anaknya, anak menentukan ukurannya sendiri di dalam batas itu, lalu parent yang menentukan posisinya. Selain itu, data seperti tema juga mengalir ke bawah, misalnya `Theme.of(context)` membaca tema dari `MaterialApp` di atasnya. Pada proyek ini pohonnya kira-kira: `MaterialApp` → `MyHomePage` → `Scaffold` → `AppBar` dan `SingleChildScrollView` → `Padding` → `Column` → `Row` (tiga `InfoCard`) dan `GridView` (tiga `ItemCard`).

2. Sebutkan semua widget yang kamu gunakan dalam proyek ini dan jelaskan fungsinya masing-masing!

- `MaterialApp`: root aplikasi yang menyediakan tema Material, judul, dan halaman awal (`home`).
- `MyApp`, `MyHomePage`, `InfoCard`, `ItemCard`: widget buatan sendiri (semuanya `StatelessWidget`) yang menyusun tampilan sesuai tugasnya masing-masing.
- `Scaffold`: kerangka dasar halaman (AppBar, body, dan tempat SnackBar muncul).
- `AppBar`: bar judul di bagian atas halaman.
- `SingleChildScrollView`: membuat isi halaman bisa di-scroll supaya tidak overflow.
- `Padding`: memberi jarak di sekeliling anaknya.
- `Column` dan `Row`: menyusun anak secara vertikal dan horizontal.
- `Center`: menengahkan anaknya.
- `SizedBox`: memberi jarak kosong dengan tinggi atau lebar tertentu.
- `GridView.count`: menyusun anak dalam kisi dengan jumlah kolom tetap (3 kolom).
- `Card`: kartu dengan bayangan, dasar dari `InfoCard`.
- `Container`: kotak serbaguna untuk mengatur padding dan lebar.
- `Material`: permukaan dengan warna dan sudut membulat, tempat efek riak `InkWell` muncul.
- `InkWell`: area yang peka sentuhan, lengkap dengan efek riak dan `onTap`.
- `Text` dan `Icon`: menampilkan teks dan ikon.
- `SnackBar`: pesan singkat di bawah layar, ditampilkan lewat `ScaffoldMessenger`.

Selain itu ada `MediaQuery` yang bukan widget tampilan, tapi dipakai untuk membaca lebar layar agar lebar `InfoCard` menyesuaikan.

3. Apa fungsi dari widget `MaterialApp`? Jelaskan mengapa widget ini umumnya digunakan sebagai root widget pada aplikasi Flutter!

`MaterialApp` itu pembungkus yang menyiapkan fondasi **Material Design** untuk seluruh aplikasi: tema (`ThemeData` dan `ColorScheme`), judul aplikasi, `Navigator` untuk pindah halaman, `ScaffoldMessenger` untuk SnackBar, pengaturan lokalisasi, dan halaman awal lewat `home`. Semua widget di bawahnya bisa memakai hal-hal itu lewat `BuildContext`, contohnya `Theme.of(context)`.

Makanya `MaterialApp` umumnya jadi root. Kalo ngga pakai ini, tiap halaman harus mengurus tema, navigasi, dan SnackBar sendiri-sendiri.

4. Jelaskan perbedaan antara `StatelessWidget` dan `StatefulWidget`! Kapan kita sebaiknya memilih `StatelessWidget` dan kapan harus menggunakan `StatefulWidget`?

`StatelessWidget` itu ngga menyimpan state yang berubah. Tampilannya cuma bergantung pada properti dari konstruktor, jadi dengan masukan yang sama, `build` selalu menghasilkan tampilan yang sama. Sedangkan `StatefulWidget` punya objek `State` terpisah yang menyimpan data yang bisa berubah, dan kalo datanya diubah lewat `setState()`, Flutter akan memanggil `build` lagi untuk menggambar ulang.

Di proyek ini saya pakai `StatelessWidget` karena tampilannya statis: nama, NPM, kelas, dan tombol menu ngga berubah, dan SnackBar sudah diurus oleh `ScaffoldMessenger`. Sebaliknya, `StatefulWidget` dipilih kalo tampilan harus berubah karena interaksi atau waktu, seperti counter bawaan Flutter, isian form, checkbox, atau animasi.

5. Apa itu `BuildContext` dan mengapa penting di Flutter? Bagaimana penggunaannya di dalam metode `build`?

`BuildContext` itu penanda **posisi sebuah widget di dalam widget tree**. Dengan posisi itu, widget bisa mencari informasi dari leluhurnya (parent ke atas), seperti `Theme.of(context)` untuk tema, `MediaQuery.of(context)` untuk ukuran layar, `ScaffoldMessenger.of(context)` untuk SnackBar, dan `Navigator.of(context)` untuk pindah halaman.

Di dalam `build(BuildContext context)`, `context` adalah posisi widget itu sendiri. Pada proyek ini, `Theme.of(context).colorScheme.primary` dipakai untuk warna `AppBar` dan `MediaQuery.of(context).size.width / 3.5` untuk lebar `InfoCard`. Karena pencariannya dimulai dari `context` ke atas, yang dicari harus berada di atas posisi tersebut.

6. Jelaskan konsep hot reload di Flutter dan apa perbedaannya dengan hot restart! Kapan kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart?

**Hot reload** menyuntikkan kode Dart yang baru ke Dart VM yang sedang berjalan lalu membangun ulang widget tree, jadi perubahan tampilan langsung kelihatan dan **state tetap dipertahankan**. **Hot restart** memuat ulang seluruh kode dan menjalankan `main()` dari awal, sehingga semua state kembali ke nilai awal, tapi tetap lebih cepat daripada menjalankan ulang aplikasi dari nol.

Hot reload ngga cukup, dan harus hot restart, kalo kita mengubah `main()`, nilai awal variabel global atau field `static`, `initState`, mengubah enum, atau mengubah jenis class (misalnya `StatelessWidget` jadi `StatefulWidget`). **Full restart** (stop lalu `flutter run` lagi) diperlukan kalo kita mengubah kode native (folder `android/`, `ios/`, `web/`), menambah dependensi di `pubspec.yaml`, atau mengubah aset, izin (permission), dan konfigurasi Gradle.


### Tugas 8

## Progress Mingguan
| Hari / Tanggal | Progress |
|---|---|
| Senin, 16 November | - |
| Selasa, 17 November | - |
| Rabu, 18 November | Menyelesaikan Tutorial 9: `LeftDrawer`, `ProjectFormPage`, dialog data, navigasi tombol, dan refactor ke `screens/` dan `widgets/` |
| Kamis, 19 November | - |
| Jumat, 20 November | - |
| Sabtu, 21 November | - |
| Minggu, 22 November | - |
| Senin, 23 November | Mengerjakan Tugas 8: memilih model `Certification` dari website Django, membuat validator, halaman `CertificationFormPage`, kartu aksi dan opsi Drawer, lalu menambah model, penyimpanan di memori, halaman daftar, Batalkan, Reset, test, dan README |

## AI Disclosure
- **[Chat 1-Model: Claude Sonnet-5 High](https://claude.ai/share/77eb76f7-aa6d-4c10-a73c-860898f3eee1)** Digunakan untuk memahami dan menguasai materi mengenai navigasi, layouts, forms, dan elemen input
- **[Chat 2-Model: Claude Sonnet-5 High](https://claude.ai/share/56881d70-3dfd-4b6c-820c-6c3fbcd467d2)** sama seperti yang sebelumnya, ia digunakan untuk memahami kode
- **[Chat 3-Model: Gemini Hydrogen High](https://share.gemini.google/o6mJXwZeD2On)** sama seperti yang sebelumnya, ia digunakan untuk memahami kode


1. Jelaskan perbedaan antara `Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`. Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.

`Navigator` mengelola halaman sebagai **tumpukan (stack)**. `push()` **menambahkan** halaman baru di atas tumpukan, jadi halaman lama tetap ada di bawahnya dan pengguna bisa kembali. `pop()` **membuang** halaman paling atas sehingga pengguna kembali ke halaman di bawahnya. `pushReplacement()` **mengganti** halaman paling atas dengan halaman baru, jadi halaman lama hilang dari tumpukan dan ngga bisa dikembalikan dengan tombol Back.

Untuk membuka formulir dari kartu aksi, saya pakai `Navigator.push()` (di method `ItemHomepage.open`, `Navigator.of(context).push(MaterialPageRoute(builder: destination))`). Hasilnya halaman utama tetap di bawah formulir, sehingga tombol Back bawaan perangkat atau browser bisa kembali ke halaman utama.

Opsi Home di drawer memakai `Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MyHomePage()))`. Halaman formulir yang sedang tampil diganti dengan halaman utama yang baru. Satu hal yang saya perhatikan: kalau formulir dibuka dari kartu, di bawahnya sudah ada halaman utama, jadi setelah menekan Home akan ada dua halaman utama di tumpukan (tampilannya sama, dan tombol Back tetap kembali ke halaman utama). Sedangkan kalau formulir dibuka dari drawer, halaman utama sebelumnya yang tergantikan, jadi tumpukannya tetap rapi.

2. Bagaimana susunan `Scaffold`, `AppBar`, dan `Drawer` membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.

`Scaffold` itu kerangka standar halaman: ia menyediakan slot `appBar`, `drawer`, dan `body`, serta tempat SnackBar muncul. Karena semua halaman (utama, daftar proyek, form proyek, form sertifikasi) memakai kerangka yang sama, posisi judul, ikon menu, dan isi halaman selalu sama, dan pengguna langsung tahu cara memakainya. `Drawer` kita taruh sebagai widget terpisah, yaitu `LeftDrawer`, lalu dipasang dengan `drawer: const LeftDrawer()` di setiap halaman, jadi menu navigasinya selalu seragam dan kalau mau menambah menu cukup mengubah satu berkas.

Contoh warna tema: `Theme.of(context).colorScheme.primary` (turunan dari `Colors.indigo` di `ColorScheme.fromSeed`) dipakai sebagai warna `AppBar` di halaman utama (`screens/menu.dart`) dan di halaman form sertifikasi (`screens/certification_form.dart`), serta sebagai warna tombol Save di form tersebut. Jadi kalau seed warna di `main.dart` diganti, warna semua halaman ikut berubah.

3. Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.

Formulirnya disusun dalam satu `Column` vertikal karena kolomnya diisi berurutan dari atas ke bawah (nama, penerbit, kategori, tanggal, URL, lalu tombol Reset dan Save), dan `crossAxisAlignment.stretch` membuat semua kolom selebar layar. Widget pengatur jarak memberi ruang bernapas supaya kolom ngga menempel satu sama lain dan mudah disentuh jari: `Padding` (16 di sekeliling form), `Column(spacing: 16)` untuk jarak antar kolom, dan `SizedBox` untuk jarak tambahan sebelum tombol.

Widget penggulir, yaitu `SingleChildScrollView`, penting ketika ruang layar terbatas. Saat papan ketik muncul, `Scaffold` mengecilkan area body, sehingga kolom di bawah bisa tertutup. Karena isinya bisa di-scroll, semua kolom dan tombol Save tetap terjangkau, dan `keyboardDismissBehavior.onDrag` menutup papan ketik saat form digeser. Untuk layar lebar (misalnya Chrome), `Center` + `ConstrainedBox(maxWidth: 800)` mencegah kolom melebar berlebihan. Saya juga menguji ini lewat test dengan layar 360x640 dan papan ketik setinggi 300 px.

4. Apa peran `GlobalKey<FormState>`, `validator`, dan `validate()` saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.

`GlobalKey<FormState>` (`_formKey`) adalah "pegangan" ke state `Form`, sehingga kode di luar form (seperti tombol Save) bisa memanggil `validate()` dan `reset()`. `validator` adalah fungsi pada tiap kolom yang mengembalikan pesan error (String) kalau isiannya ditolak, atau `null` kalau valid. Saat Save ditekan, `_formKey.currentState!.validate()` menjalankan semua `validator` sekaligus, menampilkan pesan error di kolom yang bermasalah, lalu mengembalikan `true` hanya kalau semuanya valid. Baru setelah itu dialog ringkasan ditampilkan.

Contoh nilai yang ditolak: nama sertifikasi berisi spasi saja (`"     "`) ditolak dengan pesan "Nama sertifikasi tidak boleh kosong!" karena `trim()`-nya kosong. Contoh lain, di kolom bukti sertifikasi, `coursera.org` ditolak karena ngga diawali `http://` atau `https://`.

Memilih jenis input atau papan ketik saja belum cukup karena itu cuma mengubah **tampilan** papan ketik, bukan isi yang boleh masuk. `TextInputType.url` hanya menampilkan papan ketik yang ada tombol `/` dan `.com`, tapi pengguna tetap bisa mengetik `coursera.org`, menempel teks apa pun, atau mengosongkan kolom wajib. Date picker pun hanya membatasi tanggal, tapi kolom tanggal tetap harus divalidasi supaya ngga kosong. Jadi validasi tetap harus dilakukan di `validator`, sama seperti aturan di model dan form Django yang dipakai sebagai acuan.


### Assignment 9

## Progress Mingguan
| Hari / Tanggal | Progress |
|---|---|
| Senin, 23 November | Mengerjakan Tugas 8 (form sertifikasi dengan validasi, masih disimpan di memori) |
| Selasa, 24 November | Mengerjakan Tutorial 10: backend token + CORS di Django, `ApiClient`, login, guard, dan GitHub Actions |
| Rabu, 25 November | Memperbaiki CI: `build_apk` gagal karena versi Gradle dan Android Gradle Plugin, lalu Flutter di job itu dikunci ke 3.44.4 |
| Kamis, 26 November | Mengerjakan Assignment 9: sertifikasi dari API (model JSON, daftar, detail, form POST, dan hapus) |
| Jumat, 27 November | - |
| Sabtu, 28 November | - |
| Minggu, 29 November | - |
| Senin, 30 November | - |

## AI Disclosure
- **[Chat 1-Model: Claude Sonnet-5 High](https://claude.ai/share/1b3935b9-f6de-4605-8256-04eaab295759)** Digunakan untuk memahami dengan betul materi minggu ini, yaitu navigasi antar halaman, networking, serialisasi JSON, dan integrasi Flutter dengan Django, serta untuk memahami pertanyaan reflektif
- **Claude Code (model Claude Sonnet 5.5)** saya pakai untuk mengerjakan Tutorial 10 dan Assignment 9: kode integrasi API (model `Certification`, `ApiClient`, layar daftar, detail, form, dan hapus), perbaikan CI, dan draf README ini. File soal saya berikan langsung, dan pengerjaannya saya minta dipecah per commit supaya bisa saya baca dan pahami satu per satu.
- Satu hal yang saya koreksi sendiri: awalnya AI menulis puluhan test untuk setiap cabang dan status error. Menurut saya itu berlebihan dan justru terlihat seperti "AI to the max", jadi saya minta diringkas menjadi test yang benar-benar melindungi fitur (pemetaan model, format tanggal, header token, alur login lalu POST, dan penanganan 401).
- Keterbatasan AI yang ketemu: AI ngga bisa menjalankan build Android di komputer saya (SDK Android ngga terpasang), jadi kegagalan `build_apk` baru ketahuan setelah jalan di GitHub. Perbaikan pertamanya (menaikkan Gradle) juga ternyata belum cukup karena syarat versi berikutnya muncul, dan baru beres setelah versi Flutter di job itu dikunci. Jadi hasil dari AI tetap harus saya cek sendiri di lingkungan aslinya.

1. Mengapa kita menggunakan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` alih-alih mengirim objek `Map<String, dynamic>` mentah langsung dari widget? Jelaskan satu bug yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.

Kalo kita kirim `Map<String, dynamic>` mentah dari widget, nama key-nya jadi **string yang ditulis manual** di banyak tempat. Salah ketik seperti `credentialUrl` padahal API-nya `credential_url` ngga ketahuan sama compiler, dan baru ketahuan setelah server membalas 400 atau, lebih parah, field-nya diam-diam diabaikan. Dengan `@JsonSerializable(fieldRename: FieldRename.snake)`, pemetaan camelCase ke snake_case dibuat otomatis oleh `build_runner`, jadi cukup satu tempat dan kalo propertinya salah ketik di Dart, compiler yang menolak. `@JsonKey(includeToJson: false)` dipakai untuk field milik server seperti `id`, `category_display`, dan `star_count`, supaya field yang **read-only** itu ngga ikut terkirim saat POST.

Bug yang dicegah di model `Certification` saya adalah soal **tanggal**. Di Django, `issued_at` adalah `DateField` yang cuma menerima `yyyy-MM-dd`. Kalo `DateTime` langsung diubah dengan `toIso8601String()`, hasilnya `2026-10-05T00:00:00.000` dan server menjawab **400 "Date has wrong format"**, jadi POST akan selalu gagal. Di model saya, `issuedAt` dikonversi dengan `@JsonKey(toJson: formatIsoDate)`, sehingga bentuk tanggalnya dijamin sekali di satu tempat, dan ada unit test (`certification_model_test.dart`) yang mengecek kalo `toJson` menghasilkan `2026-10-05`.

2. Mengapa `Future` yang diteruskan ke `FutureBuilder` harus diinisialisasi di dalam `initState()` alih-alih langsung di dalam `build()`, dan mengapa `ApiClient` sebaiknya melempar `ApiException` daripada mengembalikan `null` pada respons HTTP non-2xx?

`build()` itu bisa dipanggil **berkali-kali**: tiap `setState`, saat Drawer dibuka atau ditutup, saat layar diputar, atau saat keyboard muncul. Kalo `future: apiClient.getCertifications()` ditulis di `build()`, setiap rebuild membuat `Future` baru, artinya **request HTTP baru** dan `FutureBuilder` kembali ke keadaan loading, jadi layar berkedip dan server dibebani request yang ngga perlu. `initState()` cuma dipanggil sekali per `State`, jadi request dikirim sekali, dan kalo mau memuat ulang kita menukar `_certificationsFuture` secara sengaja lewat `_reload()` di dalam `setState`.

Soal `ApiException`: `null` cuma bilang "gagal" tanpa alasan, bahkan bisa tertukar dengan data kosong yang valid. UI ngga bisa membedakan **401** (token ditolak, harus login ulang), **403** (bukan pemilik), **400** (ada pesan validasi per field), **404**, **500**, atau ngga ada koneksi. Dengan exception, kode pemanggil dapat membaca `statusCode` dan memutuskan: di `runAuthenticated`, 401 berarti sesi diakhiri lalu login ulang, sedangkan status lain jadi SnackBar `Failed (403): ...`. `FutureBuilder` juga langsung dapat `snapshot.hasError` untuk menampilkan pesan dan tombol Retry.

3. Bandingkan `SessionAuthentication` milik Django (dari Tutorial 04/07) dengan `TokenAuthentication` milik DRF (dari Tutorial 10). Mengapa `myportfolio_mobile` menggunakan `TokenAuthentication` sementara `SessionAuthentication` tetap diaktifkan pada backend Django?

`SessionAuthentication` mengenali pengguna lewat **cookie `sessionid`** yang dikirim browser otomatis di setiap request. Karena cookie dikirim otomatis, POST dari halaman lain bisa menumpang sesi kita, makanya butuh **token CSRF**. Sedangkan `TokenAuthentication` memakai token dari `POST /api/v1/auth/token/` yang disimpan aplikasi dan dikirim **sendiri** di header `Authorization: Token <key>`. Ngga ada cookie yang terkirim otomatis, jadi ngga ada risiko CSRF, dan token bisa dicabut dari server (logout menghapus `Token`-nya).

Aplikasi mobile ngga punya cookie jar maupun halaman Django yang menyuplai token CSRF, jadi token jauh lebih cocok. Tapi `SessionAuthentication` tetap diaktifkan karena **website Django di browser** dan halaman DRF masih memakai cookie. Di backend saya, daftarnya `[ApiSessionAuthentication, TokenAuthentication]`, sehingga satu endpoint yang sama bisa dipakai browser (sesi) dan Flutter (token). Satu catatan: view saya awalnya mengunci `SessionAuthentication` saja lewat `@authentication_classes`, jadi pengaturan global Tutorial 10 ngga berpengaruh dan harus diganti di semua view.

4. Jelaskan peran job `build` (`very_good_workflows`) dan `build_apk` dalam pipeline `.github/workflows/main.yaml` milikmu (termasuk pemeriksaan apa saja yang dijalankan `very_good_workflows` di balik layar). Mengapa berkas `*.g.dart` dimasukkan ke `.gitignore` meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?

Job **`build`** memakai `very_good_workflows` (`flutter_package.yml`) sebagai **pemeriksa kualitas**. Di balik layar ia menyiapkan Flutter, menjalankan `pub get`, lalu perintah `setup` (`build_runner`) untuk membuat `*.g.dart`, memeriksa format dengan `dart format`, menjalankan `flutter analyze`, serta `flutter test` beserta cakupan dan pengecekan `min_coverage` (saya set 0). Kalo salah satunya gagal, job merah. Job **`build_apk`** berperan sebagai **pengiriman (CD)**: ia hanya jalan setelah `build` hijau (`needs: build`), menyiapkan Flutter yang versinya saya kunci ke 3.44.4, menjalankan `pub get` dan `build_runner`, membangun `flutter build apk --release`, lalu mengunggah hasilnya sebagai artefak `app-release-apk`.

`*.g.dart` dimasukkan ke `.gitignore` karena itu **berkas turunan**: isinya sepenuhnya hasil generate dari model, jadi bisa dibuat ulang kapan saja. Kalo di-commit, setiap perubahan model menghasilkan diff besar yang ngga bermakna, rawan konflik saat merge, dan bisa **basi** kalo lupa di-generate ulang. CI ngga butuh berkas itu ada di repositori, karena langkah `build_runner` membuatnya lebih dulu sebelum `analyze`, `test`, dan `build`. Konsekuensinya, siapa pun yang clone repositori ini harus menjalankan `dart run build_runner build --delete-conflicting-outputs` dulu.
