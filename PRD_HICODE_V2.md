# Product Requirement Document (PRD)
## Fitur: HiCode V2 — Multi-Track Learning Path (Per Bidang)

---

| Metric | Detail |
| :--- | :--- |
| **Feature Name** | HiCode V2 (Kategorisasi Kelas per Bidang, Ujian Akhir & Leaderboard per Bidang) |
| **Branch** | `hicodeV2` |
| **Status** | Design & PRD Approved — Ready for Implementation 📋 |
| **Target Version** | v1.2.0 |
| **Author** | HIMTIKA R&D Labs |
| **Platform** | Flutter (Mobile) & Supabase (PostgreSQL, RPC, Storage) |

---

## 1. Executive Summary (Ringkasan Eksekutif)

Pada **HiCode v1**, materi pembelajaran hanya terdiri dari 4 topik dasar (`HTML`, `CSS`, `JavaScript`, `C++`) yang ditampilkan secara *flat* di halaman utama, dengan ikon kategori yang bersifat statis (tidak dapat diklik), serta 1 Ujian Akhir dan 1 Leaderboard global yang mewajibkan pengguna menyelesaikan seluruh materi sekaligus.

**HiCode V2** mentransformasi arsitektur pembelajaran menjadi **berjenjang berbasis Bidang Minat (*Learning Track / Kategori Kelas*)** yang terbagi ke dalam **4 Bidang Utama**:
1. **Web Development**
2. **Data Science**
3. **Networking**
4. **AI / Robotics** *(Artificial Intelligence & Robotics)*

Setiap bidang memiliki **halaman khusus sendiri**, **daftar materi terarah** (total 22 materi lintas 4 bidang), **Ujian Akhir spesifik per bidang**, serta **Leaderboard spesifik per bidang**. Dengan pendekatan ini, mahasiswa dapat fokus mendalami bidang yang diminati, mengikuti ujian akhir bidang tersebut, dan berkompetisi secara *apple-to-apple* di papan peringkat bidang masing-masing tanpa terhalang materi dari bidang lain.

---

## 2. Goals & Objectives (Tujuan)

1. **Struktur Kurikulum Terarah per Bidang**: Mengelompokkan 22 materi ke dalam 4 bidang keahlian utama Informatika sehingga alur belajar rapi dan mudah dinavigasi.
2. **Evaluasi & Kompetisi yang Adil (*Per-Track Assessment*)**: Memisahkan syarat kelulusan **Ujian Akhir** dan **Leaderboard** menjadi spesifik per bidang sesuai arahan organisasi.
3. **Kesesuaian Desain UI/UX Baru**: Mengimplementasikan 3 layar utama sesuai *mockup* terbaru (Halaman Kategori Kelas, Halaman Detail Bidang, dan Halaman Detail Materi/Chapter lengkap dengan fitur pencarian chapter).
4. **Zero Data Loss (Migrasi Aman)**: Mempertahankan data chapter, bank soal, dan riwayat progres pengguna lama pada materi eksisting (`HTML`, `CSS`, `JS`, `C++`) dengan memetakan ulang relasi kategorinya.
5. **Kemudahan Pengelolaan Admin**: Memperbarui Admin Panel agar pengurus dapat mengelola atribut bidang (deskripsi, warna kartu, urutan), urutan materi per bidang, serta bank soal Ujian Akhir per bidang.

---

## 3. Struktur Kurikulum & Pemetaan 4 Bidang (22 Materi)

Berdasarkan *flowchart* kurikulum **HiCode V2**, berikut pemetaan resmi ke-4 bidang beserta status migrasinya dari HiCode v1:

