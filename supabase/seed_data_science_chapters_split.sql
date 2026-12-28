-- ============================================================================
-- HICODE V2 SEED: PECAH & PERKAYA CHAPTER DATA SCIENCE (MATERI 2-6)
-- 5 materi Data Science (NumPy, Pandas, Data Visualization, Statistik Dasar,
-- Machine Learning Dasar) x 6 Chapter (Chapter 0 - Chapter 5) + 3 QUIZ/chapter
-- = 30 Chapter lengkap & 90 soal QUIZ unik (0 duplikat, 100% selaras materi).
--
-- JAMINAN KEAMANAN:
--   * HANYA memperbarui chapter & soal QUIZ untuk Materi 2-6 Data Science.
--   * TIDAK menyentuh Materi 1 - Python Dasar.
--   * TIDAK menyentuh soal FINAL_PRACTICE (10/materi) & OVERALL_EXAM (30 soal).
--   * TIDAK menyentuh bidang lain (Web Dev, Networking, AI & Robotics).
--   * IDEMPOTENT: Aman dijalankan ulang di Supabase DEV maupun PROD.
-- ============================================================================

BEGIN;

DO $$
DECLARE
  v_cat_id uuid;
  v_mat_id uuid;
  v_ch_id uuid;
  v_q_id uuid;
