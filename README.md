# MyPortfolio Mobile 📱

Aplikasi mobile portofolio pribadi berbasis **Flutter** yang terintegrasi dengan arsitektur data dari proyek web Django (folder `main`). Aplikasi ini dikembangkan sebagai bagian dari tugas mata kuliah **Pemrograman Berbasis Platform (CSGE602022)**, Fakultas Ilmu Komputer, Universitas Indonesia.

---

## 👤 Identitas Pemilik
- **Nama**: Hadyasalha Alina Anindya
- **NPM**: 2506620406
- **Kelas**: PBP A

---

## 🚀 Fitur Utama

### 1. Profil & Ringkasan (InfoCard)
- Menampilkan 3 kartu ringkasan identitas mahasiswa (NPM, Nama, Kelas) di bagian atas halaman menu utama.

### 2. Menu Aksi Portofolio Modular (ItemCard)
- Kartu tombol aksi navigasi dengan palet warna unik, modular, dan kontras:
  - **Lihat Portofolio** (`#1976D2` - Biru): Menampilkan informasi portofolio interaktif.
  - **Tambah Proyek** (`#00897B` - Teal): Membuka formulir pembuatan proyek baru.
  - **Tambah Edukasi** (`#E65100` - Oranye Tua): Membuka formulir riwayat pendidikan (sesuai model `Education`).
  - **Tambah Pengalaman** (`#6A1B9A` - Ungu): Membuka formulir riwayat pekerjaan/pengalaman (sesuai model `Experience`).
  - **Logout** (`#C62828` - Merah): Menampilkan notifikasi keluar sesi.
- Setiap tombol memunculkan `SnackBar` informatif ketika ditekan (*"Kamu telah menekan tombol [Nama Tombol]!"*).

### 3. Drawer Navigasi Terpadu (LeftDrawer)
- Drawer samping yang konsisten di semua halaman:
  - **Home**: Kembali ke halaman utama menggunakan `Navigator.pushReplacement()`.
  - **Tambah Proyek**: Navigasi ke formulir proyek.
  - **Tambah Edukasi**: Navigasi ke formulir edukasi.
  - **Tambah Pengalaman**: Navigasi ke formulir pengalaman.

### 4. Formulir Input Multi-Model & Validasi Komprehensif
Sesuai dengan model Django di backend (`main/models.py`):
1. **Formulir Proyek (`ProjectFormPage`)**:
   - `Nama Proyek` (wajib, max 255 karakter).
   - `Teknologi yang Digunakan` (wajib, max 255 karakter).
   - `Deskripsi Proyek` (wajib, multiline).
   - `Tautan Proyek` & `URL Gambar Proyek` (opsional, divalidasi format URL `http://` atau `https://`).
2. **Formulir Edukasi (`EducationFormPage`)**:
   - `Nama Sekolah / Institusi` (wajib, max 255 karakter).
   - `Kategori Edukasi` (Dropdown: School, University).
   - `Status Studi` (Dropdown: On Going, Finished).
   - `Deskripsi Pendidikan` (wajib, multiline).
   - `Tanggal Mulai` & `Tanggal Selesai` (`showDatePicker()`, divalidasi agar tanggal selesai tidak mendahului tanggal mulai).
   - `URL Logo / Thumbnail` (opsional, divalidasi format URL).
3. **Formulir Pengalaman (`ExperienceFormPage`)**:
   - `Judul Pengalaman / Posisi` (wajib, max 255 karakter).
   - `Kategori Pengalaman` (Dropdown: Full-Time, Part-Time, Internship, Freelance, Volunteer, Research, Organization).
   - `Status` (Dropdown: On Going, Finished).
   - `Deskripsi Pengalaman` (wajib, multiline).
   - `Tanggal Mulai & Selesai` (`showDatePicker()` dengan validasi urutan waktu).
   - `URL Thumbnail` (opsional, validasi URL).
4. **Dialog Ringkasan (`AlertDialog`)**:
   - Menampilkan seluruh isian data yang valid dalam dialog setelah tombol **Simpan** ditekan.
   - Menyediakan tombol **OK** untuk menutup dialog dan mereset isian formulir.