```mermaid
flowchart LR
    Start(["Pilih Kategori Kelas"]) --> Web["1. Web Development"]
    Start --> Data["2. Data Science"]
    Start --> Net["3. Networking"]
    Start --> AI["4. AI / Robotics"]

    Web --> W1["Materi 1: HTML (Migrasi v1)"]
    Web --> W2["Materi 2: CSS (Migrasi v1)"]
    Web --> W3["Materi 3: JavaScript (Migrasi v1)"]
    Web --> W4["Materi 4: Git & GitHub (Baru)"]
    Web --> W5["Materi 5: REST API (Baru)"]

    Data --> D1["Materi 1: Python Dasar (Baru)"]
    Data --> D2["Materi 2: NumPy (Baru)"]
    Data --> D3["Materi 3: Pandas (Baru)"]
    Data --> D4["Materi 4: Data Visualization (Baru)"]
    Data --> D5["Materi 5: Statistik Dasar (Baru)"]
    Data --> D6["Materi 6: Machine Learning Dasar (Baru)"]

    Net --> N1["Materi 1: Dasar Jaringan (Baru)"]
    Net --> N2["Materi 2: Model OSI (Baru)"]
    Net --> N3["Materi 3: TCP/IP (Baru)"]
    Net --> N4["Materi 4: IP Address & Subnetting (Baru)"]
    Net --> N5["Materi 5: Routing (Baru)"]
    Net --> N6["Materi 6: Network Security Dasar (Baru)"]

    AI --> A1["Materi 1: C++ (Migrasi v1)"]
    AI --> A2["Materi 2: Arduino Dasar (Baru)"]
    AI --> A3["Materi 3: Sensor & Aktuator (Baru)"]
    AI --> A4["Materi 4: Internet of Things / IoT (Baru)"]
    AI --> A5["Materi 5: Dasar Artificial Intelligence (Baru)"]
```

---

## 4. Spesifikasi Layar UI/UX & Penyesuaian Desain

Desain UI/UX mengacu langsung pada 3 *mockup* layar baru HiCode V2 dengan detail perilaku (*behavior*) sebagai berikut:

### A. Layar 1 — Halaman Utama HiCode / Kategori Kelas (`HicodeScreen`)
Menampilkan pintu masuk pemilihan bidang keahlian:
1. **Top Bar**: Tombol Kembali (`<`) di kiri dan tombol Informasi (`i` menuju `InformationScreen`) di kanan dengan latar putih bersih.
2. **Hero Banner Biru**: Kartu *"Belajar Mudah Bersama HiCode"* beserta subjudul pengantar. *(Catatan perubahan dari v1: Kartu Leaderboard dan Kartu Ujian Akhir **tidak lagi** ditaruh di halaman depan ini, melainkan dipindah ke Layar 2 di masing-masing bidang).*
3. **Section `"Kategori Kelas"` (Shortcut Ikon Horizontal)**:
   * Menampilkan 4 kotak ikon bidang (`Web Dev`, `Networking`, `Data Science`, `AI` / nama singkat kategori).
   * **Interaktif**: Berbeda dengan v1 yang pasif, mengetuk ikon ini langsung menavigasi pengguna ke **Layar 2 (Halaman Detail Bidang)** terkait.
4. **Section `"Pilihan Kelas"` (Daftar Kartu Bidang Vertikal)**:
   * Menampilkan 4 kartu bidang lengkap dengan:
     * Ikon bidang dengan warna latar/aksen masing-masing.
     * Border kartu berwarna sesuai `border_color` bidang (Oranye untuk Web Dev, Biru untuk Networking, Ungu untuk Data Science, Toska/Cyan untuk AI/Robotics).
     * Judul Bidang (misal: `Web Development`).
     * Info progres akumulasi chapter di bidang tersebut: `<completedChapters>/<totalChapters> Chapter`.
     * Info jumlah soal latihan di bidang tersebut: `<totalQuizAndPracticeQuestions> Latihan Soal`.
     * Tombol aksi `Pelajari Sekarang >` yang menavigasi ke **Layar 2 (`CategoryDetailScreen`)**.

### B. Layar 2 — Halaman Detail Bidang (`CategoryDetailScreen` — **Layar Baru**)
Muncul ketika pengguna memilih salah satu bidang di Layar 1 (contoh: **Web Development**):
1. **Header Biru Melengkung (`Rounded Bottom`)**:
   * Tombol Kembali (`<`) & Informasi (`i`).
   * Judul Bidang berukuran besar (misal: `Web Development`) dan paragraf `description` bidang tersebut dari database.
2. **Card `Leaderboard` Bidang**:
   * Berada tepat di bawah header biru.
   * Menekan tombol **`Lihat Selengkapnya`** langsung membuka `LeaderboardScreen` dengan filter aktif mengarah ke **bidang yang sedang dibuka** (misal: *Leaderboard Web Development*).
