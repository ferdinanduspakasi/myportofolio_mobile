# MyPortfolio Mobile

[![CI tugas-9](https://github.com/ferdinanduspakasi/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=tugas-9)](https://github.com/ferdinanduspakasi/myportofolio_mobile/actions/workflows/main.yaml?query=branch%3Atugas-9)

Aplikasi portofolio pribadi berbasis Flutter untuk mata kuliah Pemrograman Berbasis Platform. Modul Experience dan Education terhubung ke Django REST Framework (DRF).

## Fitur

- Beranda menampilkan identitas pemilik dan menyediakan akses ke Experience dan Education lewat kartu aksi dan drawer.
- Daftar dan detail Education tersedia tanpa login. Daftar mendukung tarik untuk memuat ulang, tombol **Retry** ketika gagal, dan pesan saat data kosong.
- Formulir Education memvalidasi masukan dan menampilkan pratinjau URL logo. Penyimpanan memerlukan token dan akun pemilik portofolio. Setelah berhasil, entri langsung tampil di daftar.
- Jika API mengembalikan HTTP 401 saat menyimpan, aplikasi menghapus token lokal dan meminta login ulang sambil mempertahankan isian. Logout meminta server mencabut token dan mengakhiri sesi lokal.
- Filter jenjang di daftar Education. **Semua jenjang** mengembalikan tampilan lengkap. Mengganti pilihan memakai data yang sudah dimuat sehingga tidak menambah permintaan API.

## Menjalankan Proyek

Gunakan Flutter stable dengan Dart yang memenuhi batas SDK `^3.13.7` pada `pubspec.yaml`. Siapkan emulator atau perangkat Android, atau Chrome untuk Flutter Web.

```sh
git clone --branch tugas-9 https://github.com/ferdinanduspakasi/myportofolio_mobile.git
cd myportofolio_mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

### Jalankan dengan backend PWS

Jalankan perintah berikut dengan perangkat atau emulator Android yang aktif. Daftar Education bisa langsung dibuka tanpa kredensial.

```sh
flutter run --dart-define=API_BASE_URL=https://ferdinandus-pakasi-myportofolio.pws.cs.ui.ac.id
```

Untuk memakai APK yang sudah dibangun, buka run branch `tugas-9` yang sukses, unduh artefak **app-release-apk**, lalu ekstrak `app-release.apk` dari ZIP. APK CI memakai variabel repositori `API_BASE_URL` jika diatur, dengan PWS sebagai nilai bawaan. [GitHub Actions untuk tugas-9](https://github.com/ferdinanduspakasi/myportofolio_mobile/actions/workflows/main.yaml?query=branch%3Atugas-9)

### Jalankan dengan backend lokal

Klon repositori Django, aktifkan virtual environment Python, dan pastikan lingkungan backend menggunakan `PRODUCTION=False`. [Repositori backend Django](https://github.com/ferdinanduspakasi/myportofolio)

Dari direktori Django, siapkan database lalu jalankan server.

```sh
python -m pip install -r requirements.txt
python manage.py migrate
# Jalankan jika belum punya akun superuser lokal untuk menguji penyimpanan.
python manage.py createsuperuser
python manage.py runserver
```

Dari direktori Flutter, jalankan salah satu perintah sesuai target.

```sh
# Emulator Android memakai http://10.0.2.2:8000 dari konfigurasi bawaan.
flutter run

# Chrome pada komputer yang sama dengan backend Django.
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

### Verifikasi Education

1. Tanpa login, buka **Lihat Pendidikan** dari beranda atau **Education** dari drawer. Buka salah satu entri untuk melihat detail. Ganti filter jenjang dan kembalikan ke **Semua jenjang**. [Endpoint Education publik di PWS](https://ferdinandus-pakasi-myportofolio.pws.cs.ui.ac.id/api/v1/educations/)
2. Di backend lokal, pilih **Tambah Pendidikan**, login dengan superuser, isi formulir, lalu simpan. Setelah menutup dialog konfirmasi, pastikan entri tampil di daftar sesuai filter yang aktif. Muat ulang halaman Education di situs Django untuk memastikan entri tersimpan di database.
3. Untuk menguji HTTP 401, saat masih login di Flutter, hapus token akun itu lewat admin Django lokal. Simpan formulir Education. Aplikasi akan meminta login ulang dan mempertahankan isian. Setelah login, tekan **Simpan** lagi.
4. Pilih **Logout**, lalu coba buka formulir lagi. Aplikasi akan meminta login. Daftar dan detail tetap bisa diakses sebagai pengunjung.

Jalankan pemeriksaan berikut setelah membuat berkas hasil generasi.

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

## Log Progres Mingguan

- **Tutorial 08**: Menyiapkan dasar aplikasi Flutter dan memisahkan bootstrap `main.dart` dari halaman `menu.dart`.
- **Tugas 7**: Menambahkan informasi profil, tiga kartu aksi dengan warna berbeda, dan SnackBar sesuai aksi.
- **Tutorial 09**: Menambahkan drawer, formulir proyek dengan validasi dan dialog ringkasan, navigasi, serta merapikan halaman dan widget ke direktori `screens/` dan `widgets/`.
- **Tugas 8**: Menambahkan formulir Education berdasarkan model portofolio, navigasi dari kartu dan drawer, validasi, dialog ringkasan, pemilih tanggal, serta pratinjau logo.
- **Tutorial 10** menambahkan integrasi DRF, autentikasi token, dan workflow CI/CD untuk Experience.
- **Tugas 9** menerapkan pola Tutorial 10 ke Education, menambahkan filter jenjang, dan mengaktifkan build APK rilis untuk branch `tugas-9`.

## Refleksi
### Tugas 7

1. **Apa yang dimaksud dengan widget tree dan bagaimana hubungan induk-anak bekerja?**
   Widget tree adalah hierarki widget yang menyusun antarmuka, dari root sampai daun. Induk memegang anak lewat home, body, child, atau children: induk memberi batasan ukuran, anak menentukan ukurannya sendiri, dan induk menentukan posisinya. Anak juga dapat mengambil data leluhurnya (misalnya tema) lewat BuildContext, dan ikut dibangun ulang saat induknya dibangun ulang. Di proyek ini: MyApp → MaterialApp → MyHomePage → Scaffold → AppBar + SingleChildScrollView → Column → Row (3 InfoCard) dan GridView (3 ItemCard).

2. **Widget apa saja yang digunakan dan apa fungsinya?**
   - Kerangka: MaterialApp (tema, navigasi, halaman awal), Scaffold (struktur halaman), AppBar (judul).
   - Tata letak: SingleChildScrollView (halaman dapat digulir), Column/Row (susunan vertikal/horizontal), Expanded (membagi lebar sama), IntrinsicHeight (menyamakan tinggi kartu), GridView.count (kisi 3 kolom), Padding, Center, SizedBox, Container (jarak, posisi, dan ruang isi).
   - Tampilan dan interaksi: Card (kartu profil), Material + InkWell (permukaan berwarna dan respons sentuh kartu aksi), Icon, Text, SnackBar (umpan balik singkat), AlertDialog + TextButton (konfirmasi Tambah Proyek).
   - Buatan sendiri: MyApp, MyHomePage, InfoCard, ItemCard. ItemHomepage adalah kelas model, bukan widget.

3. **Apa fungsi MaterialApp dan mengapa biasa menjadi root widget?**
   MaterialApp menyediakan fitur tingkat aplikasi Material: tema, halaman awal, Navigator/rute, ScaffoldMessenger, dan lokalisasi. Karena dibutuhkan semua halaman, ia diletakkan di akar tree agar Scaffold, AppBar, dialog, dan Theme.of(context) di bawahnya otomatis konsisten dan berfungsi.

4. **Apa perbedaan StatelessWidget dan StatefulWidget? Kapan memilihnya?**
   StatelessWidget immutable: datanya hanya properti final dari konstruktor dan tidak punya objek State. StatefulWidget punya State yang bertahan selama widget ada di tree; data diubah lewat setState yang memicu build ulang, dan siklus hidupnya mencakup initState dan dispose. Pilih StatelessWidget untuk tampilan yang hanya mencerminkan data masukan (MyHomePage, InfoCard, ItemCard), dan StatefulWidget bila widget perlu mengubah data lokal, seperti isian formulir, penghitung, atau 
   daftar proyek.

5. **Apa itu BuildContext dan mengapa penting di metode build?**
   BuildContext adalah penanda posisi widget di dalam widget tree. Lewat context, widget mencari ke atas untuk mengambil layanan dari leluhurnya: Theme.of(context), MediaQuery.of(context), ScaffoldMessenger.of(context), dan Navigator.of(context). Context di build mewakili posisi widget itu, sehingga hasilnya sesuai cabang tree-nya (misalnya ItemCard menemukan Scaffold induknya untuk SnackBar). Setelah await, context harus dicek dengan context.mounted, seperti pada _onTap.

6. **Apa itu hot reload dan apa bedanya dengan hot restart? Kapan perlu restart penuh?**
   Hot reload menyuntikkan kode Dart baru ke aplikasi yang berjalan dan membangun ulang widget tree dengan state tetap terjaga. Hot restart memuat ulang seluruh kode dan menjalankan main() dari awal, sehingga state direset. Hot restart diperlukan saat perubahan menyentuh hal yang hanya berjalan sekali: isi main(), nilai awal variabel global/static, initState, atau perubahan tipe (enum menjadi kelas, tipe generik, StatelessWidget ↔ StatefulWidget). Restart penuh (hentikan lalu flutter run) diperlukan untuk perubahan sisi native: AndroidManifest.xml, Gradle, konfigurasi iOS, ikon aplikasi, atau penambahan plugin.

### Tugas 8

1. **Apa perbedaan `Navigator.push()`, `pushReplacement()`, dan `pop()`? Bagaimana navigasi Tugas 8 bekerja?**
   `push()` menambahkan halaman baru di atas halaman aktif, `pushReplacement()` mengganti halaman teratas dengan halaman baru, sedangkan `pop()` menutup halaman teratas dan kembali ke halaman sebelumnya. Kartu **Tambah Pendidikan** memakai `Navigator.push()`, sehingga tombol Back perangkat menutup formulir dan kembali ke beranda. Opsi **Home** pada drawer memakai `pushReplacement()` untuk mengganti formulir dengan halaman utama.

2. **Bagaimana `Scaffold`, `AppBar`, dan `Drawer` menjaga konsistensi halaman?**
   Kedua halaman memakai `Scaffold` sebagai kerangka, `AppBar` untuk judul, dan komponen `LeftDrawer` yang sama untuk navigasi. Warna indigo dipakai pada halaman utama melalui warna primer tema, serta pada AppBar dan tombol Simpan formulir agar identitas visual tetap konsisten.

3. **Mengapa tata letak formulir ini dipilih untuk layar terbatas?**
   Field disusun vertikal dalam `Column`, diberi jarak dengan `Padding`, dan ditempatkan di dalam `SingleChildScrollView`. Karena itu formulir tetap dapat digulir ketika layar sempit atau ruang terlihat berkurang saat keyboard tampil. Tanggal selesai memakai `showDatePicker()` karena field tersebut bertipe tanggal.

4. **Apa peran `GlobalKey<FormState>`, validator, dan `validate()`?**
   `GlobalKey<FormState>` memberi akses ke state formulir. Saat Simpan ditekan, `validate()` menjalankan validator setiap field dan dialog hanya muncul jika semuanya lolos. Nama institusi dan bidang studi yang kosong atau hanya berisi spasi ditolak; URL logo yang bukan URL HTTP(S) juga ditolak. Memilih keyboard yang sesuai hanya membantu mengetik, tetapi tidak memastikan nilai wajib terisi atau URL benar.

### Assignment 9

1. **Mengapa memakai `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)`?**

   Model `Education` menetapkan tipe dan pemetaan nama field di satu tempat. Generator mengubah `institutionName` menjadi `institution_name`, sehingga formulir dapat mengirim nilai bertipe `Education` melalui `ApiClient`. Jika widget menyusun map sendiri dan keliru memakai `institutionName` sebagai kunci, DRF akan menganggap `institution_name` belum diisi dan mengembalikan HTTP 400. `includeToJson: false` membuat Flutter tetap bisa membaca UUID `id` serta field seperti `started_at` dari respons, sambil mengecualikannya dari payload yang dikirim untuk membuat entri.

2. **Mengapa menyimpan `Future` di `initState()` dan melempar `ApiException` untuk respons non-2xx?**

   `build()` dapat dipanggil ulang saat state UI berubah. Membuat `Future` di sana akan menjalankan GET lagi setiap kali widget dibangun ulang. Daftar Education menyimpan `Future` awal di `initState()`. Aksi **Retry**, tarik untuk memuat ulang, dan simpan dari daftar membuat permintaan baru secara sengaja. Mengganti filter cukup menyaring data dari `Future` yang sama.

   `ApiException` membawa status HTTP ke pemanggil. Daftar dapat membedakan respons sukses dengan array kosong dari permintaan yang gagal, dan formulir dapat membedakan 401 yang memerlukan login ulang dari 403 yang menunjukkan akun tidak memiliki izin. Nilai `null` akan menghilangkan informasi yang dibutuhkan UI untuk memilih respons tersebut.

3. **Mengapa Flutter memakai `TokenAuthentication` sementara Django tetap menyediakan `SessionAuthentication`?**

   `SessionAuthentication` memakai cookie sesi Django yang dikelola browser. Operasi tulis dengan sesi juga memerlukan pemeriksaan CSRF. Flutter menukar kredensial dengan token lewat `POST /api/v1/auth/token/`, menyimpannya di memori dalam `AuthState`, lalu menyertakannya pada operasi tulis dengan header `Authorization: Token <token>`. Dengan begitu, aplikasi mobile bisa memakai API tanpa mengelola cookie sesi dan token CSRF.

   DRF mencoba autentikasi token terlebih dahulu, sehingga token yang dicabut memicu 401 dan memulai alur login ulang. Autentikasi sesi tetap tersedia bagi halaman web Django yang memakai cookie. Setelah identitas diketahui, aturan izin Education tetap menentukan apakah pengguna boleh menulis.

4. **Apa yang dilakukan job `build` dan `build_apk`, dan mengapa `*.g.dart` diabaikan oleh Git?**

   Job `build` memanggil `flutter_package.yml@v2`. Workflow itu menyiapkan Flutter, memasang dependensi lewat Very Good CLI, dan menjalankan `build_runner` melalui langkah `setup`. Berikutnya, workflow memeriksa format dengan `dart format`, menjalankan `flutter analyze`, dan mengeksekusi tes dengan cakupan lewat `very_good test`. Cakupan tetap dihitung dengan ambang minimum `0`, dan `*.g.dart` dikecualikan dari laporan cakupan. [Workflow Flutter Package v2](https://github.com/VeryGoodOpenSource/very_good_workflows/blob/v2/.github/workflows/flutter_package.yml)

   Job `build_apk` menunggu `build` sukses. Di runner terpisah, job ini memasang dependensi, menjalankan generator lagi, membangun APK rilis dengan `API_BASE_URL`, lalu mengunggahnya sebagai `app-release-apk`. Berkas `*.g.dart` dapat dibuat ulang dari model dan dependensi proyek. Mengecualikannya dari Git mengurangi perubahan hasil generasi yang harus ditinjau dan menghindari berkas hasil generasi yang tertinggal saat model berubah. `analysis_options.yaml` mengecualikannya dari linting, dan kedua job tetap membuat berkas tersebut karena kompilasi memerlukan implementasi serialisasi.

## AI Disclosure
### Tugas 7
Saya menggunakan OpenAI Codex untuk membantu pengerjaan Tugas 7 ini.\
Chat link: https://chatgpt.com/s/cx_6afaac25f5c0819197fa2466c6ee6bd1 

**Hal yang dibantu**: OpenAI Codex membantu membaca soal, mengubah `main.dart` dan `menu.dart`, serta extra feature. 

**Strategi prompting**: Saya memberikan soal dan rubrik lengkap, meminta AI bekerja per checkpoint agar saya bisa commit manual di setiap tahap, dan menegaskan agar implementasi tetap mengikuti instruksi. Pada tahap akhir, pengecekan dan revisi dilakukan secara manual dan menyeluruh.

**Keterbatasan**: Ada kalanya model AI menambahkan fitur seperti tata letak responsif dan dialog konfirmasi di luar kebutuhan maupun instruksi yang dilakukan. Sehingga perlu direvert. Ini menunjukan pengecekan dan revisi secara manual dan menyeluruh tetap perlu dilakukan.

### Tugas 8

Saya menggunakan OpenAI Codex untuk membantu pengerjaan Tugas 8 ini.\
Chat link: https://chatgpt.com/s/cx_6b0321740a648191b6b07f4c2038ae53 

**Hal yang dibantu**: Implementasi formulir Education, navigasi, validasi, pratinjau logo, dan widget tests

**Strategi prompting**: Saya memberikan instruksi dan rubrik Tugas 8, meminta implementasi mengikuti Tutorial 09 tanpa improvisasi, serta meminta riwayat commit bertahap. README dan extra feature saya tunda sampai tahap berikutnya. Setelah itu, saya meminta pratinjau logo sebagai extra feature.

**Keterbatasan dan pemeriksaan manual**: Widget tests menemukan overflow setelah kartu pendidikan ditambahkan serta ketidakcocokan simulasi tombol Back; layout dan pengujian kemudian diperbaiki. Pemeriksaan screenshot juga menunjukkan bahwa URL halaman berkas Wikipedia berformat SVG tidak dapat dimuat oleh pratinjau gambar saat ini. Pratinjau menampilkan pesan gagal-muat untuk URL atau format gambar yang tidak dapat dirender. Saya menjalankan `flutter analyze` dan widget tests setelah perbaikan; hasil terakhir tidak menemukan isu dan seluruh 11 test lulus.

### Tugas 9

Saya menggunakan OpenAI Codex untuk membantu pengerjaan Tugas 9 ini.\
Chat link: https://chatgpt.com/s/cx_6b0d8264922c819184b97ab103ea2480 

**Hal yang dibantu**: OpenAI Codex membantu membaca rubrik dan Tutorial 10, memeriksa kontrak serializer Django, serta mengimplementasikan model Education, integrasi API, daftar dan detail, pengiriman formulir, CI/CD, filter jenjang, dan tes. Codex juga menyiapkan draf README berdasarkan kode dan hasil verifikasi.

**Strategi prompting**: Saya memberikan instruksi dan rubrik, menunjuk Experience sebagai acuan, lalu meminta pengerjaan bertahap di branch `tugas-9`. Saya meminta perubahan tes masuk commit terpisah, memilih filter jenjang sebagai fitur ekstra yang kecil, dan menunda README hingga implementasi selesai. Saya juga mengizinkan deploy perubahan autentikasi Django ke PWS dan meminta commit README dilakukan secara manual.

**Keterbatasan dan pemeriksaan manual**: Implementasi awal dari Codex mencampur Flutter Material dengan `material_ui`. Tes widget menemukan kegagalan lokalisasi, lalu impor diselaraskan dengan paket yang dipakai proyek. Tes alur simpan juga menemukan callback `setState` yang mengembalikan `Future`. Callback diubah agar hanya mengganti referensi `Future` secara sinkron, dengan penantian respons HTTP di luar callback. Kedua masalah muncul saat widget dijalankan, meskipun hasil analisis statis bersih.

Setelah perbaikan, Codex menjalankan pemeriksaan format, `flutter analyze`, 13 tes Flutter, dan 21 tes API Django. Uji integrasi dengan basis data lokal sementara memverifikasi penyimpanan, pembacaan ulang, dan penolakan token setelah logout. Pemeriksaan PWS memverifikasi HTTP 200 untuk GET publik dan HTTP 401 untuk POST dengan token tidak valid. Tes filter juga memastikan daftar dapat dikembalikan ke semua jenjang tanpa GET tambahan.