BEGIN
  SELECT id INTO v_cat_id FROM public.hicode_categories
  WHERE name = 'Data Science' LIMIT 1;
  IF v_cat_id IS NULL THEN
    RAISE EXCEPTION 'Kategori Data Science tidak ditemukan.';
  END IF;

  -- ==========================================================================
  -- Materi 2 - NumPy (6 Chapters: Chapter 0 - Chapter 5)
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 2 - NumPy' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 2 - NumPy tidak ditemukan.';
  END IF;

  -- Hapus HANYA chapter & soal QUIZ lama milik materi ini (FINAL_PRACTICE & OVERALL_EXAM TETAP UTUH!)
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE q.question_type = 'QUIZ'
      AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id)
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'QUIZ'
    AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id);
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 0: Introduction — Kenalan dengan NumPy (224 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Kenalan dengan NumPy', '[{"insert": "Chapter 0: Introduction — Kenalan dengan NumPy"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Bayangkan kamu harus menghitung rata-rata dari satu juta data angka menggunakan loop Python biasa — prosesnya bisa memakan waktu lama dan menghabiskan memori. Di sinilah NumPy hadir sebagai penyelamat di dunia Data Science.\n"}, {"insert": "0.1 Apa Itu NumPy?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "NumPy adalah singkatan dari Numerical Python, yaitu library (pustaka tambahan) utama di Python yang dirancang khusus untuk komputasi numerik menggunakan struktur array berkecepatan tinggi.\n"}, {"insert": "Hampir semua library Data Science modern seperti Pandas, Matplotlib, Seaborn, dan scikit-learn dibangun di atas fondasi NumPy.\n"}, {"insert": "0.2 Kenapa NumPy Array Lebih Unggul dari List Python?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "List bawaan Python sangat fleksibel, tetapi lambat saat mengolah ratusan ribu hingga jutaan angka. NumPy Array jauh lebih cepat, lebih hemat memori, dan bisa melakukan operasi matematika secara langsung ke seluruh elemen tanpa menulis perulangan (loop) manual.\n"}, {"insert": "Lebih cepat hingga puluhan kali lipat dibanding List Python biasa karena inti mesinnya ditulis dalam bahasa C."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Lebih hemat memori karena semua elemennya tersimpan rapat dalam satu tipe data yang seragam."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Mendukung operasi vektorisasi (operasi matematika langsung ke seluruh angka sekaligus)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "0.3 Instalasi dan Alur Belajar"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Sebelum menggunakan NumPy, pasang terlebih dahulu melalui terminal dengan perintah pip berikut.\n"}, {"insert": "pip install numpy"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Alur materi: Pengenalan ndarray → Array 1D/2D/N-D → Operasi Matematika & Vektor → Indexing & Slicing → Studi Kasus Terapan."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bekal yang dibutuhkan: pemahaman dasar variabel, list, dan fungsi dari Python Dasar."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'NumPy terutama dipakai untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengirim email otomatis', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Komputasi numerik dengan array', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Desain antarmuka UI aplikasi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat game 3D interaktif', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'NumPy adalah library fundamental di Python untuk Data Science. Apa kepanjangan dari NumPy?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Number Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numerical Python', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Normal Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numeric Platform', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Mengapa Data Scientist lebih memilih NumPy Array dibanding List Python biasa saat mengolah banyak angka?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena List Python tidak bisa menyimpan angka sama sekali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy Array otomatis mengubah angka menjadi teks', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy Array jauh lebih cepat, hemat memori, dan bisa melakukan operasi matematika langsung ke seluruh elemen', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy memiliki antarmuka grafis bawaan', false);

  -- Order 2: Chapter 1: Pengenalan NumPy (215 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan NumPy', '[{"insert": "Chapter 1: Pengenalan NumPy"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Setelah NumPy terpasang, langkah pertama di setiap program Data Science adalah mengimpornya ke dalam kode Python dan mengenal objek intinya yang bernama ndarray.\n"}, {"insert": "1.1 Konvensi Impor dan Objek ndarray"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Di seluruh dunia, programmer Python menggunakan konvensi alias baku import numpy as np agar penulisan kode lebih ringkas dan konsisten.\n"}, {"insert": "Objek utama pada NumPy disebut ndarray (N-dimensional array). Berbeda dengan List Python yang boleh mencampur teks dan angka, seluruh elemen di dalam satu ndarray harus bertipe data sama (homogen).\n"}, {"insert": "import numpy as np"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "arr = np.array([10, 20, 30])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(arr)  # Output: [10 20 30]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "1.2 Membuat Array dan Atribut Penting"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Untuk mengubah sekumpulan angka atau List menjadi NumPy Array, kita menggunakan fungsi np.array(). Setiap ndarray memiliki atribut penting untuk memeriksa struktur datanya:\n"}, {"insert": "arr.shape: menunjukkan bentuk (jumlah baris dan kolom) dari array, misalnya (2, 3)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "arr.ndim: menunjukkan jumlah dimensi array (1 untuk vektor 1D, 2 untuk matriks 2D)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "arr.dtype: menunjukkan tipe data elemen di dalam array (misalnya int64 atau float64)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "arr.size: menunjukkan total keseluruhan jumlah elemen di dalam array."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "1.3 Contoh Pemeriksaan Atribut"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Perhatikan bahwa saat dicetak dengan print(), elemen array NumPy ditampilkan dipisahkan spasi tanpa tanda koma di dalam kurung siku.\n"}, {"insert": "matriks = np.array([[1, 2, 3], [4, 5, 6]])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(matriks.shape)  # (2, 3)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(matriks.ndim)   # 2"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(matriks.dtype)  # int64"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(matriks.size)   # 6"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kode standar yang digunakan programmer di seluruh dunia untuk mengimpor library NumPy adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import numpy as num', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import numpy as np', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'include numpy as np', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'from python import numpy', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Fungsi untuk membuat NumPy Array (ndarray) dari sekumpulan angka dan sifat elemen di dalamnya yang benar adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.list() — elemen bebas beda tipe', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.array() — semua elemen harus bertipe sama (homogen)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.create() — hanya bisa berisi teks', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.table() — maksimal 10 elemen', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Atribut pada ndarray yang digunakan untuk mengetahui bentuk (baris, kolom) array adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arr.shape', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arr.length', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arr.columns', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arr.format', false);

  -- Order 3: Chapter 2: Konsep Array (1D, 2D, N-D) (269 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Konsep Array (1D, 2D, N-D)', '[{"insert": "Chapter 2: Konsep Array (1D, 2D, N-D)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Data di dunia nyata tidak hanya berbentuk deretan satu baris. Foto berwarna berbentuk grid piksel 3 dimensi, sedangkan tabel data berbentuk matriks 2 dimensi. NumPy mampu merepresentasikan semuanya dengan mudah.\n"}, {"insert": "2.1 Array 1D, 2D, dan N-D"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Array 1D (Vektor): deretan angka satu baris, contoh np.array([10, 20, 30]) dengan ndim = 1."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Array 2D (Matriks): memiliki baris dan kolom seperti tabel, contoh np.array([[1, 2], [3, 4]]) dengan ndim = 2."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Array N-D (Tensor): memiliki 3 dimensi atau lebih, sering dipakai untuk data citra (gambar) dan Deep Learning."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2.2 Fungsi Pembangkit Array Otomatis"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Kita tidak perlu mengetik elemen array satu per satu. NumPy menyediakan fungsi pembangkit bawaan yang sangat praktis:\n"}, {"insert": "np.zeros(3)          # [0. 0. 0.]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "np.ones((2, 2))      # [[1. 1.], [1. 1.]] (matriks satu semua)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "np.arange(0, 10, 2)  # [0 2 4 6 8]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "np.linspace(0, 1, 5) # [0. 0.25 0.5 0.75 1.] (5 angka berjarak sama)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "np.zeros(n) membuat array berisi angka 0 bertipe float sebanyak n elemen."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.ones((r, c)) membuat matriks berukuran r×c yang seluruh elemennya bernilai 1."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.arange(start, stop, step) membuat deret angka dengan langkah tertentu (nilai stop tidak ikut masuk)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.linspace(start, stop, num) membuat num angka berjarak sama persis dari start hingga stop."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2.3 Mengubah Bentuk Array dengan reshape()"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Kita dapat mengubah dimensi array menggunakan method arr.reshape(baris, kolom). Syarat wajibnya adalah jumlah total elemen sebelum dan sesudah reshape harus sama persis. Misalnya, arr.reshape(2, 3) hanya bisa dijalankan jika array memiliki tepat 2 × 3 = 6 elemen.\n"}, {"insert": "a = np.arange(1, 7)     # [1 2 3 4 5 6] (6 elemen)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "b = a.reshape(2, 3)     # [[1 2 3], [4 5 6]]"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Hasil dari perintah np.arange(0, 10, 2) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[0 2 4 6 8]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[0 2 4 6 8 10]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[2 4 6 8 10]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[0 1 2 3 4]', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa yang dihasilkan oleh perintah np.linspace(0, 1, 5)?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5 angka acak antara 0 dan 1', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5 angka berjarak sama dari 0 sampai 1', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Array berisi angka 5 sebanyak 1 kali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matriks berukuran 1×5 berisi nol semua', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Jika kita ingin menjalankan arr.reshape(2, 3), berapa jumlah elemen yang wajib dimiliki oleh arr?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5 elemen', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '6 elemen', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '9 elemen', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bebas berapa saja', false);

  -- Order 4: Chapter 3: Operasi Matematika & Vektor (182 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Operasi Matematika & Vektor', '[{"insert": "Chapter 3: Operasi Matematika & Vektor"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Kekuatan terbesar NumPy terletak pada kemampuannya melakukan perhitungan matematika langsung pada seluruh elemen array (vektorisasi) tanpa perlu menulis for-loop yang panjang.\n"}, {"insert": "3.1 Operasi Element-Wise Antar Array"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Ketika dua array berukuran sama dijumlahkan, dikurangi, dikalikan, atau dibagi, NumPy langsung memproses elemen pada posisi yang bersesuaian (element-wise).\n"}, {"insert": "a = np.array([1, 2, 3])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "b = np.array([10, 20, 30])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(a + b)  # [11 22 33]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(a * b)  # [10 40 90]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "3.2 Broadcasting dengan Angka Skalar"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Broadcasting memungkinkan kita mengoperasikan array dengan satu angka tunggal (skalar). Misalnya, menambah + 5 atau mengalikan * 2 pada sebuah array akan otomatis diterapkan ke setiap elemen di dalamnya.\n"}, {"insert": "nilai = np.array([10, 20, 30])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai + 5)  # [15 25 35]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai * 2)  # [20 40 60]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(np.array([1, 2, 3]) * 3)  # [3 6 9]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "3.3 Bandingkan dengan List Python Biasa"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Pada List Python biasa, [1, 2, 3] * 2 justru menduplikasi isi list menjadi [1, 2, 3, 1, 2, 3], bukan mengalikan nilainya. Di NumPy, np.array([1, 2, 3]) * 2 benar-benar mengalikan tiap angka sehingga menghasilkan [2 4 6].\n"}]'::jsonb, 4, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Hasil dari np.array([1, 2, 3]) + np.array([10, 20, 30]) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[1 2 3 10 20 30]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[11 22 33]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[66]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error karena tidak pakai loop', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa yang terjadi jika kita menjalankan operasi arr + 5 pada sebuah NumPy Array?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya elemen pertama yang ditambah 5', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Angka 5 ditambahkan sebagai elemen baru di akhir array', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Angka 5 ditambahkan ke seluruh elemen array secara otomatis (broadcasting)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghasilkan TypeError', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Hasil dari operasi perkalian skalar np.array([10, 20, 30]) * 2 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[10 20 30 10 20 30]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[20 40 60]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[12 22 32]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '120', false);

  -- Order 5: Chapter 4: Indexing & Slicing Array (199 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Indexing & Slicing Array', '[{"insert": "Chapter 4: Indexing & Slicing Array"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Saat bekerja dengan tabel data atau matriks besar, sering kali kita hanya ingin mengambil sebagian elemen, baris tertentu, kolom tertentu, atau data yang memenuhi syarat khusus.\n"}, {"insert": "4.1 Indexing dan Slicing pada Array 1D"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Sama seperti List di Python, indeks pertama NumPy dimulai dari 0. Untuk mengambil potongan elemen (slicing), gunakan format arr[start:stop]. Ingat aturan penting: indeks stop TIDAK ikut terambil!\n"}, {"insert": "arr = np.array([10, 20, 30, 40, 50])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(arr[0])    # 10 (elemen pertama)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(arr[1:4])  # [20 30 40] (indeks 1, 2, 3; indeks 4 tidak ikut)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "4.2 Indexing pada Matriks 2D"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Untuk array 2D (matriks), kita memakai dua indeks yang dipisahkan koma: m[baris, kolom]. Tanda titik dua (:) berarti ''ambil semua''. Jadi m[:, 0] mengambil seluruh baris pada kolom pertama (indeks 0).\n"}, {"insert": "m = np.array([[1, 2, 3], [4, 5, 6]])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(m[0, 1])  # 2 (baris 0, kolom 1)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(m[:, 0])  # [1 4] (semua baris, kolom pertama)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "4.3 Boolean Indexing (Filter Kondisi)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "NumPy mendukung teknik Boolean indexing, yaitu menyaring elemen array berdasarkan kondisi logika (True/False). Contohnya, arr[arr > 3] langsung mengembalikan semua elemen yang nilainya lebih besar dari 3.\n"}, {"insert": "angka = np.array([1, 5, 2, 8, 3, 6])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(angka[angka > 3])  # [5 8 6]"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Jika arr = np.array([10, 20, 30, 40, 50]), maka hasil dari slicing arr[1:4] adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[10 20 30 40]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[20 30 40]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[20 30 40 50]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[30 40 50]', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Untuk mengambil seluruh isi kolom pertama dari sebuah matriks 2D bernama m, sintaks yang tepat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'm[0, :]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'm[:, 0]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'm[1, 1]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'm.first_col()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Teknik penyaringan elemen array menggunakan ekspresi kondisi seperti arr[arr > 3] disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'String indexing', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Boolean indexing', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Loop indexing', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matrix reshaping', false);

  -- Order 6: Chapter 5: Latihan Terapan NumPy (Studi Kasus) (185 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Latihan Terapan NumPy (Studi Kasus)', '[{"insert": "Chapter 5: Latihan Terapan NumPy (Studi Kasus)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Sekarang mari kita gabungkan semua kemampuan NumPy untuk menyelesaikan studi kasus nyata: menganalisis sekumpulan nilai ujian dan data penjualan dengan fungsi agregasi statistik bawaan.\n"}, {"insert": "5.1 Fungsi Agregasi dan Statistik NumPy"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "NumPy menyediakan fungsi cepat untuk merangkum data numerik sekaligus:\n"}, {"insert": "arr.sum() / np.sum(arr): menghitung jumlah total seluruh elemen."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "arr.mean() / np.mean(arr): menghitung nilai rata-rata."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.std(arr): menghitung standar deviasi (sebaran data)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.max(arr) & np.min(arr): mencari nilai terbesar dan terkecil."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.argmax(arr) & np.argmin(arr): mengembalikan INDEKS (posisi) dari nilai terbesar atau terkecil."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "5.2 Studi Kasus: Analisis Nilai Ujian"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "import numpy as np"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "nilai = np.array([70, 85, 92, 68, 95, 80])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai)                # [70 85 92 68 95 80]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai.sum())          # 490"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai.mean())         # 81.666..."}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(np.std(nilai))        # 9.994..."}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(np.argmax(nilai))     # 4 (posisi nilai tertinggi 95)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "lulus = nilai[nilai >= 75]  # [85 92 95 80]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "5.3 Ciri Khas Output print() pada NumPy"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Satu hal visual yang membedakan array NumPy dari List Python saat dicetak memakai print() adalah elemen-elemennya dipisahkan oleh spasi tanpa tanda koma di dalam kurung siku, misalnya [70 85 92 68 95 80]. Ini memudahkan mata membaca baris dan kolom matriks.\n"}]'::jsonb, 4, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi NumPy yang mengembalikan INDEKS (posisi) dari nilai terbesar di dalam array adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.max', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.argmax', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.top', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.findmax', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Fungsi NumPy yang digunakan untuk menghitung standar deviasi (sebaran data) dari sebuah array adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.dev()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.std()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.spread()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.avg()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Tampilan khas sebuah NumPy Array saat dicetak ke layar menggunakan print() adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dibungkus kurung kurawal dan dipisahkan titik koma', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dipisahkan spasi tanpa tanda koma di dalam kurung siku', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selalu diawali tulisan ''array:'' di depan tiap angka', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dicetak menurun satu baris satu angka tanpa kurung', false);

  -- ==========================================================================
  -- Materi 3 - Pandas (6 Chapters: Chapter 0 - Chapter 5)
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 3 - Pandas' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 3 - Pandas tidak ditemukan.';
  END IF;

  -- Hapus HANYA chapter & soal QUIZ lama milik materi ini (FINAL_PRACTICE & OVERALL_EXAM TETAP UTUH!)
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE q.question_type = 'QUIZ'
      AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id)
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'QUIZ'
    AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id);
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 0: Introduction — Excel-nya Python (165 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Excel-nya Python', '[{"insert": "Chapter 0: Introduction — Excel-nya Python"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Jika NumPy adalah kalkulator super cepat untuk angka, maka Pandas adalah ''Microsoft Excel bertenaga roket'' di dalam Python yang dibuat khusus untuk mengelola data berbentuk tabel.\n"}, {"insert": "0.1 Apa Itu Pandas?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Nama Pandas berasal dari istilah Panel Data (istilah ekonometrika untuk kumpulan data terstruktur multi-dimensi). Fungsi utama library Pandas dalam Data Science adalah memanipulasi, membersihkan, dan menganalisis data berbentuk tabel yang terdiri dari baris dan kolom.\n"}, {"insert": "0.2 Mengapa Pandas Lebih Unggul dari Excel?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Microsoft Excel sangat bagus untuk tabel kecil hingga puluhan ribu baris. Namun ketika perusahaan memiliki data transaksi berukuran raksasa (ratusan ribu hingga jutaan baris), Excel sering menjadi sangat lambat atau bahkan hang.\n"}, {"insert": "Dengan Pandas, kita bisa memproses jutaan baris data dalam hitungan detik, menulis alur pembersihan data yang otomatis dapat diulang kapan saja, serta langsung menghubungkannya dengan library visualisasi dan Machine Learning.\n"}, {"insert": "0.3 Instalasi dan Alias Baku"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Pasang Pandas dengan pip install pandas, lalu impor menggunakan konvensi alias standar pd.\n"}, {"insert": "pip install pandas"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Nama library Pandas diambil dari singkatan istilah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Python Data System', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Panel Data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Parallel Analysis Data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Panda Animal Script', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Mengapa Data Scientist lebih memilih Pandas dibanding Microsoft Excel saat mengolah data perusahaan berskala besar?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Excel tidak bisa menjumlahkan angka', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Pandas dapat memproses jutaan baris data dengan cepat dan otomatis tanpa membuat komputer hang', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Pandas hanya bisa dipakai tanpa komputer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena file Pandas tidak memakan ruang penyimpanan', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Cara baku mengimpor library Pandas dengan alias standarnya di Python adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pds', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pd', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pd as pandas', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'use pandas as pd', false);

  -- Order 2: Chapter 1: Pengenalan DataFrame & Series (165 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan DataFrame & Series', '[{"insert": "Chapter 1: Pengenalan DataFrame & Series"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Seluruh pekerjaan di Pandas bertumpu pada dua struktur data utama: Series dan DataFrame. Memahami perbedaan keduanya adalah kunci utama menguasai manipulasi data tabel.\n"}, {"insert": "1.1 Series vs DataFrame"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Series: struktur data 1 dimensi yang mewakili SATU kolom tunggal beserta indeksnya (mirip satu kolom di Excel)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "DataFrame: struktur data tabel 2 dimensi utuh yang terdiri dari banyak baris dan banyak kolom (mirip satu lembar kerja penuh di Excel)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Index: deretan label atau angka otomatis (0, 1, 2, ...) yang muncul di sisi paling kiri Series maupun DataFrame untuk menandai identitas setiap baris."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "1.2 Membuat DataFrame dan Inspeksi Awal"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Biasakan langsung menjalankan df.shape, df.info(), dan df.describe() setiap kali menerima dataset baru agar kamu langsung tahu ukuran tabel, tipe kolom, dan statistik dasarnya.\n"}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "data = {''nama'': [''Ani'', ''Budi'', ''Citra''], ''nilai'': [85, 90, 78]}"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df = pd.DataFrame(data)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(df.shape)     # (3, 2) -> (jumlah baris, jumlah kolom)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(df.info())    # melihat tipe data & jumlah non-null"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(df.describe()) # ringkasan statistik kolom numerik"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Struktur data Pandas yang mewakili 1 kolom tunggal (1 dimensi) disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matrix', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tuple', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Struktur data tabel 2D utuh pada Pandas yang memiliki banyak baris dan banyak kolom disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dictionary', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ArrayList', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Angka otomatis 0, 1, 2, ... yang berada di sisi paling kiri DataFrame untuk menandai tiap baris dinamakan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Header', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Index', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Primary Key', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Footer', false);

  -- Order 3: Chapter 2: Membaca Data (CSV, Excel) (128 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Membaca Data (CSV, Excel)', '[{"insert": "Chapter 2: Membaca Data (CSV, Excel)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Di dunia kerja, data hampir selalu datang dalam bentuk file eksternal seperti CSV (Comma-Separated Values) atau spreadsheet Excel (.xlsx). Pandas bisa membacanya hanya dalam satu baris kode.\n"}, {"insert": "2.1 Membaca CSV dan Excel"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df_csv = pd.read_csv(''penjualan.csv'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df_xls = pd.read_excel(''laporan.xlsx'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "pd.read_csv(''nama_file.csv''): membaca file teks berformat CSV ke dalam DataFrame."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "pd.read_excel(''nama_file.xlsx''): membaca file Microsoft Excel ke dalam DataFrame."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2.2 Memeriksa Data yang Baru Dimuat"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Setelah data berhasil dimuat, jangan langsung memprosesnya tanpa dicek. Gunakan empat perintah inspeksi wajib berikut:\n"}, {"insert": "df.head(): menampilkan 5 baris pertama tabel untuk melihat gambaran isi data."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df.shape: mengembalikan tuple (jumlah baris, jumlah kolom)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df.info(): menampilkan daftar kolom, tipe data (int, float, object), dan jumlah data non-null."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df.describe(): menampilkan ringkasan statistik kolom numerik (count, mean, std, min, max)."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi Pandas yang digunakan untuk membaca file berformat CSV adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.open_csv()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.read_csv()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.load_csv()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.import_csv()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Untuk membaca file spreadsheet Excel (.xlsx) menggunakan Pandas, fungsi yang tepat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.read_excel()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.read_sheet()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.get_xlsx()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.open_excel()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Method Pandas untuk melihat tipe data tiap kolom beserta jumlah nilai yang tidak kosong (non-null) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.head()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.info()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.tail()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.print()', false);

  -- Order 4: Chapter 3: Filtering & Selection Data (175 kata, ~5 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Filtering & Selection Data', '[{"insert": "Chapter 3: Filtering & Selection Data"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Dataset mentah sering berisi ribuan baris dan puluhan kolom. Kita perlu memilih bagian tertentu, menyaring baris berdasarkan syarat, mengurutkan data, hingga menggabungkan beberapa tabel.\n"}, {"insert": "3.1 Seleksi Baris & Kolom: loc vs iloc"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "df.loc[0, ''nama'']   # berdasarkan label"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df.iloc[0, 1]       # berdasarkan posisi angka (baris 0, kolom 1)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df.loc[baris, kolom]: memilih data berdasarkan LABEL (nama indeks dan nama kolom)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df.iloc[baris, kolom]: memilih data berdasarkan POSISI ANGKA (urutan indeks mulai dari 0, misal df.iloc[0:5])."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "3.2 Filtering Kondisi dan Pengurutan"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Untuk menyaring baris berdasarkan lebih dari satu syarat, gunakan tanda kurung pada setiap syarat dan hubungkan dengan operator & untuk ''DAN'' atau | untuk ''ATAU''. Untuk mengurutkan baris berdasarkan nilai kolom, gunakan method sort_values().\n"}, {"insert": "lulus_a = df[(df[''nilai''] >= 80) & (df[''kehadiran''] >= 75)]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "terurut = df.sort_values(''nilai'', ascending=False)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "3.3 Mengelompokkan (groupby) dan Menggabungkan (merge)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Jika ingin menghitung rata-rata atau total per kategori (misal rata-rata nilai per kelas), gunakan groupby(). Sedangkan untuk menggabungkan dua DataFrame berdasarkan kolom kunci yang sama (seperti JOIN di SQL), gunakan merge().\n"}, {"insert": "rata_kelas = df.groupby(''kelas'')[''nilai''].mean()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "gabungan = pd.merge(df_siswa, df_nilai, on=''nim'')"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 5, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Untuk memilih baris dan kolom pada DataFrame berdasarkan POSISI ANGKA (indeks integer), kita menggunakan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'loc', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'iloc', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'select', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'filter', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Saat menggabungkan dua syarat kondisi ''DAN'' pada filtering Pandas, operator yang digunakan adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'and', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '&', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '&&', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '+', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Method Pandas yang digunakan untuk mengurutkan baris DataFrame berdasarkan nilai suatu kolom adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.order_by()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.sort_values()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.arrange()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.rank_rows()', false);

  -- Order 5: Chapter 4: Mengolah Data (Handling Missing Values) (152 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Mengolah Data (Handling Missing Values)', '[{"insert": "Chapter 4: Mengolah Data (Handling Missing Values)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Data dari lapangan hampir tidak pernah sempurna: sering ada kolom kosong (NaN / Not a Number), baris duplikat, atau nama kolom yang berantakan. Membersihkan data (data cleaning) adalah tahap paling krusial sebelum analisis.\n"}, {"insert": "4.1 Mendeteksi Data Kosong (Missing Values)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Di Pandas, nilai kosong direpresentasikan sebagai NaN. Gunakan df.isna().sum() untuk menghitung berapa banyak sel kosong di setiap kolom.\n"}, {"insert": "print(df.isna().sum())  # jumlah nilai kosong per kolom"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "4.2 Mengisi (fillna) vs Membuang (dropna)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Ada dua strategi utama menangani nilai kosong tergantung kondisi datanya:\n"}, {"insert": "df[''nilai''] = df[''nilai''].fillna(df[''nilai''].mean())"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df_bersih = df.dropna()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df.fillna(nilai): MENGISI sel yang kosong dengan nilai tertentu (misalnya 0, teks ''Tidak Diketahui'', atau rata-rata/median kolom)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df.dropna(): MEMBUANG seluruh baris yang mengandung nilai kosong (NaN)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "4.3 Menghapus Duplikat & Mengganti Nama Kolom"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Selain nilai kosong, pastikan tabel bersih dari baris ganda dengan drop_duplicates() dan rapikan nama kolom agar mudah dibaca menggunakan rename().\n"}, {"insert": "df = df.drop_duplicates()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df = df.rename(columns={''nm_mhs'': ''nama_mahasiswa''})"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Method Pandas yang digunakan untuk MENGISI nilai kosong (NaN) dengan nilai pengganti adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'dropna()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'fillna()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'isna()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'replace_zero()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Untuk menghitung jumlah nilai kosong (NaN) pada setiap kolom DataFrame, perintah yang tepat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.empty().count()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.isna().sum()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.null_total()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.missing()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Method Pandas yang dipakai untuk mengganti nama kolom DataFrame menjadi lebih rapi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.change_col()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.rename()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.retitle()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.edit_header()', false);

  -- Order 6: Chapter 5: Ekspor Data Hasil Olahan (136 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Ekspor Data Hasil Olahan', '[{"insert": "Chapter 5: Ekspor Data Hasil Olahan"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Setelah data selesai dibaca, disaring, digabung, dan dibersihkan, langkah terakhir dalam pipeline pengolahan data adalah mengekspor hasilnya agar bisa dibagikan ke tim atau dipakai tahap pemodelan berikutnya.\n"}, {"insert": "5.1 Menyimpan ke CSV dan Excel"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Pandas memudahkan kita menyimpan DataFrame kembali menjadi file CSV atau Excel dengan method to_csv() dan to_excel().\n"}, {"insert": "df_bersih.to_csv(''hasil_bersih.csv'', index=False)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df_bersih.to_excel(''hasil_bersih.xlsx'', index=False)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Parameter index=False sangat penting untuk mencegah kolom angka indeks (0, 1, 2, ...) ikut tersimpan sebagai kolom tambahan di file hasil."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Jika index=False tidak ditulis, file CSV hasil ekspor akan memunculkan kolom ekstra bernama ''Unnamed: 0'' saat dibaca ulang."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "5.2 Rangkuman Alur Lengkap Pandas"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Dalam proyek nyata, kamu akan rutin menggabungkan fungsi-fungsi Pandas secara berurutan: muat data (read_csv), bersihkan (dropna/fillna/drop_duplicates), kelompokkan (groupby) atau gabungkan dua tabel berdasarkan kolom kunci (merge), lalu simpan hasil akhirnya (to_csv dengan index=False).\n"}]'::jsonb, 4, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Parameter pada df.to_csv() yang mencegah kolom indeks (0, 1, 2, ...) ikut tersimpan ke dalam file hasil adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'header=False', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'index=False', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'no_index=True', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'skip_id=True', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Untuk menghitung ringkasan seperti rata-rata nilai per kelompok kelas sebelum diekspor, method Pandas yang digunakan adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.split_by()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.groupby()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.cluster()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.divide()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Untuk menggabungkan dua DataFrame yang berbeda berdasarkan kolom kunci yang sama (seperti NIM), kita menggunakan fungsi ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.combine_key()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.merge()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.attach()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.link()', false);

  -- ==========================================================================
  -- Materi 4 - Data Visualization (6 Chapters: Chapter 0 - Chapter 5)
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 4 - Data Visualization' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 4 - Data Visualization tidak ditemukan.';
  END IF;

  -- Hapus HANYA chapter & soal QUIZ lama milik materi ini (FINAL_PRACTICE & OVERALL_EXAM TETAP UTUH!)
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE q.question_type = 'QUIZ'
      AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id)
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'QUIZ'
    AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id);
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 0: Introduction — Sekali Lihat, Langsung Paham (136 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Sekali Lihat, Langsung Paham', '[{"insert": "Chapter 0: Introduction — Sekali Lihat, Langsung Paham"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Otak manusia jauh lebih cepat menangkap pola dari gambar daripada membaca ribuan baris angka di tabel. Di sinilah peran penting Data Visualization dalam menyampaikan hasil analisis kepada audiens.\n"}, {"insert": "0.1 Tujuan Utama Visualisasi Data"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Tujuan utama visualisasi data adalah mengubah kumpulan angka dan teks yang rumit menjadi grafik visual yang jelas agar pola, tren, dan informasi di dalamnya lebih mudah dipahami dengan cepat.\n"}, {"insert": "0.2 Dua Library Visualisasi Populer di Python"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Di ekosistem Python, ada dua library visualisasi data yang paling sering digunakan secara berdampingan:\n"}, {"insert": "pip install matplotlib seaborn"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Matplotlib: library visualisasi dasar yang menjadi pondasi utama menggambar berbagai jenis grafik di Python."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Seaborn: library visualisasi statistik yang dibangun di atas Matplotlib. Kelebihan Seaborn adalah menghasilkan grafik dengan tampilan yang lebih estetik, modern, dan rapi dengan kode yang lebih ringkas."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa tujuan utama dari melakukan Visualisasi Data?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menyembunyikan angka asli agar tidak diketahui orang lain', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah angka menjadi gambar (grafik) agar pola dan informasi lebih mudah dipahami', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memperbesar ukuran file laporan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menggantikan database penyimpanan', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Dua library Python yang paling populer digunakan untuk membuat visualisasi data adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NumPy dan Requests', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib dan Seaborn', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Flask dan Django', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'PyGame dan Tkinter', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa kelebihan utama library Seaborn dibandingkan Matplotlib biasa?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn tidak membutuhkan Python sama sekali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn menghasilkan grafik yang lebih modern dan estetik dengan kode yang lebih ringkas di atas Matplotlib', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn hanya bisa menampilkan tabel teks', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn menggantikan fungsi sistem operasi', false);

  -- Order 2: Chapter 1: Pengenalan Visualisasi Data (142 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan Visualisasi Data', '[{"insert": "Chapter 1: Pengenalan Visualisasi Data"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Sebelum menggambar berbagai jenis diagram, kita perlu mengenal struktur dasar kode Matplotlib agar grafik yang dibuat selalu informatif, lengkap dengan judul dan keterangan sumbu.\n"}, {"insert": "1.1 Impor Standar dan Anatomi Grafik"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Modul utama Matplotlib yang dipakai untuk menggambar grafik adalah pyplot, dengan konvensi impor standar import matplotlib.pyplot as plt. Sedangkan Seaborn lazim diimpor dengan import seaborn as sns.\n"}, {"insert": "import matplotlib.pyplot as plt"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "import seaborn as sns"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "1.2 Melengkapi Judul, Label Sumbu, dan Menampilkan Grafik"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Grafik tanpa judul dan label sumbu bisa membingungkan pembaca. Gunakan fungsi-fungsi inti Matplotlib berikut:\n"}, {"insert": "plt.plot([1, 2, 3], [10, 20, 25])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.title(''Pertumbuhan Pengguna'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.xlabel(''Bulan'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.ylabel(''Jumlah Pengguna'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.show()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.title(''Judul Grafik''): memberi judul utama di bagian atas grafik."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "plt.xlabel(''Nama Sumbu X''): memberi label keterangan pada sumbu horizontal (X)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "plt.ylabel(''Nama Sumbu Y''): memberi label keterangan pada sumbu vertikal (Y)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "plt.show(): perintah wajib untuk menampilkan jendela grafik ke layar."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Perintah impor standar untuk modul gambar Matplotlib di Python adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import matplotlib as mpl_plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import matplotlib.pyplot as plt', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'from chart import plt', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pyplot.matplotlib as plt', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi Matplotlib yang digunakan untuk menampilkan jendela grafik ke layar adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.display()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.show()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.render()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.open()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Fungsi Matplotlib untuk memberi keterangan nama pada sumbu horizontal (sumbu X) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.title()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.xlabel()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.ylabel()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.xname()', false);

  -- Order 3: Chapter 2: Diagram Batang (Bar Chart) (163 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Diagram Batang (Bar Chart)', '[{"insert": "Chapter 2: Diagram Batang (Bar Chart)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Diagram batang (Bar Chart) adalah salah satu grafik paling populer dan paling mudah dibaca ketika kita ingin membandingkan nilai antar beberapa kategori yang berbeda.\n"}, {"insert": "2.1 Kapan Menggunakan Bar Chart?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Bar Chart paling cocok untuk membandingkan jumlah atau nilai antar kategori diskrit. Contohnya: membandingkan rasa Indomie paling favorit (Mie Goreng, Kari Ayam, Soto Mie) berdasarkan jumlah pembeli di kantin, atau membandingkan jumlah mahasiswa per prodi.\n"}, {"insert": "2.2 Membuat Bar Chart dengan plt.bar()"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Di Matplotlib, fungsi plt.bar(kategori, nilai) membuat diagram batang vertikal. Jika nama kategorinya panjang, gunakan plt.barh() untuk batang horizontal. Di Seaborn, kita juga bisa memakai sns.barplot().\n"}, {"insert": "import matplotlib.pyplot as plt"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "rasa = [''Mie Goreng'', ''Kari Ayam'', ''Soto Mie'']"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "pembeli = [45, 25, 30]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.bar(rasa, pembeli)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.title(''Rasa Indomie Terfavorit di Kantin'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.ylabel(''Jumlah Pembeli'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.show()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "2.3 Tips Praktik Terbaik Bar Chart"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Selalu mulai sumbu nilai (Y) dari angka 0 agar perbandingan tinggi batang jujur dan tidak menipu mata."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Urutkan batang dari tertinggi ke terendah jika kategori tidak punya urutan alami."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Bar Chart (Diagram Batang) paling cocok digunakan untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menampilkan proporsi persentase dari 100% saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membandingkan jumlah atau nilai antar kategori', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengukur korelasi dua variabel numerik kontinu', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menampilkan struktur kode program', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi Matplotlib yang digunakan untuk membuat diagram batang vertikal adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.plot()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.bar()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.pie()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.scatter()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Jika kamu ingin membandingkan ''Rasa Indomie paling favorit'' (Mie Goreng, Kari Ayam, Soto Mie) berdasarkan jumlah pembeli di kantin, grafik apa yang paling tepat?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart (Diagram Batang)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Box Plot', false);

  -- Order 4: Chapter 3: Diagram Garis (Line Chart) (143 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Diagram Garis (Line Chart)', '[{"insert": "Chapter 3: Diagram Garis (Line Chart)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Saat data kamu dicatat secara berurutan menurut waktu — seperti suhu harian, harga saham bulanan, atau jumlah mahasiswa dari tahun ke tahun — diagram garis (Line Chart) adalah pilihan terbaik.\n"}, {"insert": "3.1 Kapan Menggunakan Line Chart?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Line Chart adalah grafik terbaik untuk menunjukkan tren perubahan (naik, turun, atau stabil) dari waktu ke waktu (time series). Contohnya menampilkan kenaikan jumlah mahasiswa UNSIKA dari tahun 2020 hingga 2026.\n"}, {"insert": "3.2 Membuat Line Chart dengan plt.plot()"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Di Matplotlib, kita membuat grafik garis dengan fungsi plt.plot(x, y). Kita bisa menambahkan marker=''o'' untuk menandai setiap titik data, plt.grid(True) untuk garis bantu, serta plt.legend() jika ada lebih dari satu garis.\n"}, {"insert": "import matplotlib.pyplot as plt"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "tahun = [2020, 2021, 2022, 2023, 2024, 2025, 2026]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "mhs = [3200, 3500, 3900, 4200, 4600, 5000, 5400]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.plot(tahun, mhs, marker=''o'', label=''Mahasiswa Baru'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.title(''Kenaikan Jumlah Mahasiswa 2020-2026'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.xlabel(''Tahun'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.ylabel(''Jumlah'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.legend()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.show()"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Grafik terbaik untuk menunjukkan tren perubahan data dari waktu ke waktu adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Box Plot', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi Matplotlib yang digunakan untuk menggambar grafik garis adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.line()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.plot()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.trend()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.curve()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Kamu diminta menampilkan data ''Kenaikan jumlah mahasiswa UNSIKA dari tahun 2020 hingga 2026''. Jenis grafik apa yang paling sesuai?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart (Grafik Garis)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram', false);

  -- Order 5: Chapter 4: Diagram Lingkaran (Pie Chart) & Scatter Plot (165 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Diagram Lingkaran (Pie Chart) & Scatter Plot', '[{"insert": "Chapter 4: Diagram Lingkaran (Pie Chart) & Scatter Plot"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Selain membandingkan kategori dan tren waktu, kita sering ingin melihat pembagian proporsi dari 100% total atau mengamati apakah dua variabel angka saling berhubungan.\n"}, {"insert": "4.1 Pie Chart untuk Proporsi Bagian terhadap Total"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Pie Chart cocok untuk menampilkan proporsi atau persentase bagian terhadap keseluruhan (total 100%), misalnya pangsa pasar atau pembagian anggaran. Gunakan fungsi plt.pie().\n"}, {"insert": "Parameter autopct=''%1.1f%%'' pada plt.pie() berfungsi menampilkan angka persentase secara otomatis pada setiap irisan lingkaran. Usahakan jumlah kategori tidak lebih dari 5 agar mudah dibaca.\n"}, {"insert": "divisi = [''Web'', ''AI'', ''Data'', ''Net'']"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "anggota = [35, 25, 25, 15]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.pie(anggota, labels=divisi, autopct=''%1.1f%%'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.title(''Proporsi Anggota per Bidang'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.show()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "4.2 Scatter Plot untuk Hubungan Dua Variabel Numerik"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Scatter Plot (diagram pencar) adalah grafik terbaik untuk melihat hubungan atau korelasi antara dua variabel numerik, misalnya hubungan antara jam belajar dengan nilai ujian. Gunakan fungsi plt.scatter(x, y).\n"}, {"insert": "jam_belajar = [1, 2, 3, 4, 5, 6]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "nilai_ujian = [55, 62, 70, 78, 85, 93]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.scatter(jam_belajar, nilai_ujian)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.xlabel(''Jam Belajar'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.ylabel(''Nilai Ujian'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.show()"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Hubungan (korelasi) antara dua variabel numerik, seperti jam belajar terhadap nilai ujian, paling tepat ditampilkan dengan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Donut Chart', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Grafik yang digunakan untuk menampilkan proporsi bagian terhadap keseluruhan (total 100%) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa fungsi parameter autopct pada fungsi plt.pie() di Matplotlib?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah warna latar belakang grafik', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menampilkan persentase pada setiap irisan pie chart', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengurutkan irisan dari kecil ke besar', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menambahkan animasi putaran', false);

  -- Order 6: Chapter 5: Memilih Jenis Visualisasi yang Tepat (155 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Memilih Jenis Visualisasi yang Tepat', '[{"insert": "Chapter 5: Memilih Jenis Visualisasi yang Tepat"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Memilih grafik yang salah bisa membuat pesan data kabur atau menyesatkan. Di bab penutup ini kita mengenal dua grafik statistik penting — Histogram dan Box Plot — serta prinsip desain grafik yang baik.\n"}, {"insert": "5.1 Histogram & Box Plot untuk Distribusi Data"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "plt.hist(nilai_ujian, bins=10)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.boxplot(nilai_ujian)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Histogram (plt.hist()): dipakai untuk melihat sebaran (distribusi) frekuensi dari satu variabel data numerik."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Box Plot (plt.boxplot() / sns.boxplot()): menampilkan ringkasan statistik penting dalam satu gambar, yaitu median, kuartil (Q1 dan Q3), rentang, serta titik outlier (pencilan)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "5.2 Panduan Memilih Grafik dan Desain Bersih"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Perbandingan kategori → Bar Chart; Tren waktu → Line Chart; Proporsi total → Pie Chart."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Hubungan 2 angka → Scatter Plot; Sebaran/distribusi angka → Histogram; Median, kuartil, & outlier → Box Plot."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Prinsip warna: gunakan warna secara bijak untuk menonjolkan pesan utama, bukan sekadar ramai warna."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Hindari dekorasi berlebihan (efek 3D atau garis grid terlalu tebal) agar pembaca fokus pada data."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Untuk melihat sebaran (distribusi) frekuensi dari data numerik, jenis grafik yang paling tepat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart Kategori', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Jenis grafik statistik yang menampilkan median, kuartil, dan outlier dalam satu tampilan ringkas adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Box Plot', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Area Chart', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Dalam prinsip desain visualisasi data yang baik, warna sebaiknya digunakan untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat setiap batang berbeda warna pelangi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menonjolkan pesan utama pada grafik', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menyamarkan sumbu X dan Y', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus kebutuhan judul grafik', false);

  -- ==========================================================================
  -- Materi 5 - Statistik Dasar (6 Chapters: Chapter 0 - Chapter 5)
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 5 - Statistik Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 5 - Statistik Dasar tidak ditemukan.';
  END IF;

  -- Hapus HANYA chapter & soal QUIZ lama milik materi ini (FINAL_PRACTICE & OVERALL_EXAM TETAP UTUH!)
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE q.question_type = 'QUIZ'
      AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id)
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'QUIZ'
    AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id);
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 0: Introduction — Statistik Itu Seru! (118 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Statistik Itu Seru!', '[{"insert": "Chapter 0: Introduction — Statistik Itu Seru!"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Tanpa statistik, ribuan baris angka di spreadsheet hanyalah deretan angka tanpa makna. Statistik adalah ''kacamata'' sekaligus ''kompas'' yang membantu kita membaca cerita dan pola di balik data.\n"}, {"insert": "0.1 Mengapa Statistik Penting di Data Science?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Statistik membantu kita mengubah data mentah menjadi informasi yang bermakna untuk mengambil keputusan berbasis bukti, bukan sekadar tebakan.\n"}, {"insert": "Sebelum membangun model prediksi Machine Learning, statistik dasar berfungsi sebagai ''kompas'' untuk memahami distribusi data, mendeteksi anomali, dan memastikan data siap dilatih.\n"}, {"insert": "0.2 Alur Belajar Statistik Dasar"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Konsep dasar: statistik deskriptif vs inferensial, populasi vs sampel, serta tipe data."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Ukuran pemusatan: Mean, Median, Modus, dan pengaruh Outlier."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Ukuran penyebaran: Range, Variansi, dan Standar Deviasi."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Distribusi Normal dan interpretasi korelasi."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Secara umum, statistik membantu kita untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus seluruh data perusahaan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah data menjadi informasi yang bermakna', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti bahasa pemrograman Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat animasi antarmuka', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa fungsi utama mempelajari statistika dasar sebelum membuat model prediksi Machine Learning?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar tidak perlu menggunakan dataset sama sekali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sebagai ''kompas'' untuk membaca cerita dan pola di balik kumpulan angka', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk mempercepat koneksi internet', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sebagai pengganti library Matplotlib', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Pengambilan keputusan yang didukung oleh analisis statistik disebut pengambilan keputusan berbasis ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tebakan acak', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bukti data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Asumsi pribadi tanpa angka', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Desain warna', false);

  -- Order 2: Chapter 1: Pengenalan Statistik untuk Data Science (160 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan Statistik untuk Data Science', '[{"insert": "Chapter 1: Pengenalan Statistik untuk Data Science"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Sebelum menghitung rumus, seorang Data Scientist harus memahami dua cabang besar statistik, perbedaan populasi dan sampel, serta jenis data yang sedang dihadapi.\n"}, {"insert": "1.1 Statistik Deskriptif vs Inferensial"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Statistik Deskriptif: bertujuan meringkas dan menggambarkan data yang sudah ada (misalnya menghitung rata-rata, median, persentase, dan grafik)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Statistik Inferensial: bertujuan menarik kesimpulan atau prediksi tentang populasi besar berdasarkan sebagian sampel (misalnya uji hipotesis dan interval kepercayaan)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "1.2 Populasi vs Sampel"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Populasi adalah keseluruhan objek yang ingin diteliti (misalnya seluruh mahasiswa satu universitas). Karena meneliti seluruh populasi sering mahal dan lama, kita mengambil Sampel, yaitu sebagian kecil dari populasi yang diamati.\n"}, {"insert": "Syarat terpenting sampel yang baik adalah harus representatif (benar-benar mewakili karakteristik populasi) dan diambil secara acak tanpa bias.\n"}, {"insert": "1.3 Data Kategorikal vs Numerik"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Data Kategorikal: data berupa label, kelompok, atau kategori (contoh: warna favorit, jenis kelamin, nama program studi)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Data Numerik: data berupa angka terukur yang bisa dihitung secara matematis (contoh: tinggi badan, gaji, nilai ujian)."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Sebagian kecil dari populasi yang diambil untuk diamati dan dianalisis disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Populasi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sampel', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Outlier', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variansi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Cabang statistik yang berfungsi meringkas dan menggambarkan data yang ada disebut statistik ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Deskriptif', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Inferensial', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kriptografis', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kompilatif', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Manakah di bawah ini yang merupakan contoh data kategorikal?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tinggi badan dalam cm', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Warna favorit (Merah, Biru, Hijau)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Suhu ruangan dalam Celcius', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Durasi lari dalam detik', false);

  -- Order 3: Chapter 2: Ukuran Pemusatan: Mean, Median, Modus (198 kata, ~5 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Ukuran Pemusatan: Mean, Median, Modus', '[{"insert": "Chapter 2: Ukuran Pemusatan: Mean, Median, Modus"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Saat melihat sekumpulan angka, pertanyaan pertama yang biasanya muncul adalah: ''Berapa nilai pusat atau gambaran umumnya?'' Untuk menjawabnya, kita memakai tiga serangkai ukuran pemusatan (Central Tendency).\n"}, {"insert": "2.1 Mean, Median, dan Modus"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Mean (Rata-rata): jumlah seluruh data dibagi banyaknya data. Contoh: Mean dari 10, 20, 30 adalah (10+20+30)/3 = 20."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Median (Nilai Tengah): nilai di posisi tengah setelah data diurutkan dari terkecil ke terbesar. Contoh: data 3, 1, 7, 5, 9 diurutkan menjadi 1, 3, 5, 7, 9 → Median = 5. Jika jumlah data genap (misal 2, 4, 6, 8), Median = (4+6)/2 = 5."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Modus: nilai atau kategori yang paling sering muncul. Contoh: mencari rasa seblak yang paling banyak dipesan mahasiswa hari ini."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2.2 Outlier (Pencilan) dan Kenapa Median Lebih Kebal"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Outlier (pencilan) adalah titik data yang nilainya sangat menyimpang atau ekstrem jauh dari pola umum data lain — misalnya karena kesalahan input manusia (human error) seperti usia mahasiswa tercatat ''200 tahun'', atau satu orang bergaji miliaran di antara karyawan biasa.\n"}, {"insert": "Kelemahan utama Mean adalah sangat sensitif dan mudah rusak oleh adanya Outlier. Sebaliknya, Median adalah ukuran pemusatan yang PALING tahan (kebal) terhadap Outlier karena hanya melihat posisi tengah data.\n"}]'::jsonb, 5, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Median (nilai tengah) dari kumpulan data 3, 1, 7, 5, 9 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '7', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '9', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Jika kamu ingin mengetahui ''rasa seblak apa yang paling banyak dipesan mahasiswa hari ini'', ukuran pemusatan yang paling tepat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus (nilai yang paling sering muncul)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Range', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variansi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Mengapa Median sering lebih disukai dibanding Mean ketika dataset mengandung angka ekstrem?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median selalu lebih besar daripada Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median kebal terhadap Outlier (pencilan), sedangkan Mean sangat sensitif dan mudah rusak', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median tidak perlu mengurutkan data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Mean hanya bisa dipakai untuk data teks', false);

  -- Order 4: Chapter 3: Ukuran Penyebaran: Variansi & Standar Deviasi (186 kata, ~5 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Ukuran Penyebaran: Variansi & Standar Deviasi', '[{"insert": "Chapter 3: Ukuran Penyebaran: Variansi & Standar Deviasi"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Dua kelas bisa memiliki nilai rata-rata (Mean) yang sama persis, yaitu 80, tetapi kondisi siswanya sangat berbeda: kelas pertama nilainya kompak di kisaran 78–82, sedangkan kelas kedua ada yang 40 dan ada yang 100. Untuk melihat perbedaan itu, kita butuh ukuran penyebaran.\n"}, {"insert": "3.1 Range, Variansi, dan Standar Deviasi"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Range (Jangkauan): selisih nilai maksimum dikurangi nilai minimum. Contoh: Range dari 5, 9, 12, 20 adalah 20 - 5 = 15."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Variansi: rata-rata dari kuadrat selisih setiap titik data terhadap nilai mean-nya."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Standar Deviasi (SD): akar kuadrat dari variansi. Keunggulannya adalah satuan Standar Deviasi sama dengan satuan data asli sehingga jauh lebih mudah ditafsirkan. Di Python kita menghitungnya dengan np.std()."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "3.2 Cara Membaca Nilai Standar Deviasi"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Fungsi utama Standar Deviasi adalah mengukur tingkat sebaran atau ke-jomplang-an data dari rata-ratanya:\n"}, {"insert": "Standar Deviasi KECIL (misal Tim X punya Mean 80 dan SD = 2): artinya nilai anggota tim sangat kompak / mirip satu sama lain."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Standar Deviasi BESAR (misal Tim Y punya Mean 80 dan SD = 15): artinya kemampuan anggota tim jomplang (ada yang sangat tinggi dan ada yang sangat rendah)."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 5, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Secara matematis, Standar Deviasi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kuadrat dari rata-rata', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Akar kuadrat dari variansi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selisih maksimum dan minimum', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nilai yang paling sering muncul', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Tim X dan Tim Y sama-sama memiliki Mean skor 80. Tim X memiliki Standar Deviasi 2, sedangkan Tim Y memiliki Standar Deviasi 15. Kesimpulan yang tepat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tim Y lebih kompak daripada Tim X', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Anggota Tim X kemampuannya kompak (mirip-mirip), sedangkan Tim Y jomplang', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Total skor Tim Y pasti lebih tinggi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Keduanya memiliki sebaran data yang identik', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Satuan dari Standar Deviasi dibandingkan dengan data aslinya adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selalu kuadrat dari satuan data asli', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sama dengan satuan data asli', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak memiliki satuan sama sekali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selalu dalam bentuk persen', false);

  -- Order 5: Chapter 4: Distribusi Data (Normal Distribution) (152 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Distribusi Data (Normal Distribution)', '[{"insert": "Chapter 4: Distribusi Data (Normal Distribution)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Banyak fenomena alam dan sosial — seperti tinggi badan manusia, nilai ujian ribuan siswa, hingga ukuran produk pabrik — mengikuti pola sebaran khas yang disebut Distribusi Normal.\n"}, {"insert": "4.1 Karakteristik Distribusi Normal"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Distribusi Normal memiliki kurva simetris berbentuk lonceng (bell curve). Pada distribusi normal ideal, sebagian besar data menumpuk di sekitar pusat sehingga nilai Mean, Median, dan Modus berada di titik yang sama.\n"}, {"insert": "4.2 Aturan Empiris 68-95-99.7 dan Deteksi Outlier"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Pada distribusi normal, kita bisa memperkirakan persentase data berdasarkan jaraknya dari rata-rata (Mean) dalam satuan Standar Deviasi (SD):\n"}, {"insert": "Sekitar 68% data berada dalam rentang ±1 standar deviasi dari mean."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Sekitar 95% data berada dalam rentang ±2 standar deviasi dari mean."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Sekitar 99.7% data berada dalam rentang ±3 standar deviasi dari mean."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Titik data yang melenceng jauh di luar ±3 SD sering menandakan Outlier (pencilan), misalnya akibat kesalahan ketik manusia (human error) seperti usia mahasiswa tercatat ''200 tahun''."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kurva Distribusi Normal memiliki bentuk khas menyerupai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Garis lurus vertikal', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Lonceng (bell curve) yang simetris', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tangga bertingkat', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Segitiga siku-siku', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Berdasarkan aturan empiris pada Distribusi Normal, sekitar 95% data berada dalam rentang ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±1 standar deviasi dari mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±2 standar deviasi dari mean', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±3 standar deviasi dari mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±5 standar deviasi dari mean', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Manakah contoh Outlier (pencilan) yang disebabkan oleh kesalahan manusia (human error)?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mahasiswa berusia 20 tahun', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Usia seorang mahasiswa tercatat ''200 tahun'' karena salah ketik', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nilai ujian 85 dari skala 100', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Jumlah SKS semester 20 SKS', false);

  -- Order 6: Chapter 5: Interpretasi Hasil Analisis (153 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Interpretasi Hasil Analisis', '[{"insert": "Chapter 5: Interpretasi Hasil Analisis"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Menghitung angka statistik hanyalah setengah perjalanan. Bagian terpenting bagi seorang Data Scientist adalah menafsirkan angka tersebut dengan benar agar tidak menarik kesimpulan yang keliru.\n"}, {"insert": "5.1 Memahami Korelasi (+1 sampai -1)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Korelasi mengukur arah dan kekuatan hubungan linear antara dua variabel numerik dengan nilai koefisien dari -1 hingga +1:\n"}, {"insert": "Korelasi Positif (> 0): saat variabel X naik, variabel Y cenderung ikut naik (misal jam belajar vs nilai ujian)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Korelasi Negatif (< 0): saat variabel X naik, variabel Y cenderung turun (misal jumlah absen vs nilai akhir)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Korelasi ≈ 0: hampir tidak ada hubungan linear antara kedua variabel."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "5.2 Jebakan Klasik: Korelasi ≠ Sebab-Akibat"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Aturan emas analisis data: korelasi tidak selalu berarti sebab-akibat (correlation does not imply causation). Contoh terkenal: data menunjukkan saat penjualan es krim naik, kasus orang tenggelam juga naik (korelasi positif). Apakah es krim menyebabkan tenggelam? Tentu tidak! Keduanya sama-sama dipengaruhi faktor ketiga, yaitu cuaca musim panas.\n"}]'::jsonb, 4, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Pernyataan yang paling benar mengenai korelasi dalam analisis data adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Korelasi pasti membuktikan hubungan sebab-akibat', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Korelasi tidak selalu berarti sebab-akibat', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Korelasi hanya bisa bernilai positif', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Korelasi selalu bernilai di atas 10', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Jika dua variabel X dan Y memiliki korelasi positif, artinya ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Saat X naik, Y cenderung ikut naik', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Saat X naik, Y pasti turun drastis', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'X dan Y tidak berhubungan sama sekali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nilai Y selalu sama dengan nol', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Penjualan es krim dan jumlah pengunjung pantai menunjukkan korelasi positif kuat karena keduanya naik saat cuaca panas. Pelajaran utama dari kasus ini adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Es krim memaksa orang pergi ke pantai', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Ada faktor ketiga (cuaca panas) yang memengaruhi keduanya, sehingga korelasi belum tentu sebab-akibat', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Data tersebut pasti error dan harus dihapus', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Standar deviasi es krim sama dengan nol', false);

  -- ==========================================================================
  -- Materi 6 - Machine Learning Dasar (6 Chapters: Chapter 0 - Chapter 5)
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 6 - Machine Learning Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 6 - Machine Learning Dasar tidak ditemukan.';
  END IF;

  -- Hapus HANYA chapter & soal QUIZ lama milik materi ini (FINAL_PRACTICE & OVERALL_EXAM TETAP UTUH!)
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE q.question_type = 'QUIZ'
      AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id)
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'QUIZ'
    AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id);
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 0: Introduction — Mesin yang Belajar (116 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Mesin yang Belajar', '[{"insert": "Chapter 0: Introduction — Mesin yang Belajar"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Pernah bertanya-tanya bagaimana Netflix tahu film yang kamu sukai, atau bagaimana Gmail otomatis memisahkan email spam dari kotak masuk? Jawabannya adalah Machine Learning (ML).\n"}, {"insert": "0.1 Apa Itu Machine Learning?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Machine Learning adalah cabang kecerdasan buatan yang memungkinkan komputer belajar menemukan pola dari data masa lalu (historis) untuk membuat prediksi atau keputusan terhadap data baru di masa depan.\n"}, {"insert": "0.2 Traditional Programming vs Machine Learning"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Perbedaan paling mendasar antara pemrograman tradisional dan Machine Learning terletak pada siapa yang merumuskan aturannya:\n"}, {"insert": "Traditional Programming: programmer menulis aturan (IF-ELSE) secara manual + memasukkan Data → menghasilkan Output."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Machine Learning: kita memberikan Data + contoh Jawaban (hasil) → komputer merumuskan Aturannya sendiri dalam bentuk Model."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 4, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Machine Learning pada dasarnya adalah teknologi di mana ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Komputer hanya menjalankan perintah cetak teks', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Komputer belajar menemukan pola dari data untuk membuat prediksi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Programmer mengetik semua kemungkinan jawaban satu per satu', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Perangkat keras diganti secara otomatis', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa perbedaan paling mendasar antara Traditional Programming dengan Machine Learning?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming tidak menggunakan komputer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Di Traditional Programming manusia menulis aturan (IF-ELSE), sedangkan di Machine Learning komputer merumuskan aturannya sendiri dari data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Machine Learning tidak membutuhkan data sama sekali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming selalu lebih lambat dari ML', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Tujuan utama melatih komputer menggunakan data masa lalu dalam Machine Learning adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus riwayat transaksi lama', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat prediksi atau keputusan akurat pada data baru di masa depan', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti tampilan antarmuka aplikasi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengompres ukuran file gambar', false);

  -- Order 2: Chapter 1: Pengenalan Machine Learning (143 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan Machine Learning', '[{"insert": "Chapter 1: Pengenalan Machine Learning"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Di balik sistem AI yang canggih, sebenarnya ada konsep inti yang sederhana: data berkualitas, proses pelatihan (training), dan sebuah model hasil belajar.\n"}, {"insert": "1.1 Apa Itu Model dan Prinsip Kualitas Data?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Di dalam Machine Learning, ''model'' adalah representasi pola matematis yang berhasil dipelajari komputer dari data historis. Setelah model selesai dilatih (training), model tersebut digunakan untuk memprediksi data baru yang belum pernah dilihat.\n"}, {"insert": "Kualitas data sangat menentukan kecerdasan model. Dalam dunia Data Science dikenal prinsip ''garbage in, garbage out'': jika data masukan kotor, salah, atau tidak lengkap, maka prediksi model pun akan buruk.\n"}, {"insert": "1.2 Library Standar ML di Python: scikit-learn"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Di Python, library utama yang paling populer digunakan untuk membangun dan melatih model Machine Learning dasar adalah scikit-learn (sering ditulis sklearn). Library ini menyediakan puluhan algoritma siap pakai beserta alat pembagian data dan evaluasi.\n"}, {"insert": "pip install scikit-learn"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "import sklearn"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Dalam Machine Learning, istilah ''model'' mengacu pada ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Desain tampilan layar aplikasi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pola yang dipelajari komputer dari data historis', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Merek laptop yang dipakai programmer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nama file CSV mentah', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Library Python yang paling populer digunakan untuk membangun model Machine Learning dasar adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'scikit-learn (sklearn)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'BeautifulSoup', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'PyGame', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa maksud dari prinsip ''garbage in, garbage out'' dalam Machine Learning?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Data lama harus langsung dibuang ke tempat sampah', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Jika data yang dimasukkan ke model kotor atau buruk, maka hasil prediksi model juga akan buruk', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Model ML bisa memperbaiki data yang rusak dengan sendirinya', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'File hasil model tidak bisa disimpan', false);

  -- Order 3: Chapter 2: Jenis Machine Learning (Supervised vs Unsupervised) (176 kata, ~5 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Jenis Machine Learning (Supervised vs Unsupervised)', '[{"insert": "Chapter 2: Jenis Machine Learning (Supervised vs Unsupervised)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Cara belajar mesin tidak selalu sama — bergantung pada apakah data kita sudah memiliki ''kunci jawaban'' (label) atau belum. Secara umum ada tiga paradigma utama Machine Learning.\n"}, {"insert": "2.1 Supervised Learning (Belajar dengan Label)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Pada Supervised Learning, data latih sudah dilengkapi ''kunci jawaban'' atau label. Supervised Learning dibagi menjadi dua jenis tugas utama:\n"}, {"insert": "Klasifikasi (Classification): memprediksi kategori/kelas, contohnya mendeteksi email ''Spam'' atau ''Bukan Spam'', dan mendeteksi transaksi bank ''Aman'' atau ''Penipuan''."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Regresi (Regression): memprediksi nilai angka kontinu, contohnya memprediksi harga rumah atau suhu udara esok hari."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2.2 Unsupervised Learning (Belajar Tanpa Label)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Pada Unsupervised Learning, data tidak memiliki label sama sekali. Komputer mencari struktur atau kemiripan pola secara mandiri. Contoh paling populernya adalah Clustering — mengelompokkan pelanggan toko online dengan kebiasaan belanja serupa menggunakan algoritma seperti K-Means.\n"}, {"insert": "2.3 Reinforcement Learning (Belajar dari Reward)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Pada Reinforcement Learning, agen AI belajar melalui percobaan langsung (trial and error) di sebuah lingkungan. Agen mendapatkan Reward (hadiah/poin positif) jika mengambil tindakan tepat, dan penalti jika salah — banyak dipakai pada robotika dan AI game.\n"}]'::jsonb, 5, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Memprediksi harga rumah atau suhu esok hari (berupa nilai angka kontinu) termasuk tugas Supervised Learning jenis ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Klasifikasi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Regresi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Clustering', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reinforcement', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Sebuah bank melatih model deteksi transaksi ''Aman'' atau ''Penipuan'' menggunakan ribuan data transaksi lampau yang sudah berlabel. Ini termasuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning (Klasifikasi)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reinforcement Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Loop', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Algoritma K-Means digunakan toko online untuk mengelompokkan pelanggan tanpa adanya label grup di awal (Clustering). Ini merupakan contoh dari ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Regresi Linear', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'One-Hot Encoding', false);

  -- Order 4: Chapter 3: Dataset & Feature Engineering (130 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Dataset & Feature Engineering', '[{"insert": "Chapter 3: Dataset & Feature Engineering"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Sebelum data dimasukkan ke algoritma Machine Learning, kita perlu memisahkan kolom masukan dan target prediksi, serta mengubah data teks/kategori menjadi angka agar bisa dihitung komputer.\n"}, {"insert": "3.1 Fitur (Features) vs Label (Target)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Fitur (Features / X): kolom-kolom masukan yang dipakai model sebagai petunjuk untuk belajar (misalnya luas tanah, jumlah kamar, lokasi)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Label (Target / y): kolom jawaban yang ingin diprediksi oleh model (misalnya harga rumah)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "3.2 Feature Engineering & One-Hot Encoding"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Algoritma ML umumnya hanya mengerti angka, bukan teks seperti ''Jakarta'' atau ''Bandung''. Teknik One-Hot Encoding dipakai untuk mengubah data kategori menjadi kolom angka biner (0 dan 1).\n"}, {"insert": "Tahap persiapan dataset juga mencakup pembersihan missing values serta penyetaraan skala angka (scaling) agar semua fitur punya bobot adil.\n"}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df_encoded = pd.get_dummies(df, columns=[''kota''])"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Di dalam dataset Machine Learning, kolom jawaban yang ingin diprediksi oleh model disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Fitur (Feature)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Label / Target', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Index', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Noise', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kolom-kolom data masukan yang digunakan model sebagai informasi untuk belajar memprediksi disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Fitur (Features)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Target', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Output', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Accuracy', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa kegunaan teknik One-Hot Encoding saat menyiapkan dataset Machine Learning?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus seluruh baris yang kosong', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah data kategori (teks) menjadi kolom angka biner (0 dan 1)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengacak urutan baris dataset', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah gambar menjadi video', false);

  -- Order 5: Chapter 4: Proses Training & Evaluation Model (182 kata, ~5 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Proses Training & Evaluation Model', '[{"insert": "Chapter 4: Proses Training & Evaluation Model"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Bagaimana cara tahu apakah model ML kita benar-benar pintar memahami pola, bukan sekadar menghafal soal latihan? Kuncinya ada pada pemisahan data dan evaluasi yang jujur.\n"}, {"insert": "4.1 Membagi Data: Training (80%) & Testing (20%)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Kita wajib membagi dataset menjadi Training Data (umumnya 80% untuk melatih model) dan Testing Data (20% sebagai ujian akhir) memakai fungsi train_test_split dari scikit-learn. Tujuannya untuk menguji apakah model benar-benar memahami pola pada data baru, bukan sekadar menghafal data latih.\n"}, {"insert": "from sklearn.model_selection import train_test_split"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "model.fit(X_train, y_train)        # melatih model"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "prediksi = model.predict(X_test)   # membuat prediksi"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "model.fit(): perintah di scikit-learn untuk melatih / menyuruh model belajar dari data latih."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "model.predict(): perintah untuk menghasilkan prediksi pada data baru."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Accuracy: metrik evaluasi klasifikasi yang mengukur persentase prediksi benar dari seluruh data uji."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "4.2 Overfitting vs Underfitting"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Overfitting: model terlalu menghafal data latih sehingga sangat bagus di data latih tetapi buruk di data baru. Cara menguranginya: tambah jumlah data latih dan sederhanakan kompleksitas model."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Underfitting: model terlalu sederhana sehingga gagal menangkap pola bahkan pada data latih itu sendiri."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 5, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Model yang nilainya sangat bagus di data latih tetapi buruk saat menghadapi data baru mengalami kondisi ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Underfitting', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Overfitting', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Clustering', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Encoding', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Persentase pembagian dataset yang paling umum dipakai untuk Training Data (Data Latih) dibanding Testing Data adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '20% Training : 80% Testing', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '80% Training : 20% Testing', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5% Training : 95% Testing', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '100% Training : 0% Testing', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Fungsi di scikit-learn yang digunakan untuk melatih (menyuruh model belajar dari) data latih adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.predict()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.fit()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.split()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.show()', false);

  -- Order 6: Chapter 5: Contoh Penerapan ML di Dunia Nyata (155 kata, ~4 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Contoh Penerapan ML di Dunia Nyata', '[{"insert": "Chapter 5: Contoh Penerapan ML di Dunia Nyata"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Machine Learning bukan lagi sekadar teori di laboratorium. Setiap hari kita sudah merasakan manfaatnya di ponsel, perbankan, rumah sakit, hingga transportasi modern.\n"}, {"insert": "5.1 Penerapan ML di Berbagai Industri"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Sektor Keuangan: deteksi penipuan transaksi kartu kredit (fraud detection) secara real-time dan penilaian kelayakan kredit."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Sektor Kesehatan: membantu dokter mendeteksi penyakit dari hasil rontgen atau MRI."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "E-Commerce & Hiburan: sistem rekomendasi produk di marketplace serta rekomendasi film dan musik."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Robotika & Game: kendaraan otonom dan agen game cerdas yang memanfaatkan Reinforcement Learning untuk belajar dari sistem Reward (hadiah)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "5.2 Contoh Pipeline Lengkap scikit-learn"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Hanya dengan alur ringkas di atas — split data, fit(), predict(), lalu hitung Accuracy — kamu sudah bisa membangun prototipe sistem Machine Learning nyata pertamamu!\n"}, {"insert": "from sklearn.model_selection import train_test_split"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "from sklearn.tree import DecisionTreeClassifier"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "from sklearn.metrics import accuracy_score"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "X_train, X_test, y_train, y_test = train_test_split(X, y, test_size=0.2)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "clf = DecisionTreeClassifier()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "clf.fit(X_train, y_train)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "y_pred = clf.predict(X_test)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(''Accuracy:'', accuracy_score(y_test, y_pred))"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 4, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Salah satu contoh penerapan Machine Learning yang sangat penting di sektor keuangan dan perbankan adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti warna logo bank', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Deteksi penipuan transaksi (fraud detection)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mencetak struk kertas manual', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat tata letak brosur', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Paradigma Machine Learning yang banyak dipakai pada robotika dan AI game di mana agen belajar dari sistem Reward (hadiah) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Regression', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reinforcement Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Descriptive Statistics', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Data Cleaning', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Setelah model scikit-learn selesai dilatih dengan .fit(), method yang dipakai untuk menghasilkan tebakan pada data baru adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.train()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.predict()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.encode()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.describe()', false);

END $$;

COMMIT;

-- ============================================================================
-- VERIFIKASI HASIL PECAH & PERKAYA CHAPTER DATA SCIENCE (MATERI 1-6)
-- ============================================================================
SELECT
  m."order" AS ord,
  m.title AS materi,
  (SELECT COUNT(*) FROM public.hicode_chapters ch WHERE ch.material_id = m.id) AS jml_chapter,
  (SELECT COUNT(*) FROM public.hicode_questions q
   JOIN public.hicode_chapters ch ON ch.id = q.related_id
   WHERE ch.material_id = m.id AND q.question_type = 'QUIZ') AS jml_quiz,
  (SELECT COUNT(*) FROM public.hicode_questions q
   WHERE q.related_id = m.id AND q.question_type = 'FINAL_PRACTICE') AS jml_final,
  (SELECT COUNT(*) FROM public.hicode_questions q
   WHERE q.related_id = c.id AND q.question_type = 'OVERALL_EXAM') AS jml_ujian_akhir
FROM public.hicode_materials m
JOIN public.hicode_categories c ON c.id = m.category_id
WHERE c.name = 'Data Science'
ORDER BY m."order";