3. **Section Shortcut Ikon Materi Horizontal**:
   * Menampilkan deretan ikon materi yang ada di dalam bidang tersebut (contoh di Web Dev: `HTML`, `CSS`, `JavaScript`, `Git`, `REST API`).
   * **Interaktif**: Mengetuk salah satu ikon langsung membuka **Layar 3 (`MaterialDetailScreen`)** untuk materi tersebut.
4. **Section `"Pilihan Materi"` (Daftar Kartu Materi)**:
   * Menampilkan daftar materi milik bidang tersebut secara berurutan (`Materi 1 – HTML`, `Materi 2 – CSS`, `Materi 3 – JavaScript`, `Materi 4 – Git & GitHub`, `Materi 5 – REST API` — penomoran otomatis mengikuti urutan `order` agar tidak ada duplikasi nomor).
   * Setiap kartu menampilkan:
     * Gambar/ikon materi & warna border (`border_color`).
     * Judul `Materi < urutan > – < Nama Materi >`.
     * Progres bab: `<completedChapters>/<totalChapters> Chapter`.
     * Jumlah soal latihan final materi: `<finalPracticeCount> Latihan Soal`.
     * Tombol `Mulai Belajar >` (semua materi di dalam bidang **bebas dipilih / tidak saling mengunci** sesuai aturan HiCode sebelumnya).
5. **Card `Ujian Akhir` Bidang (Paling Bawah)**:
   * Menguji pemahaman seluruh materi **khusus di bidang ini saja** (misal: *Ujian Akhir Web Development*).
   * Memiliki 3 *state* visual persis aturan HiCode sebelumnya:
     * **Merah (`Terkunci`)**: Jika belum semua materi di bidang ini lulus *Latihan Soal Final*.
     * **Hijau (`Siap Dimulai`)**: Jika seluruh materi di bidang ini sudah lulus *Latihan Soal Final* dan tidak sedang *cooldown*.
     * **Oranye (`Cooldown 7 Hari`)**: Dilengkapi *countdown timer* jika pengguna baru saja mengambil Ujian Akhir di bidang ini dalam 7 hari terakhir.

### C. Layar 3 — Halaman Detail Materi & Daftar Chapter (`MaterialDetailScreen`)
Muncul ketika pengguna memilih salah satu materi di Layar 2 (contoh: **Materi 1 – HTML**):
1. **Header Biru Melengkung + Search Bar Chapter (Fitur UI Baru)**:
   * Menampilkan judul `Materi <N> – <Judul Materi>` dan deskripsi materi.
   * **Search Bar (`Cari materi....`)**: Memfilter daftar *chapter* di bawahnya secara *real-time* (pencarian lokal berdasarkan judul chapter, dilengkapi tombol *clear* `X` saat teks diisi).
2. **Daftar Chapter (Aturan Kunci Berurutan Tetap Berlaku)**:
   * **Sudah Selesai**: Teks status berwarna hijau (`<N> Soal Quiz • Sudah Selesai`).
   * **Terbuka / Sedang Dikerjakan**: Teks status berwarna merah/oranye (`<N> Soal Quiz • Belum Selesai`), dapat diklik untuk membaca materi & mengerjakan kuis.
   * **Terkunci**: Chapter berikutnya tetap terkunci sampai chapter sebelumnya selesai dibaca hingga bawah dan kuisnya lulus 100% benar.
3. **Card `Latihan Soal Final` (Paling Bawah)**:
   * Terkunci (`<N> Soal • Belum Dapat Dikerjakan` dengan ikon gembok) hingga seluruh chapter pada materi tersebut selesai.
   * Terbuka setelah semua chapter tuntas; syarat lulus materi tetap **minimal 60% jawaban benar**.

### D. Layar Pendukung Lainnya yang Disesuaikan
1. **Halaman Leaderboard (`LeaderboardScreen`)**:
   * Menerima parameter `categoryId` & `categoryName` dari bidang asal (dan menyediakan pemilih 4 Bidang di bagian atas agar pengguna tetap bisa mengintip peringkat bidang lain bila mau).
   * Mempertahankan 2 filter waktu: **`All Time`** dan **`Weekly`** khusus untuk bidang yang sedang dipilih.
   * Menampilkan Podium Top 3 dan daftar peringkat selanjutnya berdasarkan `highest_score` Ujian Akhir di bidang tersebut.