---

## 🛠️ Panduan Menjalankan Proyek

1. **Prasyarat**:
   - Flutter SDK (versi >= 3.13.0)
   - Dart SDK
   - Emulator Android / iOS atau Google Chrome

2. **Langkah Instalasi & Menjalankan**:
   ```bash
   # Clone repositori
   git clone <URL_REPOSITORI_ANDA>
   cd myportofolio_mobile

   # Pasang dependensi
   flutter pub get

   # Analisis kode (memastikan tidak ada issue)
   flutter analyze

   # Jalankan aplikasi (pilih device / chrome)
   flutter run
   ```

---

## 📝 Pertanyaan Reflektif

### Tugas 7

#### 1. Jelaskan apa yang dimaksud dengan *widget tree* pada Flutter dan bagaimana hubungan induk-anak (*parent-child*) bekerja antar-widget!
*Widget tree* (pohon widget) adalah struktur hierarki pohon yang merepresentasikan seluruh elemen antarmuka (UI) dalam aplikasi Flutter. Dalam Flutter, setiap komponen UI—mulai dari struktur tata letak (seperti `Scaffold`, `Container`), teks (`Text`), hingga logika padding (`Padding`)—adalah sebuah *widget*.

Hubungan *parent-child* (induk-anak) bekerja sebagai berikut:
- **Aliran Informasi ke Bawah (Props & Constraints)**: Widget induk (*parent*) membungkus satu widget anak (`child`) atau banyak widget anak (`children`). Induk meneruskan batasan ukuran (*constraints*: min/max width dan height) kepada anaknya.
- **Ukuran dan Laporan ke Atas (Geometry)**: Widget anak menentukan ukurannya sendiri berdasarkan batasan dari induk, lalu melaporkannya kembali ke induk.
- **Siklus Hidup & Re-rendering**: Jika widget induk di-rebuild (misalnya akibat perubahan state), seluruh sub-pohon anak di bawahnya akan dievaluasi ulang oleh Flutter framework untuk merender tampilan terbaru secara efisien.

---

#### 2. Sebutkan semua widget yang kamu gunakan dalam proyek ini dan jelaskan fungsinya masing-masing!
Widget yang digunakan pada proyek ini meliputi:
1. `MaterialApp`: Root widget yang mengonfigurasi tema dasar, judul aplikasi, navigasi rute, dan desain bergaya Material Design.
2. `Scaffold`: Kerangka dasar visual halaman Material Design yang menyediakan struktur standar seperti `AppBar`, `drawer`, dan `body`.
3. `AppBar`: Komponen bilah atas (*top bar*) aplikasi yang memuat judul halaman dan tombol menu drawer.
4. `Drawer` & `DrawerHeader`: Panel navigasi yang dapat ditarik dari sisi samping layar untuk navigasi antar-halaman.
5. `ListView` & `ListTile`: Widget daftar yang dapat digulir dan baris item daftar interaktif yang memiliki ikon dan teks judul navigasi.
6. `SingleChildScrollView`: Widget penggulir satu arah yang memungkinkan konten halaman tetap dapat digulir ketika ruang layar terbatas atau papan ketik muncul.
7. `Padding`: Widget untuk memberikan jarak/ruang kosong di sekeliling widget anaknya.
8. `Column`: Tata letak multi-anak yang menyusun elemen-elemen anaknya secara vertikal (atas ke bawah).
9. `Row`: Tata letak multi-anak yang menyusun elemen-elemen anaknya secara horizontal (kiri ke kanan).
10. `Center`: Menempatkan widget anak tepat di tengah ruang yang tersedia.
11. `SizedBox`: Kotak dengan ukuran tetap yang digunakan sebagai pemisah jarak (*spacer*) antar-widget.
12. `Card`: Wadah kartu bergaya Material dengan sudut melengkung dan efek bayangan (*elevation*).
13. `Container`: Wadah serbaguna untuk mengatur ukuran, margin, padding, dan dekorasi.
14. `Text`: Menampilkan teks string dengan gaya tertentu (*TextStyle*).
15. `Icon`: Menampilkan simbol grafis berbasis ikon Material Icons.
16. `GridView.count`: Menampilkan daftar kartu dalam tata letak kisi (*grid*) dengan jumlah kolom tertentu.
17. `Material`: Widget dasar Material Design yang mengatur warna latar belakang, sudut lengkung (*BorderRadius*), dan efek visual.
18. `InkWell`: Memberikan respons interaktif berupa efek gelombang sentuhan (*ripple effect*) saat widget ditekan (`onTap`).
19. `SnackBar`: Pesan notifikasi singkat yang muncul di bagian bawah layar melalui `ScaffoldMessenger`.
20. `Form` & `TextFormField`: Wadah formulir dan kolom input teks interaktif yang mendukung validasi bawaan.
21. `DropdownButtonFormField`: Komponen formulir pemilih opsi daftar tarik-turun (*dropdown*).
22. `ElevatedButton` & `OutlinedButton`: Tombol berbayang utama dan tombol bergaris luar untuk aksi pengguna (seperti Simpan dan Pemilih Tanggal).
23. `AlertDialog`: Kotak dialog pop-up untuk menampilkan ringkasan informasi setelah validasi berhasil.

