Nama : Rania Aqila

NPM : 2506623282

Kelas : PBP C

## Backend & Deployment Links

* **Backend Repository (Django):** [`https://github.com/<username>/myportfolio](https://github.com/niaishere-code/myportofolio)`
* **Deployment (PWS):** [`https://rania-aqila51-myportofolio.pws.cs.ui.ac.id](https://rania-aqila51-myportofolio.pws.cs.ui.ac.id)`

### Ringkasan Endpoint API yang Diintegrasikan

| Method | Endpoint | Autentikasi | Keterangan |
| --- | --- | --- | --- |
| `GET` | `/api/v1/projects/` | Publik | Mengambil seluruh daftar proyek portofolio |
| `POST` | `/api/v1/projects/` | `Authorization: Token <key>` | Menambahkan proyek baru |
| `PATCH` | `/api/v1/projects/<id>/` | `Authorization: Token <key>` | Memperbarui data proyek yang sudah ada |
| `DELETE` | `/api/v1/projects/<id>/` | `Authorization: Token <key>` | Menghapus proyek dari server (`204 No Content`) |
| `GET` | `/api/v1/experiences/` | Publik | Mengambil seluruh daftar riwayat *experience* |
| `POST` | `/api/v1/experiences/` | `Authorization: Token <key>` | Menambahkan *experience* baru |
| `PATCH` | `/api/v1/experiences/<id>/` | `Authorization: Token <key>` | Memperbarui data *experience* yang sudah ada |
| `DELETE` | `/api/v1/experiences/<id>/` | `Authorization: Token <key>` | Menghapus *experience* dari server (`204 No Content`) |
| `POST` | `/api/v1/auth/token/` | Publik | Menukar kredensial akun Django menjadi *auth token* |
| `POST` | `/api/v1/auth/logout/` | `Authorization: Token <key>` | Menghapus token sesi aktif di server (`204 No Content`) |

### Langkah Menjalankan Aplikasi

1. **Clone repositori dan pasang dependencies:**
   ```bash
   git clone [https://github.com/](https://github.com/)niaishere-code/myportofolio_mobile.git
   cd myportofolio_mobile
   flutter pub get
   ```

2. **Generate kode serialisasi JSON (`*.g.dart`):**
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```

3. **Jalankan aplikasi dengan konfigurasi `API_BASE_URL`:**
   * **Google Chrome (Backend Django Lokal):**
     ```bash
     flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
     ```
   * **Emulator Android (Backend Django Lokal — default `http://10.0.2.2:8000`):**
     ```bash
     flutter run
     ```
   * **Terhubung ke Backend PWS (Production):**
     ```bash
     flutter run -d chrome --dart-define=API_BASE_URL=https://rania-aqila51-myportofolio.pws.cs.ui.ac.id
     ```

4. **Verifikasi formatting, static analysis, dan testing:**
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```
    
-------------------------------------

### Tugas 7

**Refleksi**
1. Widget tree adalah struktur hierarki yang merepresentasikan seluruh elemen user interface di sebuah aplikasi Flutter yang mana mengcangkup mulai dari teks, tombol, ikon, hingga padding dan layout. Sebuah tree memiliki struktur "bercabang" mulai dari 1 root paling atas hingga leaf berupa elemen paling terakhir. Parent membungkus child lewat properti child atau children kemudian menentukan constraints (min/max lebar & tinggi) utk child yang kemudian child tsb menentukan ukurannya sendiri di dalam rentang batasan tersebut, dan memberitahu kembali ke parentnya untuk kemudian parent memposisikan childnya. Selain itu, parent (eg MaterialApp & Theme) mewariskan konfigurasi desain, skema warna, arah teks, dan sistem navigasi ke seluruh widget keturunannya melalui BuildContext.

2. List widget yang digunakan:

    *Widget Bawaan Flutter*
- MaterialApp: Root widget yang membungkus aplikasi dengan standar Material Design, mengatur judul aplikasi, tema warna, dan halaman utama
- Scaffold: Kerangka halaman Material Design untuk AppBar, body, dan Snackbar
- AppBar: header di atas halaman yang menampilkan judul aplikasi dan tombol aksi
- Padding: Memberi jarak di sekeliling child 
- Column / Row: Menyusun children secara vertikal dari atas ke bawah / horizontal dari kiri ke kanan
- SizedBox: Spasi atau ukuran tetap antar-widget
- Center: Menempatkan widget child di tengah area yang disediakan oleh parentnya
- GridView: Menampilkan elemen secara grid
- Card: Kartu dan baris item yang membungkus informasi pada InfoCard
- Container: Mengatur lebar, padding, dan tata letak elemen di dalamnya
- Material: Memberi permukaan Material (warna, elevation, borderRadius) pada ItemCard
- Inkwell: Membuat area ItemCard bisa diclick dan memberi efek ripple
- Icon: Menampilkan ikon vektor 
- Text:	Menampilkan teks dengan TextStyle
- Snackbar: Menampilkan notifikasi di bagian bawah layar yang dipanggil melalui ScaffoldMessenger
- SingleChildScrollView: membungkus body agar dapat discroll dan tidak overflow di layar kecil.
- FittedBox: Mengecilkan teks content di InfoCard agar fit dengan ukuran box
- Divider: Garis pemisah antara text (data diri dan deskripsi ketika click icon profile)
- IconButton: Button ikon info di AppBar yang memanggil _showProfileDialog
- TextButton: Botton “Tutup” di dialog yang memanggil Navigator.of(context).pop()
- AlertDialog: Menampilkan dialog profil (judul, konten, actions) lewat fungsi showDialog

    *Custom Widget*
- MyApp: StatelessWidget utama aplikasi yang mengonfigurasi skema warna berbasis Colors.indigo dan menentukan MyHomePage sebagai layar pembuka
- MyHomePage: StatelessWidget yang membangun struktur halaman utama menu portofolio beserta daftar kartu identitas dan tombol aksi.
- InfoCard: StatelessWidget kartu informasi untuk menampilkan identitas pemilik portofolio (NPM, Name, dan Class) secara terstruktur
- ItemCard: StatelessWidget kartu tombol menu portofolio yang menampilkan ikon, label aksi, warna latar berbeda, dan memicu SnackBar saat ditekan

3. MaterialApp adalah widget konfigurasi tingkat aplikasi yang mengimplementasikan Material Design, umumnya digunakan sebagai root widget karena menyediakan berbagai pengaturan utama yang dibutuhkan oleh aplikasi secara keseluruhan seperti
- home -> menentukan halaman yang pertama kali ditampilkan ketika aplikasi dijalankan
- theme dan darkTheme -> menentukan tampilan visual aplikasi (e.g. warna, jenis tulisan)
- routes dan initialRoute -> mengatur perpindahan antarhalaman dalam aplikasi
- menyediakan konfigurasi aplikasi -> mengatur informasi seperti judul aplikasi, bahasa, dan konfigurasi navigasi

4. StatelessWidget digunakan ketika data yang tampilan bersifat statis, ditentukan oleh data dari constructor seperti label, ikon, header, layout statis, dll. Sedangkan StatefulWidget digunakan ketika UI harus berubah karena data yang diinput yang berubah / reaktif terhadap interaksi pengguna seperti counter, toggle, checkbox, TextEditingController, hasil async fetch data, dll. Berikut adalah perbedaan mereka:

    *StatelessWidget*
- Data bersifat immutable (tetap), seluruh properti bertipe final
- Memiliki satu class & override build
- Rebuild hanya saat parent memberi data baru
- Memiliki lifecycle berupa konstruktor → build()


    *StatefulWidget*
- Data bersifat mutable (dapat berubah), memiliki objek State terpisah
- Memiliki dua class: widget + State
- Rebuild saat parent rebuild atau setState() dipanggil
- Memiliki lifecycle lengkap (createState(), initState(), didUpdateWidget(), dll)


5. BuildContext adalah objek referensi (handle) yang merepresentasikan lokasi sebuah widget di dalam widget tree dimana setiap widget dalam tree memiliki instance BuildContext-nya masing-masing. Dengan mengetahui lokasi, sebuah widget dapat mengakses informasi atau layanan yang disediakan oleh widget-widget parentnya seperti mengambil konfigurasi dan mengakses fungsi yang disediakan oleh widget lain. Di dalam metode build, ia dapat digunakan untuk (contohnya dalam projek ini):
- Theme.of(context).colorScheme.primary di AppBar -> mengambil warna utama tema yang didefinisikan pada MaterialApp
- ScaffoldMessenger.of(context)..showSnackBar(...) di ItemCard -> menemukan Scaffold terdekat dan menampilkan pesan SnackBar
- MediaQuery.of(context).size.width di dalam InfoCard -> memperoleh lebar layar perangkat

6. Hot reload merupakan fitur Flutter untuk memperbarui kode program dan langsung melihat perubahan pada aplikasi tanpa harus menjalankan ulang seluruh aplikasi dari awal (memasukkan perubahan kode ke dalam Dart Virtual Machine (VM) yang sedang berjalan), sedangkan Hot Restart menjalankan ulang aplikasi Flutter dari awal pada lingkungan aplikasi yang sama (menghapus dan menginisialisasi ulang state Dart aplikasi). Kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart apabila:
- Mengubah kode di dalam fungsi main() atau metode initState() pada StatefulWidget
- Mengubah nilai variabel global, variabel bertipe static, atau initializer final/const global
- Mengubah tipe widget (e.g mengubah StatelessWidget menjadi StatefulWidget)
- Mengubah enum menjadi class biasa, atau mengubah deklarasi tipe generik.


**Deklarasi AI**

Sebagian besar arsitektur dan implementasi utama pada proyek myportofolio_mobile untuk memenuhi seluruh requirement tugas 7 dikerjakan secara mandiri tanpa AI, mengingat penjelasan di tutorial sudah jelas dan digunakan sebagai basis dalam pengerjaan tugas 7, meliputi:
- Pemisahan halaman utama MyHomePage sebagai StatelessWidget ke dalam berkas lib/menu.dart
- Konfigurasi MaterialApp dan skema warna utama pada berkas lib/main.dart.   
- Pembuatan 3 kartu identitas (InfoCard) yang memuat data NPM (2506623282), nama (Rania Aqila), dan kelas (PBP C).
- Perubahan warna item
- Implementasi komponen dasar ItemHomepage, ItemCard, tata letak GridView.count, serta mekanisme umpan balik SnackBar interaktif saat tombol ditekan

Pada tugas ini, Gemini (Google) digunakan secara terbatas sebagai asisten code review untuk memeriksa kesesuaian checklist tugas, memberikan saran penyempurnaan tata letak UI/UX untuk mendapatkan full point sesuai rubrik.

Prompt:
Berikan rekomendasi peningkatan UI/UX dan interaktivitas yang relevan untuk aplikasi portofolio ini agar memenuhi kriteria skor maksimal tanpa mengubah MyHomePage dari StatelessWidge (dengan menyertakan rubrik penilaian)

Jawaban AI:
Dari sesi brainstorming, AI memberikan beberapa opsi peningkatan antarmuka—mulai dari penambahan section baru berbasis StatefulWidget untuk filter daftar proyek menggunakan ChoiceChip dan modal bottom sheet, perubahan gaya SnackBar menjadi floating, penambahan ikon di dalam InfoCard, tata letak grid 2x2 dengan 4 tombol aksi, hingga penambahan modal profil pada AppBar. 

Keterbatasan AI: 
- AI menyarankan terlalu banyak komponen tambahan sekaligus (seperti penambahan section baru berbasis StatefulWidget untuk filter daftar proyek, modifikasi desain InfoCard, hingga perubahan gaya SnackBar), yang kurang selaras dengan konsep desain halaman utama portofolio, ia tidak bisa mengevaluasi secara detail konteks projek diluar kode dari tutorial yang telah ada
- AI tidak dapat melihat proporsi tampilan aktual pada layar perangkat sehingga pilihan warna bawaan pada ItemCard perlu disesuaikan kembali agar lebih kontras dan sesuai dengan preferensi pembuat.

Implementasi mandiri:
Saya tidak mengambil seluruh ide yang diberikan oleh AI, melainkan menyeleksi hanya fitur yang selaras dengan konsep desain aplikasi portofolio saya yang ringkas, bersih, dan berfokus pada fungsi navigasi menu utama, yakni
- Tata Letak Grid 2x2 dengan 4 Tombol Aksi (ItemCard): Menambahkan tombol Lihat Skills serta membungkus halaman dengan SingleChildScrollView dan FittedBox guna mencegah RenderFlex overflow pada layar kecil.   
- Dialog Modal Info Profil pada AppBar: Menambahkan tombol ikon informasi (IconButton) di sisi kanan AppBar yang memunculkan AlertDialog berisi ringkasan identitas pemilik portofolio (Rania Aqila, 2506623282, PBP C).

Saya pun memeriksa ulang seluruh kode setelah integrasi untuk memastikan kesesuaian data, memodifikasi kembali warna setiap ItemCard agar kontras satu sama lain, serta pesan SnackBar tetap mempertahankan format wajib "Kamu telah menekan tombol [Nama Tombol]!". Selain itu, saya juga menjalankan perintah flutter analyze pada root folder proyek hingga dipastikan bersih (No issues found!), lalu menguji seluruh interaksi tombol dan modal dialog secara langsung pada aplikasi.

---------------------------------------------------------

### Tugas 8

**Refleksi**
1. Navigator.push() digunakan untuk membuka halaman baru di atas halaman yang sedang ditampilkan. Halaman sebelumnya tetap tersimpan di dalam navigation stack (di dalam memori tepat di bawahnya) sehingga pengguna dapat kembali menggunakan tombol Back. Navigator.pushReplacement() digunakan untuk membuka halaman baru sekaligus menggantikan halaman yang sedang aktif. Halaman sebelumnya dihapus dari navigation stack sehingga pengguna tidak dapat kembali ke halaman tersebut menggunakan tombol Back. Sedangkan Navigator.pop() digunakan untuk menutup halaman yang sedang aktif dan kembali ke halaman sebelumnya. Mmbuka formulir dari kartu aksi menggunakan Navigator.push() sebagaimana halaman formulir perlu dibuka tanpa menghilangkan halaman utama. Halaman utama tetap tersimpan di lapisan bawah tumpukan navigasi, sehingga pengguna dapat kembali ke halaman utama kapan saja melalui tombol Back. Sementara itu, opsi Home pada Drawer digunakan untuk mengarahkan pengguna kembali ke halaman utama sehingga dapat menggunakan Navigator.popUntil(context, (route) => route.isFirst) yang akan menghapus halaman-halaman di atas halaman pertama dari navigation stack sehingga pengguna kembali ke halaman utama serta menggunakan Navigator.pop(context) untuk menutup Drawer sebelumnya. 

2. Scaffold berfungsi sebagai kerangka utama Material Design pada setiap halaman yang menyediakan struktur seperti AppBar (bagian atas halaman yang biasanya menampilkan judul halaman serta tombol navigasi), Drawer (panel navigasi yang muncul dari sisi layar dan menyediakan menu untuk berpindah ke bagian lain aplikasi), dan body (area konten utama). Palet warna yang diadaptasi dari desain web portofolio sebelumnya didefinisikan secara terpusat di PortfolioTheme (ThemeData pada MaterialApp) dan diterapkan pada lebih dari satu halaman:   
- Warna --accent-dark (#6E1E42) digunakan sebagai warna latar AppBar serta garis tepi pada kartu identitas InfoCard dan tombol aksi ItemCard di halaman utama (MyHomePage), sekaligus digunakan kembali pada AppBar, garis tepi kolom input (InputDecoration), tombol Simpan, dan bingkai AlertDialog di halaman ProjectFormPage maupun SkillFormPage.   
- Warna latar kertas --paper (#FFF3F6) digunakan sebagai scaffoldBackgroundColor pada MyHomePage, ProjectFormPage, dan SkillFormPage, serta menjadi warna latar panel navigasi LeftDrawer.

3. Formulir pada ProjectFormPage dan SkillFormPage disusun menggunakan kombinasi SingleChildScrollView dan Column (crossAxisAlignment: CrossAxisAlignment.stretch). Tata letak vertikal satu kolom (Column) dipilih karena sesuai dengan pola pengisian formulir dari atas ke bawah pada layar perangkat seluler berorientasi potret, memudahkan pembacaan label maupun pesan kesalahan tepat di bawah masing-masing kolom, serta memastikan seluruh kolom isian dan tombol Simpan membentang selebar layar secara proporsional. Terdapat dua jenis widget yang membantu mengatur tampilan formulir:
- Widget pengatur jarak, seperti SizedBox, Padding, dan Spacer, digunakan untuk memberikan jarak antar-elemen agar formulir tidak terlihat terlalu rapat. Contohnya, SizedBox dapat memberikan jarak antara satu kolom input dengan kolom berikutnya.
- Widget penggulir, seperti SingleChildScrollView, digunakan agar seluruh konten formulir tetap dapat diakses ketika tinggi layar tidak cukup untuk menampilkan semua elemen sekaligus. Pengguna dapat menggulir layar ke bawah untuk melihat dan mengisi bagian formulir lainnya.

4. GlobalKey<FormState> digunakan sebagai identitas unik untuk mengakses dan mengelola kondisi formulir sehingga aplikasi dapat memanggil fungsi validasi pada Form. Validator merupakan fungsi yang dipasang pada widget input, seperti TextFormField, untuk memeriksa apakah nilai yang dimasukkan pengguna sudah memenuhi aturan tertentu. Jika input tidak sesuai, fungsi ini mengembalikan pesan kesalahan. Jika sesuai, fungsi mengembalikan null. validate() merupakan metode yang menjalankan seluruh fungsi validator pada field yang berada di dalam Form. Metode ini menghasilkan nilai true apabila semua input valid dan false apabila terdapat input yang tidak valid. Contoh Nilai yang Ditolak oleh Validasi:
- Pada kolom Tautan Proyek (ProjectFormPage) atau Tautan Bukti / Sertifikat (SkillFormPage), jika pengguna memasukkan teks "   " (hanya berisi spasi) atau "[github.com/niaishere-code](https://github.com/niaishere-code)" (tanpa awalan http:// atau https://), fungsi validator akan menolaknya dan memunculkan pesan kesalahan "Masukkan format URL yang valid (diawali http:// atau https://)!".
- Pada kolom Lama Pengalaman (Tahun) (SkillFormPage), jika pengguna memasukkan nilai 75 atau -2, fungsi validator akan menolaknya karena berada di luar rentang aturan 0 hingga 50 tahun.

**Deklarasi AI**
Pada tugas ini, Gemini (Google) digunakan secara terbatas sebagai asisten code review untuk memeriksa kesesuaian checklist tugas, memberikan saran penyempurnaan tata letak UI/UX untuk mendapatkan full point sesuai rubrik.

Prompt:
Sesuaikan color di web ini dengan nuansa portofolio sebelumnya serta berikan rekomendasi peningkatan UI/UX dan interaktivitas yang relevan untuk aplikasi portofolio ini agar memenuhi kriteria skor maksimal 4.0 (dengan menyertakan rubrik penilaian: Menambahkan fitur ekstra, interaktivitas, atau elemen UI/UX yang relevan di luar instruksi minggu ini)

Jawaban AI:
Dari sesi brainstorming, AI memberikan beberapa opsi peningkatan antarmuka—mulai dari penambahan Live Preview Card yang diperbarui secara real-time di atas formulir, pemilih tingkat kemahiran interaktif menggunakan ChoiceChip atau Slider, tombol sekunder Reset Form beserta SnackBar konfirmasi, input tag teknologi dinamis menggunakan InputChip pada ProjectFormPage, hingga dekorasi prefixIcon dan penghitung karakter (maxLength) pada setiap kolom input.

Keterbatasan AI: 
- AI menyarankan terlalu banyak komponen tambahan sekaligus (seperti tombol Reset terpisah, InputChip untuk daftar teknologi, serta ikon dan penghitung karakter di seluruh kolom) yang kurang selaras dengan konsep desain formulir portofolio yang ringkas dan berpotensi membuat tampilan menjadi terlalu penuh.
- Ketika awal diminta untuk menyesuaikan color dengan web portofolio sebelumnya, AI malah merombak ulang semua warnanya menjadi yang default tutorial

Implementasi mandiri:
Saya tidak mengambil seluruh ide yang diberikan oleh AI, melainkan menyeleksi hanya fitur yang selaras dengan konsep desain aplikasi portofolio saya yang ringkas, bersih, dan berfokus pada fungsi navigasi menu utama, yakni
- Live Preview Card pada SkillFormPage: Menampilkan preview kartu skill secara di bagian atas formulir yang otomatis berubah mengikuti isian nama skill, kategori, tingkat kemahiran, lama pengalaman, dan tanggal sertifikasi.
- Pemilih Tingkat Kemahiran Interaktif (ChoiceChip): Menambahkan pilihan tingkat level (Beginner, Intermediate, Advanced, Expert) yang langsung terhubung dengan badge pada Live Preview Card dan ringkasan AlertDialog.
Saya juga mengatur ulang sendiri untuk menyesuaikan tema warna dan font untuk disamakan dengan yang sudah diimlementasikan di style.css dalam web portofolio sebelumnya.

Prompt:
Mengajukan pertanyaan konseptual mengenai maksud poin checklist "Validasi dan Dialog Ringkasan" pada spesifikasi Tugas 8—khususnya cara kerja tombol Simpan dalam memanggil FormState.validate(), syarat kemunculan AlertDialog melalui showDialog(), serta fungsi tombol Tutup atau OK untuk menutup dialog dan kembali ke formulir.

Jawaban AI:
AI memecah penjelasan menjadi tiga tahapan alur kerja berdasarkan kode pada project_form.dart dan skill_form.dart:
- Pemanggilan _formKey.currentState!.validate() saat tombol Simpan ditekan untuk menjalankan seluruh fungsi validator di dalam Form secara serentak dan memunculkan pesan kesalahan merah pada kolom yang tidak valid.   
- Penempatan showDialog() berisi AlertDialog ringkasan isian secara eksklusif di dalam blok kondisi if (_formKey.currentState!.validate()) agar kotak pop-up hanya muncul setelah semua kolom lolos validasi.   
- Penggunaan Navigator.pop(context) pada tombol OK (TextButton) untuk menutup lapisan overlay AlertDialog dan mengembalikan pengguna ke halaman formulir sambil mereset ulang status formulir.   

Keterbatasan AI: 
AI hanya menjelaskan alur logika berdasarkan potongan sintaks kode tanpa dapat menguji langsung bagaimana perilaku UI saat berbagai kombinasi input salah dimasukkan secara bersamaan

Implementasi mandiri:
Saya menguji formulir secara langsung dengan berbagai skenario uji negatif (mengosongkan kolom, mengisi spasi saja, memasukkan format URL tanpa http:// atau https://, serta membiarkan tanggal kosong) untuk memastikan pesan kesalahan muncul sebelum dialog ditampilkan, lalu menguji tombol OK guna memastikan dialog tertutup dan seluruh isian formulir ter-reset dengan bersih.

Saya pun memeriksa ulang seluruh kode setelah integrasi untuk memastikan kesesuaian data, menyelaraskan palet warna pink (#FFF3F6, #6E1E42, #FF8FB1, #BFE8D4) serta tipografi (Space Grotesk dan monospace) dengan style.css web portofolio saya, serta memvalidasi seluruh aturan input (validator untuk string kosong/spasi, batas panjang karakter, rentang angka, tanggal pada showDatePicker(), dan format URL) beserta tampilan AlertDialog ringkasan. Selain itu, saya juga menjalankan perintah flutter analyze pada root folder proyek hingga dipastikan bersih (No issues found!), lalu menguji seluruh interaksi form dan tombol secara langsung pada aplikasi.

---------------------------------------------------------

### Tugas 8

**Refleksi**
1. @JsonSerializable(fieldRename: FieldRename.snake) dan @JsonKey(includeToJson: false) digunakan agar proses konversi objek Dart ke JSON dilakukan secara otomatis, konsisten, dan terpusat pada model, bukan ditulis secara manual di setiap widget. @JsonSerializable(fieldRename: FieldRename.snake) menjamin keamanan tipe data dan mengotomatiskan konversi konvensi penamaan antara camelCase di Dart, sedangkan @JsonKey(includeToJson: false) memastikan properti id yang bersifat read-only dan ditetapkan oleh server tidak ikut terkirim di dalam payload JSON saat melakukan permintaan POST. contoh bug yang dapat dicegah adalah ketika membuat entri Skill baru di Flutter dimana nilai id belum tersedia karena ditetapkan oleh server (UUIDField di Django). Jika menggunakan Map mentah secara manual ({'id': skill.id, ...}), pasangan 'id': null atau 'id': '' berisiko ikut terkirim di dalam body POST, yang dapat ditolak oleh serializer DRF dengan status HTTP 400 Bad Request.

2. build() merupakan method yang dapat dipanggil berkali-kali selama siklus hidup widget sehingga apabila pemanggilan API langsung dilakukan di dalam build(), setiap kali widget dibangun ulang, Future baru akan dibuat dan request API dapat dijalankan kembali yang mana berakibat terhadap tampilan dapat terus mengalami loading, penggunaan bandwidth dan resource menjadi tidak efisien, dan berpotensi menghasilkan data yang tidak konsisten akibat beberapa request berjalan bersamaan. Dengan menginisialisasi Future di dalam initState(), request cukup dibuat satu kali ketika widget pertama kali diinisialisasi. Selanjutnya, FutureBuilder menggunakan Future yang sama untuk mengelola tiga kondisi utama, yaitu loading, success, dan error.

Jika ApiClient hanya mengembalikan null, aplikasi akan kesulitan membedakan apakah kegagalan terjadi karena data kosong, respons tidak valid, atau kesalahan dari server. Dengan menggunakan ApiException aplikasi membawa informasi seperti HTTP status code dan pesan kesalahan sehingga penyebab error lebih mudah diidentifikasi dan widget dapat menampilkan pesan error yang sesuai kepada pengguna.

3. SessionAuthentication bersifat stateful di sisi server karena menyimpan data session dan bergantung pada session cookie yang dikelola otomatis oleh browser dan disertai validasi CSRF token pada setiap request yang mengubah data (POST, PUT, DELETE). Sebaliknya, TokenAuthentication bersifat stateless karena server tidak menyimpan session state, melainkan memvalidasi token unik yang dikirimkan secara eksplisit melalui HTTP header Authorization. myportfolio_mobile menggunakan TokenAuthentication karena aplikasi mobile berkomunikasi langsung lewat REST API berbasis JSON tanpa mekanisme browser cookie maupun CSRF token, sedangkan SessionAuthentication tetap diaktifkan pada DEFAULT_AUTHENTICATION_CLASSES di backend Django agar halaman web HTML, Django Admin, dan Browsable API DRF tetap dapat diakses menggunakan login session standar di browser.

4. Di .github/workflows/main.yaml, job build yang menggunakan reusable workflow VeryGoodOpenSource/very_good_workflows/.github/workflows/flutter.yml@v1 berperan sebagai quality gate otomatis untuk memastikan kualitas kode sebelum aplikasi di-build menjadi rilis. Di balik layar, workflow ini menginstal seluruh dependencies melalui flutter pub get, men-generate file *.g.dart karena opsi build_runner: true diaktifkan, memeriksa konsistensi formatting kode dengan dart format --output=none --set-exit-if-changed ., menjalankan static analysis lewat flutter analyze, serta mengeksekusi automated test menggunakan flutter test. Setelah seluruh pemeriksaan pada job build tersebut lulus, barulah job build_apk berjalan untuk menyiapkan environment dan dependencies, men-generate ulang file serialisasi JSON, meng-compile aplikasi menjadi release APK Android melalui flutter build apk --release --dart-define=API_BASE_URL=..., lalu meng-upload app-release.apk sebagai artifact bernama app-release-apk agar bisa diunduh langsung dari GitHub Actions.

Berkas *.g.dart tetap dimasukkan ke .gitignore meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi karena file tersebut merupakan generated code yang diturunkan secara deterministik dari file model sumber (seperti project.dart dan skill.dart), sehingga cukup file modelnya saja yang disimpan. Memasukkannya ke .gitignore dapat mencegah merge conflict pada kode boilerplate dan ketidaksinkronan antara anotasi model terbaru dan file hasil generate lama.

**Deklarasi AI**
Dalam pengerjaan tugas 8, Gemini digunakan sebagai asisten code review selama proses integrasi backend, penyusunan CI/CD pipeline, dan penyelarasan tema UI

Strategi Prompting:
Pengerjaan dilakukan bertahap per bagian—mulai dari model JSON, API client dan auth state, halaman list dan detail, proteksi login pada form, hingga CI/CD—dengan mengecek kelengkapan tiap bagian sebelum lanjut ke tahap berikutnya. Hasil kode juga selalu dicocokkan dengan alur Tutorial 10 serta kesesuaian nama variabel dan format snake_case pada backend DRF. Selain menulis kode, AI digunakan untuk membedah cara kerja dan fungsi spesifik setiap file maupun blok kode di dalam proyek (models/, services/, providers/, screens/, widgets/), membantu problem solving saat menemukan error HTTP atau navigasi, serta memahami konsep token authentication, FutureBuilder, dan CI/CD secara lebih mendalam.

Keterbatasan AI:
* AI cenderung ikut mengubah struktur, menghapus aturan validasi, atau menimpa styling komponen dari tugas sebelumnya yang sudah berjalan baik, sehingga diperlukan batasan prompt yang tegas dan pengecekan ulang pada setiap file.
* AI tidak dapat melihat langsung kode SkillSerializer di backend Django maupun URL deployment PWS, sehingga penamaan field snake_case, tipe data, dan nilai default pada model Skill berisiko tidak sinkron dan memicu error 400 Bad Request jika tidak diverifikasi manual
* AI tidak dapat menjalankan perintah lokal (build_runner, dart format, flutter analyze, flutter test) maupun menguji perilaku runtime seperti konfigurasi CORS di Chrome


Prompt:
Menyampaikan kepada AI bahwa setelah kode awal diimplementasikan dan dicek ulang secara mandiri, ditemukan kesalahan karena AI tidak dapat menyesuaikan otomatis dengan struktur data dan endpoint aktual di backend PWS (/api/v1/skills/ mengembalikan 404 karena backend menggunakan model Experience dan belum memiliki endpoint auth token).

Jawaban AI:
AI mendiagnosis tiga akar masalah integrasi: perbedaan model kedua (Experience di backend vs Skill di Flutter), penggunaan UUID serta choices spesifik pada Work dan Experience, dan penguncian SessionAuthentication tanpa endpoint login/logout token. AI kemudian memberikan pembaruan api_views.py dengan TokenAuthentication dan view auth, pembaruan api_urls.py, serta kode Flutter pengganti yang cocok dengan serializer DRF. AI juga memandu perbaikan tiap error lanjutan—mulai dari instalasi corsheaders, pembersihan INSTALLED_APPS, penyesuaian PortfolioTheme, project_card.dart, left_drawer.dart, widget_test.dart, hingga interpretasi respons curl 400—yang seluruhnya diterapkan dan diuji mandiri hingga lolos analisis, test, dan terhubung ke PWS.

Implementasi mandiri:
Mengecek langsung deployment PWS dan menemukan error 404 pada /api/v1/skills/, respons 200 OK kosong pada /api/v1/experiences/, serta belum adanya endpoint token auth. Di backend Django, saya menginstal django-cors-headers ke .venv dan requirements.txt, menghapus duplikasi rest_framework di INSTALLED_APPS, lalu menjalankan migrasi dan push ulang ke PWS. Di sisi Flutter, saya menghapus file lama berbasis Skill, menjalankan build_runner, memperbaiki 154 error flutter analyze (menambah konstanta PortfolioTheme, menyesuaikan project_card.dart, memperbaiki auth.logout() di left_drawer.dart, dan merapikan lint), serta memperbarui test/widget_test.dart. Terakhir, hasil integrasi diverifikasi menggunakan dart format ., flutter analyze, flutter test, dan uji curl ke /api/v1/auth/token/.

Prompt:
muncul error saat analisis pada test/api_client_test.dart, sehingga saya menanyakan langsung ke AI mengapa test tersebut masih error dan apakah ada variabel yang kurang.

Jawaban AI:
AI mengidentifikasi kekurangannya bukan pada variabel yang hilang, melainkan pada penulisan literal nested generic >[ di dalam jsonEncode(...) pada baris 18 dan 167 yang memicu missing_identifier, lalu menggantinya menjadi <Object>[

Implementasi mandiri:
Menerapkan perbaikan tersebut pada test/api_client_test.dart, lalu melakukan pengecekan ulang secara mandiri terhadap seluruh file CRUD dan test yang diperbarui. Setelah memastikan semua perubahan sesuai, saya memverifikasi ulang dengan dart format ., flutter analyze, dan flutter test hingga seluruh pengujian lulus tanpa error sebelum di-commit dan di-push ke GitHub.