2. **Halaman Persiapan Ujian Akhir, Kuis, & Skor (`OverallExamScreen`, `QuizScreen`, `ScoreScreen`)**:
   * Menerima `categoryId` dan `categoryName` (menggantikan UUID statis `00000000-0000-0000-0000-000000000000`).
   * Judul & petunjuk pada `OverallExamScreen` dinamis mengikuti nama bidang dan daftar materi di bidang tersebut (misal: *"Ujian Akhir Web Development — Mencakup materi HTML, CSS, JavaScript, Git & GitHub, dan REST API"*).
   * Aturan pengerjaan tetap identik: **30 soal pilihan ganda, waktu 30 menit, minimal 15 benar untuk lulus, anti-*screenshot*, *wakelock*, dan *auto-submit* jika aplikasi keluar/berpindah**.
   * Kartu *Share Score* pada `ScoreScreen` mencantumkan nama bidang yang diselesaikan (misal: *"Telah Menyelesaikan Ujian Akhir Web Development!"*).
3. **Halaman Informasi (`InformationScreen`)**:
   * Memperbarui teks panduan statis dari 4 topik lama menjadi penjelasan sistem 4 Bidang Keahlian HiCode V2, aturan latihan final materi, ujian akhir per bidang, serta leaderboard per bidang.

---

## 5. Ringkasan Aturan Bisnis (*Business Rules*)

| Komponen | Aturan pada HiCode V2 |
| :--- | :--- |
| **Akses Antar-Bidang** | Terbuka semua (pengguna bebas memilih 1 atau lebih bidang kapan saja). |
| **Akses Antar-Materi (dalam 1 Bidang)** | Terbuka semua / bebas pilih (tidak perlu lulus Materi 1 untuk membuka Materi 2). |
| **Akses Antar-Chapter (dalam 1 Materi)** | **Terkunci berurutan (*Sequential*)**: Wajib *scroll* bacaan sampai bawah + benar 100% pada kuis chapter sebelumnya. |
| **Latihan Soal Final (`FINAL_PRACTICE`)** | Spesifik per **Materi** (`material_id`). Terbuka saat semua chapter di materi itu selesai. Tanpa batas waktu, minimal **60% benar** untuk menandai materi selesai/lulus. |
| **Ujian Akhir (`OVERALL_EXAM`)** | Spesifik per **Bidang** (`category_id`). Terbuka saat seluruh materi di bidang tersebut lulus *Latihan Soal Final* (dan minimal terdapat 1 materi aktif di bidang tsb). Durasi **30 menit**, **30 soal**, minimal **15 benar**, **cooldown 7 hari per bidang**. |
| **Leaderboard** | Spesifik per **Bidang** (`category_id`) dengan filter **`All Time`** dan **`Weekly`**. Hanya mencatat skor tertinggi pengguna di bidang tersebut. |

---

## 6. Desain Skema Database & RPC Supabase

### A. Perubahan Skema Tabel (`ALTER TABLE`)

#### 1. Tabel `hicode_categories` (Menyimpan 4 Bidang Kelas)
Menambahkan atribut visual dan deskripsi agar mendukung Layar 1 & Layar 2 secara dinamis:
```sql
ALTER TABLE public.hicode_categories
  ADD COLUMN IF NOT EXISTS description TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS border_color VARCHAR(7) DEFAULT '#0175C8',
  ADD COLUMN IF NOT EXISTS short_name VARCHAR(30),
  ADD COLUMN IF NOT EXISTS "order" INT DEFAULT 0;
```
* `name`: Nama lengkap bidang pada kartu & header (contoh: `Web Development`, `Artificial Intelligence`).
* `short_name`: Label singkat untuk kotak ikon horizontal di Layar 1 (contoh: `Web Dev`, `AI`). Jika kosong, fallback ke `name`.
* `description`: Deskripsi bidang pada header biru Layar 2.
* `border_color`: Kode warna Hex (`#FFA500`, `#32B7FF`, `#9370DB`, `#20B2AA`) untuk border kartu & aksen ikon di Layar 1.
* `order`: Urutan tampil bidang.