---

#### 3. Apa fungsi dari widget `MaterialApp`? Jelaskan mengapa widget ini umumnya digunakan sebagai root widget pada aplikasi Flutter!
`MaterialApp` adalah widget tingkat atas (*root widget*) yang membungkus seluruh aplikasi dan menyediakan fondasi yang diperlukan untuk mengimplementasikan Material Design. 

Fungsi utama `MaterialApp`:
1. **Navigasi & Routing**: Menyediakan `Navigator` bawaan yang mengelola tumpukan riwayat halaman (*route stack*).
2. **Theming**: Mendefinisikan tema global aplikasi (`ThemeData`), termasuk skema warna (`ColorScheme`), tipografi, dan gaya tombol di seluruh halaman.
3. **Internasionalisasi & Aksesibilitas**: Mengatur lokalisasi bahasa, arah teks (*LTR/RTL*), dan dukungan alat bantu aksesibilitas.
4. **ScaffoldMessenger & Media Query**: Menyediakan akses ke `ScaffoldMessenger` global untuk menampilkan SnackBar dan `MediaQuery` untuk mengetahui dimensi layar perangkat.

Widget ini menjadi *root widget* karena hampir semua widget Material (seperti `Scaffold`, `Theme.of(context)`, `Navigator`) memerlukan *inherited widgets* yang disediakan oleh `MaterialApp` agar dapat berfungsi dengan benar.

---

#### 4. Jelaskan perbedaan antara `StatelessWidget` dan `StatefulWidget`! Kapan kita sebaiknya memilih `StatelessWidget` dan kapan harus menggunakan `StatefulWidget`?
- **StatelessWidget**:
  - Merupakan widget yang bersifat **immutable** (tidak dapat berubah secara internal setelah dibuat).
  - Tidak memiliki objek `State` yang menyimpan data dinamis selama siklus hidupnya.
  - Tampilan widget hanya bergantung pada konfigurasi awal yang diteruskan melalui konstruktor.
  - *Kapan digunakan*: Ketika tampilan bersifat statis atau hanya menampilkan data pasif yang tidak berubah berdasarkan interaksi lokal pada widget tersebut (misalnya `InfoCard`, ikon, label statis, dan `MyHomePage` pada tugas ini).
- **StatefulWidget**:
  - Merupakan widget yang bersifat **mutable** dan memiliki objek `State` pendamping.
  - Dapat memperbarui tampilannya secara dinamis di layar kapan saja dengan memanggil fungsi `setState()`.
  - *Kapan digunakan*: Ketika widget perlu menampung data dinamis yang berubah akibat interaksi pengguna, seperti input formulir (`TextFormField`), status pemilihan dropdown, pemilih tanggal (`showDatePicker`), animasi, atau data yang diambil secara asinkron dari server.

---

#### 5. Apa itu `BuildContext` dan mengapa penting di Flutter? Bagaimana penggunaannya di dalam metode `build`?
`BuildContext` adalah referensi atau "pegangan" (*handle*) ke lokasi relatif suatu widget di dalam *widget tree*. Setiap widget yang dipasang ke pohon widget memiliki `BuildContext`-nya sendiri.

Mengapa penting:
1. **Pencarian InheritedWidget ke Atas**: `BuildContext` memungkinkan widget anak mencari informasi dari widget leluhur di atasnya, seperti mengambil tema saat ini (`Theme.of(context)`), ukuran layar (`MediaQuery.of(context)`), atau navigator (`Navigator.of(context)`).
2. **Mengetahui Posisi Render**: Membantu Flutter mengetahui di mana widget tersebut berada agar dapat merender antarmuka dan menangani event dengan tepat.

Penggunaannya di dalam metode `build`:
Metode `Widget build(BuildContext context)` menerima parameter `context` tersebut dari framework. Parameter ini digunakan di dalam blok kode `build` untuk mengakses resource konteks lokal, misalnya:
```dart
backgroundColor: Theme.of(context).colorScheme.primary,
width: MediaQuery.of(context).size.width / 3.5,
```

---

#### 6. Jelaskan konsep *hot reload* di Flutter dan apa perbedaannya dengan *hot restart*! Kapan kita tidak bisa hanya mengandalkan *hot reload* dan harus melakukan *hot restart* atau *full restart*?
- **Hot Reload**:
  - Memasukkan kode sumber Dart yang baru diperbarui ke dalam mesin virtual Dart (*Dart VM*) yang sedang berjalan tanpa memulai ulang aplikasi.
  - **Mempertahankan State aplikasi** (*preserves state*), sehingga posisi form, scroll, atau variabel di memori tidak hilang.
  - Berlangsung sangat cepat (biasanya < 1 detik) dan langsung memanggil ulang metode `build()`.
- **Hot Restart**:
  - Menghancurkan seluruh state aplikasi yang ada di memori dan memulai ulang siklus hidup aplikasi dari fungsi `main()`.
  - State aplikasi kembali ke kondisi awal (*initial state*).
- **Kapan tidak bisa hanya mengandalkan Hot Reload**:
  1. Perubahan pada fungsi `main()` atau inisialisasi awal aplikasi.
  2. Perubahan pada variabel global, *static fields*, atau konstruktor `initState()` pada `StatefulWidget`.
  3. Modifikasi berkas konfigurasi aset, font, atau dependensi di `pubspec.yaml` (memerlukan *full restart*).
  4. Perubahan kode platform-native (Java/Kotlin di Android, Swift/Objective-C di iOS).
  5. Mengubah tipe hierarki kelas widget (misalnya mengubah `StatelessWidget` menjadi `StatefulWidget`).

---

### Tugas 8

#### 1. Jelaskan perbedaan antara `Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`. Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.
- **Navigator.push()**:
  - Menambahkan (*push*) sebuah rute halaman baru ke bagian atas tumpukan navigasi (*navigation stack*).
  - Halaman sebelumnya tetap berada di bawah tumpukan. Pengguna dapat kembali ke halaman sebelumnya menggunakan tombol kembali (*back button*) perangkat atau `Navigator.pop()`.
- **Navigator.pushReplacement()**:
  - Mengganti (*replace*) halaman yang sedang aktif di puncak tumpukan dengan halaman baru.
  - Halaman sebelumnya dihapus dari riwayat tumpukan, sehingga menekan tombol kembali tidak akan membawa pengguna ke halaman yang baru digantikan tersebut.
- **Navigator.pop()**:
  - Menghapus rute paling atas dari tumpukan navigasi dan kembali ke halaman di bawahnya (biasanya digunakan untuk menutup dialog, bottom sheet, atau kembali dari halaman anak).
- **Metode untuk membuka formulir dari kartu aksi**:
  - Menggunakan `Navigator.push()` agar halaman formulir ditumpuk di atas menu utama, sehingga pengguna dapat dengan mudah kembali ke menu utama menggunakan tombol kembali bawaan perangkat.