#### 2. Tabel `hicode_materials` (Menyimpan 22 Materi)
Memastikan adanya kolom urutan materi di dalam masing-masing bidang:
```sql
ALTER TABLE public.hicode_materials
  ADD COLUMN IF NOT EXISTS "order" INT DEFAULT 0;
```

#### 3. Tabel Soal (`hicode_questions`) & Riwayat Skor Ujian (`hicode_exam_attempts` / tabel skor eksisting)
* **Soal Ujian Akhir (`OVERALL_EXAM`)**: Kolom `related_id` yang sebelumnya berisi `00000000-0000-0000-0000-000000000000` kini diisi dengan **`category_id` (UUID Bidang)**.
* **Tabel Pencatatan Skor / Attempt Ujian Akhir**: Ditambahkan kolom `category_id UUID REFERENCES public.hicode_categories(id) ON DELETE CASCADE` agar perhitungan *cooldown* 7 hari dan *Leaderboard* (`All Time` & `Weekly`) terpisah per bidang.

### B. Strategi Migrasi Data Eksisting (Tanpa Kehilangan Data)
1. Buat / sesuaikan 4 baris utama di `hicode_categories` (`Web Development`, `Networking`, `Data Science`, `AI / Robotics`).
2. Update `category_id` dan `order` pada materi eksisting di `hicode_materials`:
   * `HTML` $\rightarrow$ `Web Development` (`order = 1`)
   * `CSS` $\rightarrow$ `Web Development` (`order = 2`)
   * `JavaScript` $\rightarrow$ `Web Development` (`order = 3`)
   * `C++` $\rightarrow$ `AI / Robotics` (`order = 1`)
3. Hapus kategori lama yang sudah tidak terpakai (yang dulunya bernama `HTML`, `CSS`, `JS`, `C++`) **setelah** materi dipindahkan agar tidak memicu *cascade delete* pada materi!
4. Tambahkan *seed* kerangka 18 materi baru sesuai *flowchart* pada bidang masing-masing.

### C. Daftar Stored Procedures / RPC Supabase yang Dibuat & Diperbarui

| Nama RPC | Status | Perubahan / Fungsi |
| :--- | :--- | :--- |
| `get_hicode_main_screen(p_user_id)` | **Update** | Mengembalikan daftar 4 `categories` (terurut `order`) beserta `short_name`, `description`, `border_color`, `total_chapters`, `completed_chapters`, dan `total_questions` di masing-masing bidang untuk merender Layar 1. |
| `get_hicode_category_detail(p_user_id, p_category_id)` | **Baru** | Mengembalikan info header bidang, daftar `materials` di bidang tersebut (terurut `order`, lengkap dengan `completed_chapters`, `total_chapters`, `final_practice_question_count`), serta status Ujian Akhir bidang (`all_materials_complete`, `can_take_exam_today`, `next_exam_available_at`) untuk merender Layar 2. |
| `get_chapter_list(p_user_id, p_material_id)` | **Tetap / Minor** | Mengembalikan detail materi (termasuk urutan materi jika diperlukan), daftar chapter, dan status `Latihan Soal Final` untuk Layar 3. |
| `get_hicode_questions(p_related_id, p_question_type)` | **Update** | Untuk `OVERALL_EXAM`, mengambil maksimal 30 soal acak di mana `related_id = p_related_id` (`category_id` bidang). |
| `submit_hicode_answers(p_user_id, p_answers, p_time_taken_seconds)` | **Update** | Mendeteksi `category_id` dari soal `OVERALL_EXAM` yang dikerjakan, lalu menyimpan skor & waktu *cooldown* ke bidang (`category_id`) tersebut. |
| `get_leaderboard(p_filter, p_category_id)` | **Update** | Memfilter peringkat pengguna berdasarkan `p_category_id` (Bidang) dan `p_filter` (`all_time` / `weekly`). |
| RPC Admin (`create/update_hicode_category`, `create/update_hicode_material`, `get_hicode_questions_admin`) | **Update** | Mendukung input `description`, `short_name`, `border_color`, `order` pada Kategori, `order` pada Materi, serta filter per `category_id` di Admin Panel & Bank Soal. |

---

## 7. Kebutuhan Fitur Admin Panel (`lib/features/AdminPanel`)

1. **Kelola Kategori / Bidang ([category_management_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/category_management_screen.dart))**:
   * Form Tambah/Edit Kategori dilengkapi field: **Nama Bidang**, **Nama Singkat** (opsional, untuk ikon kecil), **Deskripsi Bidang**, **Warna Tema/Border (`#RRGGBB`)**, **Urutan (`order`)**, dan **Upload Ikon**.
   * Proteksi hapus: Menampilkan peringatan tegas karena menghapus bidang akan menghapus materi di dalamnya.
2. **Kelola Materi & Chapter ([material_management_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/material_management_screen.dart))**:
   * Menambahkan **Filter Dropdown Bidang (Kategori)** di bagian atas agar Admin mudah mengelola 22 materi tanpa tercampur.
   * Menambahkan input / pengaturan **Urutan Materi (`order`)** di dalam bidang (`Materi 1`, `Materi 2`, dst.).
3. **Bank Soal HiCode ([question_bank_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/question_bank_screen.dart), [add_question_dialog.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/widgets/add_question_dialog.dart), [edit_question_dialog.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/widgets/edit_question_dialog.dart))**:
   * Filter bertingkat di daftar Bank Soal: `Tipe Soal` $\rightarrow$ `Filter Bidang` $\rightarrow$ `Filter Materi` $\rightarrow$ `Filter Chapter`.
   * Pada dialog Tambah/Edit Soal ketika memilih tipe **`OVERALL_EXAM`**, muncul **Dropdown Pilih Bidang Terkait** (`category_id`), menggantikan perilaku lama yang tidak memilih relasi apa pun.

---

## 8. Tahapan Implementasi (*Implementation Roadmap*)

Pengembangan di branch `hicodeV2` dibagi menjadi **4 Tahap Terstruktur**:

```mermaid
flowchart TD
    subgraph T1["TAHAP 1: Database & Migrasi Supabase"]
        A1["1.1 Buat skrip SQL migrasi tabel & relokasi materi lama (HTML, CSS, JS, C++)"] --> A2["1.2 Seed 4 Bidang & kerangka materi baru"]
        A2 --> A3["1.3 Buat & update RPC Supabase (Main Screen, Category Detail, Exam, Leaderboard, Admin)"]
    end

    subgraph T2["TAHAP 2: Update Data, Domain & DI Layer (Flutter)"]
        B1["2.1 Update Entity & Model (HiCodeCategory, HiCodeMaterial, Admin models)"] --> B2["2.2 Tambah UseCase & Repository untuk CategoryDetail & Leaderboard per Bidang"]
        B2 --> B3["2.3 Registrasi BLoC & UseCase baru di injection_container.dart"]
    end

    subgraph T3["TAHAP 3: Implementasi UI Mobile HiCode V2"]
        C1["3.1 Refactor Layar 1 (HicodeScreen: Kategori Kelas & Pilihan Kelas)"] --> C2["3.2 Bangun Layar 2 (CategoryDetailScreen: Header, Leaderboard, Shortcut, Materi, Ujian Akhir)"]
        C2 --> C3["3.3 Update Layar 3 (MaterialDetailScreen: Search Bar Chapter & penyesuaian kartu)"]
        C3 --> C4["3.4 Update OverallExamScreen, QuizBloc/QuizScreen, ScoreScreen, LeaderboardScreen & InformationScreen"]
    end

    subgraph T4["TAHAP 4: Update Admin Panel & QA"]
        D1["4.1 Update Kelola Kategori (Deskripsi, Warna, Order) & Filter Bidang di Kelola Materi"] --> D2["4.2 Update Bank Soal (Relasi Bidang untuk OVERALL_EXAM & Filter Bidang)"]
        D2 --> D3["4.3 End-to-End Testing & Verifikasi UI sesuai Mockup"]
    end

    T1 --> T2 --> T3 --> T4
```

---

## 9. Daftar File Codebase yang Terdampak