- **Alur opsi Home di Drawer**:
  - Opsi Home di drawer memanggil `Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => MyHomePage()))`. Dengan cara ini, halaman formulir digantikan langsung oleh halaman utama tanpa menumpuk riwayat navigasi yang berulang-ulang, menjaga memori tetap efisien dan alur kembali tetap bersih saat dijalankan di Chrome maupun perangkat fisik.

---

#### 2. Bagaimana susunan `Scaffold`, `AppBar`, dan `Drawer` membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.
- **Konsistensi Struktur Halaman**:
  - `Scaffold` bertindak sebagai kanvas arsitektur standar Material Design yang menyatukan seluruh tata letak halaman.
  - Dengan menempatkan `AppBar` di properti `appBar` dan `LeftDrawer` di properti `drawer` pada setiap `Scaffold` (`MyHomePage`, `ProjectFormPage`, `EducationFormPage`, dan `ExperienceFormPage`), pengguna disajikan hierarki visual yang seragam: bilah judul atas dengan ikon menu hamburger di posisi yang sama, serta akses menu samping yang identik di setiap layar.
- **Contoh Penggunaan Warna Tema Portofolio**:
  - Warna utama portofolio (`Colors.indigo`) didefinisikan sebagai *seed color* pada `ThemeData` di `main.dart`.
  - Di `menu.dart`, warna ini digunakan pada `AppBar`:
    ```dart
    backgroundColor: Theme.of(context).colorScheme.primary,
    ```
  - Warna yang sama secara konsisten digunakan pada `AppBar` di `project_form.dart`, `education_form.dart`, `experience_form.dart`, serta latar belakang `DrawerHeader` di `left_drawer.dart`. Tombol utama "Simpan" di semua formulir juga menggunakan warna tema yang seragam:
    ```dart
    backgroundColor: Theme.of(context).colorScheme.primary,
    ```

---

#### 3. Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.
- **Alasan Pemilihan Tata Letak Formulir**:
  - Formulir disusun menggunakan `SingleChildScrollView` yang membungkus `Padding` dan `Column` di dalam `Form`. Tata letak vertikal ini adalah standar terbaik untuk formulir input karena pengguna membaca dan mengisi data secara sekuensial dari atas ke bawah.
- **Peran Widget Pengatur Jarak (`SizedBox` dan `Padding`)**:
  - Memberikan batas visual (*breathing room*) yang jelas antar-elemen input, ikon, dan teks pembantu. Hal ini mencegah formulir terlihat padat dan mempermudah fokus pengguna pada kolom yang sedang aktif diisi.
- **Peran Widget Penggulir (`SingleChildScrollView`)**:
  - Ketika formulir dibuka pada layar ponsel yang berdimensi sempit atau ketika keyboard virtual muncul ke layar (*virtual keyboard appearance*), area pandang layar akan menyusut secara drastis.
  - Tanpa `SingleChildScrollView`, Flutter akan mengalami galat **RenderFlex overflowed** (garis kuning-hitam garis zebra). Dengan widget penggulir, seluruh konten input dan tombol "Simpan" tetap dapat digulir dan dijangkau dengan mudah oleh pengguna dalam kondisi ruang layar terbatas apa pun.

---

#### 4. Apa peran `GlobalKey<FormState>`, `validator`, dan `validate()` saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.
- **Peran GlobalKey<FormState>**:
  - Kunci unik global yang mengidentifikasi status dari widget `Form`. Kunci ini memungkinkan kita mengakses state internal formulir (`FormState`) dari luar widget pohon formulir tersebut (misalnya dari dalam callback `onPressed` tombol Simpan).
- **Peran validator**:
  - Fungsi callback yang dipasang pada setiap `TextFormField`. Fungsi ini menerima nilai input saat ini dan mengembalikan string pesan kesalahan jika nilai tidak memenuhi kriteria, atau `null` jika valid.