### A. Database Script (Baru)
* `supabase/schema_hicode_v2.sql` *(Skrip migrasi tabel, relokasi aman materi lama, seed 4 bidang, dan definisi fungsi RPC HiCode V2)*.

### B. Fitur HiCode — User Client (`lib/features/hicode/`)
* **Domain & Data**:
  * [hicode_category.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/domain/entities/hicode_category.dart) & [hicode_category_model.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/data/models/hicode_category_model.dart)
  * [hicode_material.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/domain/entities/hicode_material.dart) & [hicode_material_model.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/data/models/hicode_material_model.dart)
  * [hicode_remote_datasource.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/data/datasources/hicode_remote_datasource.dart) & [hicode_repository_impl.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/data/repositories/hicode_repository_impl.dart)
  * [hicode_repository.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/domain/repositories/hicode_repository.dart)
  * UseCases: [get_main_screen_data.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/domain/usecases/get_main_screen_data.dart), `get_category_detail_data.dart` *(baru)*, [get_leaderboard.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/domain/usecases/get_leaderboard.dart)
* **BLoC**:
  * [main_screen_bloc.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/bloc/main_screen/main_screen_bloc.dart)
  * `category_detail/category_detail_bloc.dart` *(baru)*
  * [chapter_detail_bloc.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/bloc/chapter_detail/chapter_detail_bloc.dart) *(state pencarian chapter)*
  * [overall_exam_bloc.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/bloc/overall_exam/overall_exam_bloc.dart), [quiz_bloc.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/bloc/quiz/quiz_bloc.dart), [leaderboard_bloc.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/bloc/leaderboard/leaderboard_bloc.dart)
* **Pages (UI)**:
  * [main_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/pages/main_screen.dart) *(Layar 1 — Kategori Kelas & Pilihan Kelas)*
  * `category_detail_screen.dart` *(baru — Layar 2 — Detail Bidang, Leaderboard Bidang, Materi, Ujian Akhir Bidang)*
  * [chapter_detail.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/pages/chapter_detail.dart) *(Layar 3 — Tambah Search Bar Chapter & penyesuaian tampilan kartu)*
  * [overall_exam.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/pages/overall_exam.dart), [quiz_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/pages/quiz_screen.dart), [score_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/pages/score_screen.dart), [leaderboard_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/pages/leaderboard_screen.dart), [information_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/hicode/presentation/pages/information_screen.dart)

### C. Fitur Admin Panel (`lib/features/AdminPanel/`) & Core DI
* [injection_container.dart](file:///C:/development/himtika-mobile-information/lib/core/injection_container.dart)
* [hicode_management_remote_datasource.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/data/datasources/hicode_management_remote_datasource.dart) & [question_bank_remote_datasource.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/data/datasources/question_bank_remote_datasource.dart)
* [hicode_admin_home_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/hicode_admin_home_screen.dart), [category_management_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/category_management_screen.dart), [material_management_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/material_management_screen.dart), [question_bank_screen.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/question_bank_screen.dart)
* [add_question_dialog.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/widgets/add_question_dialog.dart) & [edit_question_dialog.dart](file:///C:/development/himtika-mobile-information/lib/features/AdminPanel/presentation/pages/hicode/widgets/edit_question_dialog.dart)

---

## 10. Success Metrics (Indikator Keberhasilan)

1. Pengguna dapat memilih salah satu dari 4 Bidang di halaman depan dan melihat materi yang relevan hanya untuk bidang tersebut.
2. Pencarian *chapter* pada Layar 3 bekerja secara instan (*real-time*) tanpa merusak status penguncian berurutan antar-chapter.
3. Ujian Akhir suatu bidang terbuka begitu seluruh materi di bidang tersebut lulus *Latihan Soal Final*, tanpa harus menyelesaikan materi di 3 bidang lainnya.
4. *Cooldown* 7 hari Ujian Akhir dan peringkat *Leaderboard* (`All Time` & `Weekly`) terisolasi secara akurat untuk masing-masing bidang.
5. Seluruh chapter, soal kuis, dan riwayat belajar pengguna pada materi lama (`HTML`, `CSS`, `JS`, `C++`) tetap utuh pasca-migrasi.