- **Peran validate()**:
  - Metode pada `FormState` (`_formKey.currentState!.validate()`) yang ketika dipanggil akan mengeksekusi seluruh fungsi `validator` dari semua kolom input turunan di dalam `Form`. Jika ada kolom yang tidak valid, pesan galat akan langsung ditampilkan secara otomatis di bawah kolom terkait dan metode mengembalikan nilai `false`.
- **Contoh Nilai yang Ditolak oleh Validasi**:
  - Pada input nama sekolah/proyek: string yang hanya terdiri dari spasi kosong (`"   "`). Validasi menolaknya dengan memeriksa `value.trim().isEmpty`.
  - Pada input URL tautan/thumbnail: nilai `"httpp://gambar-salah"` atau `"bukan-url"` akan ditolak oleh validasi format URL karena skemanya tidak valid dan tidak memiliki hostname yang benar.
  - Pada pemilih tanggal: tanggal selesai yang diatur lebih awal daripada tanggal mulai (`_endedAt.isBefore(_startedAt)`).
- **Mengapa jenis input atau papan ketik saja belum cukup**:
  - Pengaturan jenis papan ketik (`TextInputType.url`, `TextInputType.number`, dsb.) hanya berfungsi sebagai saran (*hint*) bagi antarmuka sistem operasi untuk menampilkan tata letak keyboard tertentu.
  - Papan ketik **tidak membatasi pengguna untuk menyalin-tempel (*copy-paste*) nilai yang salah**, tidak menjamin data terisi, tidak membatasi panjang karakter maksimum model, dan tidak dapat memeriksa keabsahan logika bisnis (seperti memastikan tanggal selesai setelah tanggal mulai atau mencegah isian wajib kosong). Oleh karena itu, validasi logika programatis melalui `validator` mutlak diperlukan.

---

## 🤖 AI Disclosure & Keterangan Penggunaan AI

### 1. Alat AI yang Digunakan
- **Google Antigravity (Gemini 3.8 Flash High)** sebagai asisten pengembang cerdas (*agentic coding assistant*).

### 2. Bagian Proyek yang Dibantu oleh AI
- **Analisis Kebutuhan & Struktur**: Membaca dan memetakan instruksi PDF Tugas 7 & Tugas 8 dengan model data Django (`main/models.py` dan `main/forms.py` dari `main.zip`).
- **Implementasi Formulir Multi-Model**: Menghasilkan kerangka kerja `EducationFormPage` dan `ExperienceFormPage` yang mencakup pemilih tanggal `showDatePicker()`, dropdown pilihan status/kategori, dan validasi tautan URL.
- **Penyesuaian Pewarnaan Modular**: Mengonfigurasi model `ItemHomepage` dengan atribut `Color` sesuai petunjuk implementasi Tugas 7 untuk menghindari percabangan *if-else* yang berlebihan.
- **Penyusunan Jawaban Reflektif**: Membantu merumuskan jawaban komprehensif dan mendalam untuk pertanyaan reflektif Tugas 7 dan Tugas 8.

### 3. Keterbatasan AI dan Perbaikan Manual yang Dilakukan
- **Penanganan Deprecated API Flutter 3.33+**: AI awalnya sempat menggunakan atribut `value` pada `DropdownButtonFormField`. Berdasarkan hasil pengecekan `flutter analyze`, atribut tersebut telah didepresiasi (*deprecated*) pada Flutter versi terbaru dan harus diganti dengan `initialValue`. Perbaikan manual segera diterapkan sehingga `flutter analyze` menghasilkan **0 issues (No issues found!)**.
- **Penyelarasan Presisi dengan Backend Django**: Dilakukan penyesuaian manual terhadap opsi kategori dan status agar nilai string yang disimpan (`school`, `university`, `full-time`, `on going`, dll.) identik dengan `CHOICES` pada `models.py` Django.
- **Validasi Logika Bisnis Khusus**: Dilakukan penyempurnaan logika validasi tanggal agar secara eksplisit mencegah tanggal selesai mendahului tanggal mulai sebelum dialog konfirmasi ditampilkan.
