-- ============================================================================
-- HICODE V2 SEED: PECAH CHAPTER DATA SCIENCE (MATERI 2-6 -> 6 CHAPTER/MATERI)
-- Memecah 5 materi Data Science (NumPy, Pandas, Data Visualization,
-- Statistik Dasar, Machine Learning Dasar) menjadi masing-masing 6 Chapter
-- (Chapter 0 - Chapter 5) + 3 soal QUIZ per chapter (18 soal QUIZ/materi)
-- sesuai rancangan kurikulum resmi HICODE.docx.pdf + contoh kode Modul DS.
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

  -- Order 1: Chapter 0: Introduction — Kenalan dengan NumPy (64 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Kenalan dengan NumPy', '[{"insert": "Chapter 0: Introduction — Kenalan dengan NumPy"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Bayangkan menghitung rata-rata satu juta angka dengan loop biasa: lama! NumPy membuatnya hitungan detik karena bekerja dengan array yang dioptimalkan. NumPy adalah fondasi hampir semua library data science di Python."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Tujuan: mengolah data numerik cepat dan efisien."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Alur: konsep → array → operasi → indexing → penerapan."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bekal: Python Dasar; pasang dengan pip install numpy."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'NumPy terutama dipakai untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengirim email', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Komputasi numerik dengan array', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Desain UI', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat game 3D', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'NumPy adalah salah satu "alat tambahan" (library) di Python. NumPy sendiri merupakan singkatan dari apa?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Number Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numerical Python', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Normal Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numeric Platform', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Kenapa para Data Scientist lebih suka menggunakan NumPy Array daripada List Python biasa saat berurusan dengan banyak angka?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena List Python tidak bisa digunakan sama sekali.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy Array otomatis mengubah angka menjadi huruf.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy Array jauh lebih cepat dan bisa melakukan operasi matematika secara langsung ke seluruh angka.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy memiliki tampilan yang lebih estetik.', false);

  -- Order 2: Chapter 1: Pengenalan NumPy (51 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan NumPy', '[{"insert": "Chapter 1: Pengenalan NumPy"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Setelah import numpy as np, objek utamanya adalah ndarray: array multidimensi dengan semua elemen bertipe sama. Atributnya penting: shape (bentuk), ndim (jumlah dimensi), dtype (tipe data), size (jumlah elemen)."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buat array: np.array([1,2,3])."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Cek bentuk dengan arr.shape, tipe dengan arr.dtype."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Konvensi alias: import numpy as np."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Atribut yang menunjukkan bentuk array adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arr.form', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arr.type', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arr.size2', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arr.shape', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Kode standar yang paling sering digunakan oleh programmer sedunia untuk memanggil (import) library NumPy adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import numpy as num', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import numpy as np', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'call numpy please', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import np as numpy', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Jika kamu ingin mengubah sekumpulan angka menjadi NumPy Array, fungsi apa yang harus kamu gunakan?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.list()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.create()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.array()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.make()', false);

  -- Order 3: Chapter 2: Konsep Array (1D, 2D, N-D) (77 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Konsep Array (1D, 2D, N-D)', '[{"insert": "Chapter 2: Konsep Array (1D, 2D, N-D)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Array 1D mirip daftar, 2D mirip tabel/matriks (baris × kolom), dan N-D untuk dimensi lebih tinggi (misal gambar berwarna 3D: tinggi × lebar × kanal). Ada pembuat cepat: zeros, ones, arange, linspace, dan reshape untuk mengubah bentuk."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "np.zeros((2,3)) membuat matriks 2 baris 3 kolom berisi 0."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.arange(0,10,2) menghasilkan [0 2 4 6 8]."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "arr.reshape(3,2) mengubah bentuk tanpa mengubah data."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Cara Pakai NumPy (Gampang Banget!)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "import numpy as np"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 3, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'np.arange(0,10,2) menghasilkan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[0 10]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[2 4 6 8 10]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[0 2 4 6 8]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[0 1 2 ... 10]', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Coba tebak hasil dari kode ini! Jika data = np.array([1, 2, 3]), lalu kita jalankan perintah data * 2, maka apa hasilnya?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[1, 2, 3, 1, 2, 3]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[2, 4, 6]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[3, 4, 5]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error, karena tidak bisa dikali.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Kepanjangan dari NumPy adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Number Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numerical Python', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numeric Performance', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'New Universal Python', false);

  -- Order 4: Chapter 3: Operasi Matematika & Vektor (69 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Operasi Matematika & Vektor', '[{"insert": "Chapter 3: Operasi Matematika & Vektor"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Keajaiban NumPy: operasi berlaku ke seluruh elemen sekaligus (vektorisasi), tanpa loop. a + b menjumlah elemen yang sesuai, a * 2 mengalikan semua elemen. Ada fungsi agregasi: sum, mean, min, max, std. Broadcasting memungkinkan array berbeda bentuk dioperasikan bersama."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "np.array([1,2,3]) * 2 menghasilkan [2 4 6]."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Perkalian elemen: a * b; perkalian matriks/dot: a @ b atau np.dot(a,b)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.mean(arr) menghitung rata-rata."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Hasil np.array([1,2,3]) + np.array([10,20,30]) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[1 2 3 10 20 30]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[10 40 90]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[11 22 33]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Keunggulan utama NumPy Array dibanding List biasa di Python adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak perlu menginstal Python.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Lebih cepat, hemat memori, dan mudah untuk operasi matematika.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya bisa menyimpan data teks.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Otomatis menampilkan grafik.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Kode standar untuk mengimpor library NumPy adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import numpy as numpy', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import numpy as np', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'using numpy as np', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'include numpy as np', false);

  -- Order 5: Chapter 4: Indexing & Slicing Array (65 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Indexing & Slicing Array', '[{"insert": "Chapter 4: Indexing & Slicing Array"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Mengambil bagian array mirip list, tetapi lebih kuat. Index mulai dari 0. Slicing: arr[awal:akhir] (akhir tidak ikut). Pada 2D: arr[baris, kolom]. Boolean indexing memfilter dengan kondisi: arr[arr > 5]."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "arr[1:4] mengambil elemen indeks 1, 2, 3."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "m[0, :] = seluruh baris pertama; m[:, 1] = seluruh kolom kedua."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "arr[arr % 2 == 0] mengambil semua bilangan genap."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'arr = np.array([10,20,30,40,50]); arr[1:4] adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[20 30 40]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[30 40]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[20 30 40 50]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[10 20 30]', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Fungsi yang digunakan untuk membuat NumPy Array dari sekumpulan angka adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.create_array()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.array()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.make()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'numpy.list()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Hasil dari kode np.array([10, 20, 30]) * 2 adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[10, 20, 30, 10, 20, 30]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[20 40 60]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[10, 20, 302]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error', false);

  -- Order 6: Chapter 5: Latihan Terapan NumPy (Studi Kasus) (99 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Latihan Terapan NumPy (Studi Kasus)', '[{"insert": "Chapter 5: Latihan Terapan NumPy (Studi Kasus)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Saatnya praktik! Misal ada nilai ujian 5 siswa dalam array. Dengan NumPy kamu dapat menghitung rata-rata, nilai tertinggi, siapa yang di atas rata-rata, bahkan menormalisasi nilai, hanya dalam beberapa baris kode."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "nilai.mean(), nilai.max(), nilai.min()."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "lulus = nilai[nilai >= 75] mengambil nilai yang lulus."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "np.sort(), np.argmax() membantu mengurutkan dan mencari posisi nilai tertinggi."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Membuat Array Pertamamu"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "# Bikin array berisi nilai mahasiswa"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "nilai = np.array([80, 85, 90, 75])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# Hasilnya: [80 85 90 75]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Keajaiban Matematika NumPy"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "nilai_baru = nilai + 5"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai_baru)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# Hasilnya langsung: [85 90 95 80]"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 3, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi yang mengembalikan INDEKS nilai terbesar adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.index', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.max', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.top', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.argmax', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa yang terjadi jika kita menambah + 5 pada sebuah NumPy Array?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Angka 5 ditambah di akhir array.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Angka 5 ditambahkan ke seluruh elemen array secara otomatis.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya elemen pertama yang bertambah.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Terjadi Error.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Tampilan khas array NumPy saat dicetak menggunakan print() adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dipisahkan tanda koma.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dipisahkan spasi tanpa tanda koma di dalam kurung siku.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Diapit kurung biasa ()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Berbentuk tabel Excel.', false);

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

  -- Order 1: Chapter 0: Introduction — Excel-nya Python (62 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Excel-nya Python', '[{"insert": "Chapter 0: Introduction — Excel-nya Python"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Pandas ibarat Excel yang bisa kamu perintah lewat kode: mampu membuka jutaan baris data, memfilter, merapikan, dan merangkum dalam sekejap. Hampir semua analis data memakai Pandas setiap hari."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Tujuan: membaca, membersihkan, dan menganalisis data tabel."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Alur: DataFrame → baca data → filter → bersihkan → ekspor."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bekal: Python Dasar dan NumPy; pip install pandas."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Pandas paling cocok untuk mengolah data ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Berbentuk gambar 3D', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Berbentuk tabel', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Berbentuk audio saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Berbentuk game', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Dalam dunia Data Science menggunakan Python, apa fungsi utama dari library Pandas?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk membuat tampilan website menjadi lebih estetik.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk memanipulasi dan menganalisis data yang berbentuk tabel (baris dan kolom).', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk menghitung rumus matematika rumit pada gambar 3D.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk merakit komputer server.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Singkatan atau "nama panggilan" standar yang digunakan programmer saat melakukan import library Pandas adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pnd', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pd', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as ps', false);

  -- Order 2: Chapter 1: Pengenalan DataFrame & Series (51 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan DataFrame & Series', '[{"insert": "Chapter 1: Pengenalan DataFrame & Series"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Series adalah satu kolom data berlabel (1D). DataFrame adalah tabel berisi banyak Series (2D) dengan baris dan kolom berlabel. Impor dengan import pandas as pd."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "pd.Series([10,20,30]) membuat satu kolom data."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "pd.DataFrame({\"nama\":[\"A\",\"B\"],\"nilai\":[80,90]}) membuat tabel."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df.head() menampilkan 5 baris pertama; df.shape, df.info(), df.describe() memberi ringkasan."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Struktur data tabel 2D pada Pandas adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Array1D', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tuple', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Di dalam Pandas, struktur data yang bentuknya hanya terdiri dari "satu kolom" saja disebut dengan istilah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ColumnFrame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Table', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Sedangkan, struktur data di Pandas yang bentuknya berupa "tabel utuh" (memiliki banyak baris dan kolom) disebut...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ExcelFrame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'TableData', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'MultiSeries', false);

  -- Order 3: Chapter 2: Membaca Data (CSV, Excel) (56 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Membaca Data (CSV, Excel)', '[{"insert": "Chapter 2: Membaca Data (CSV, Excel)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Data nyata jarang diketik manual; biasanya tersimpan di file. Pandas punya pd.read_csv() dan pd.read_excel() untuk memuatnya menjadi DataFrame. CSV adalah file teks dengan nilai dipisah koma."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "df = pd.read_csv(\"data.csv\")."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Membaca Excel: pd.read_excel(\"data.xlsx\") (butuh paket openpyxl)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Parameter berguna: sep, header, encoding, usecols."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Cara Memanggil Pandas"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 3, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi membaca file CSV adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.csv_read()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.read_csv()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.open_csv()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.load()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Mengapa seorang Data Scientist lebih memilih menggunakan Pandas dibandingkan Microsoft Excel saat mengolah data perusahaan?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Excel tidak bisa diinstal di komputer keluaran terbaru.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Pandas bisa memproses data berukuran raksasa (jutaan baris) dengan cepat tanpa membuat komputer nge-hang.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Pandas memiliki tampilan warna-warni yang lebih bagus dari Excel.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Pandas tidak membutuhkan bahasa pemrograman.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Nama Pandas diambil dari singkatan istilah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Panduan Data Sains', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Panel Data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Parallel Data System', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nama hewan panda', false);

  -- Order 4: Chapter 3: Filtering & Selection Data (50 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Filtering & Selection Data', '[{"insert": "Chapter 3: Filtering & Selection Data"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Memilih kolom: df[\"nilai\"]. Memilih baris berdasar label: df.loc[...], berdasar posisi: df.iloc[...]. Filtering memakai kondisi boolean: df[df[\"nilai\"] > 80]. Gabungkan kondisi dengan & (dan) serta | (atau) dan beri tanda kurung."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "df[[\"nama\",\"nilai\"]] memilih beberapa kolom."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df.iloc[0:3] mengambil baris posisi 0–2."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df[(df[\"kelas\"]==\"A\") & (df[\"nilai\"]>=75)]."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Untuk memilih baris berdasarkan POSISI angka dipakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pick', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'where', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'loc', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'iloc', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Fungsi utama dari Pandas dalam Data Science adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengolah data berbentuk tabel (baris dan kolom).', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat animasi 3D.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menggantikan fungsi kartu grafis.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menjalankan perintah jaringan.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Singkatan baku saat mengimpor library Pandas adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pd', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pds', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'using pandas as pd', false);

  -- Order 5: Chapter 4: Mengolah Data (Handling Missing Values) (57 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Mengolah Data (Handling Missing Values)', '[{"insert": "Chapter 4: Mengolah Data (Handling Missing Values)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Data dunia nyata sering bolong (missing value, ditandai NaN). Kenali dengan df.isna().sum(). Tangani dengan dropna() untuk membuang atau fillna() untuk mengisi (misal dengan rata-rata). Rapikan juga duplikat dengan drop_duplicates() dan ubah tipe dengan astype()."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "df.isna().sum() menghitung nilai kosong tiap kolom."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df[\"umur\"].fillna(df[\"umur\"].mean()) mengisi dengan rata-rata."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "df.groupby(\"kelas\")[\"nilai\"].mean() merangkum per kelompok."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi untuk MENGISI nilai kosong adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'isna()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'fillna()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'replace_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'dropna()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Struktur data Pandas yang mewakili 1 kolom tunggal dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matrix', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Vector', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Struktur data Pandas berbentuk tabel utuh (banyak baris & kolom) dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Array', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dictionary', false);

  -- Order 6: Chapter 5: Ekspor Data Hasil Olahan (105 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Ekspor Data Hasil Olahan', '[{"insert": "Chapter 5: Ekspor Data Hasil Olahan"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Setelah dibersihkan, simpan hasilnya agar dapat dipakai ulang atau dibagikan: df.to_csv(\"hasil.csv\", index=False) dan df.to_excel(\"hasil.xlsx\", index=False). Parameter index=False mencegah kolom indeks ikut tertulis."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "to_csv() untuk CSV, to_excel() untuk Excel."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Gunakan nama file yang jelas dan simpan data mentah terpisah dari data bersih."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Cek hasil dengan membuka kembali file via read_csv()."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Yuk, Bikin Tabel Pertamamu!"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 1. Kita siapkan dulu datanya"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "data_kelas = {"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\"Nama\": [\"Andi\", \"Budi\", \"Citra\"],"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\"Mata Kuliah\": [\"Data Science\", \"Jaringan\", \"Web\"],"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\"Nilai\": [85, 90, 88]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "}"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 2. Kita sulap jadi DataFrame (Tabel Pandas)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df = pd.DataFrame(data_kelas)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 3. Tampilkan hasilnya"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(df)"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 3, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Parameter yang mencegah kolom indeks ikut tersimpan adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'skip=True', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'noindex', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'index=False', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'header=False', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Angka otomatis 0, 1, 2 di sebelah kiri DataFrame dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Key', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variable', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Index', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pointer', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Mengapa Pandas lebih unggul dari Excel untuk data besar (jutaan baris)?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memiliki tombol navigasi hijau.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mampu memproses jutaan baris data dengan cepat tanpa membuat laptop hang.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak perlu mengetik kode.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya bisa digunakan di handphone.', false);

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

  -- Order 1: Chapter 0: Introduction — Sekali Lihat, Langsung Paham (65 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Sekali Lihat, Langsung Paham', '[{"insert": "Chapter 0: Introduction — Sekali Lihat, Langsung Paham"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Tabel dengan seribu angka membuat mata lelah, tetapi satu grafik bisa menjelaskan tren dalam hitungan detik. Visualisasi data mengubah angka menjadi cerita yang mudah dipahami siapa saja."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Tujuan: memilih dan membuat grafik yang tepat."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Alur: konsep → bar → line → pie & scatter → memilih jenis grafik."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bekal: Python dan Pandas; pip install matplotlib."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Tujuan utama visualisasi data adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memudahkan pemahaman informasi dari data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memperindah laptop', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghilangkan data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menambah ukuran file', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa tujuan utama dari melakukan Visualisasi Data?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar ukuran file data menjadi lebih kecil saat disimpan.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah angka menjadi gambar (grafik) agar pola dan informasi di dalamnya lebih mudah dipahami oleh manusia.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk menghapus data yang rusak atau kosong.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar data tidak bisa dibaca oleh hacker.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Dua library (alat tambahan) Python yang paling sering digunakan untuk membuat visualisasi data adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pandas dan NumPy', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Word dan Excel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib dan Seaborn', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HTML dan CSS', false);

  -- Order 2: Chapter 1: Pengenalan Visualisasi Data (52 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan Visualisasi Data', '[{"insert": "Chapter 1: Pengenalan Visualisasi Data"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Matplotlib adalah library visualisasi paling dasar di Python. Grafik terdiri dari figure (kanvas), axes (area plot), judul, label sumbu, legenda, dan grid. Selalu beri judul dan label agar grafik bisa dibaca tanpa penjelasan."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "import matplotlib.pyplot as plt."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "plt.title(), plt.xlabel(), plt.ylabel() memberi konteks."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "plt.show() menampilkan grafik."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi untuk menampilkan grafik adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.print()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.render_out()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.draw_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.show()', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Kamu diminta oleh rektor untuk menampilkan data "Kenaikan jumlah mahasiswa UNSIKA dari tahun 2020 hingga 2026". Jenis grafik apa yang paling cocok digunakan?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart (Grafik Garis)', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Jika kamu ingin membandingkan "Rasa Indomie paling favorit" (Mie Goreng, Kari Ayam, Soto Mie) berdasarkan jumlah pembeli di kantin, grafik apa yang paling pas?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart (Diagram Batang)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak ada grafik yang cocok', false);

  -- Order 3: Chapter 2: Diagram Batang (Bar Chart) (104 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Diagram Batang (Bar Chart)', '[{"insert": "Chapter 2: Diagram Batang (Bar Chart)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Bar chart membandingkan nilai antar kategori, misal penjualan per produk. Panjang batang mewakili nilai. Gunakan plt.bar(kategori, nilai) untuk batang vertikal atau plt.barh() untuk horizontal. Urutkan batang agar mudah dibandingkan."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Cocok untuk data kategorikal."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Sumbu y bar chart sebaiknya dimulai dari 0."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "plt.bar([\"A\",\"B\",\"C\"],[10,25,15])."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Yuk, Bikin Grafik Pertamamu!"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "# 1. Panggil alatnya dulu"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "import matplotlib.pyplot as plt"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 2. Siapkan datanya"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "jurusan = [\"Informatika\", \"Sistem Informasi\", \"Ilmu Komunikasi\"]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "jumlah_mhs = [150, 120, 90]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 3. Bikin diagram batangnya (bar chart)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.bar(jurusan, jumlah_mhs, color=''blue'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 4. Kasih judul biar jelas"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.title(\"Jumlah Mahasiswa Baru 2026\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 5. Tampilkan grafiknya!"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.show()"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 3, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Bar chart paling cocok untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menampilkan korelasi 2 variabel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menunjukkan tren waktu panjang', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membandingkan kategori', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Peta lokasi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa kelebihan library Seaborn dibandingkan Matplotlib biasa?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn bisa merakit komputer secara otomatis.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn menghasilkan grafik dengan tampilan visual yang lebih estetik dan modern dengan kode yang lebih ringkas.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn tidak memerlukan bahasa Python untuk berjalan.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn hanya bisa digunakan untuk menghitung rumus matematika.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Tujuan utama pembuatan Visualisasi Data adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memperbanyak baris data.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah angka/teks rumit menjadi grafik agar mudah dipahami secara cepat.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membingungkan pembaca.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti semua kode menjadi gambar.', false);

  -- Order 4: Chapter 3: Diagram Garis (Line Chart) (60 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Diagram Garis (Line Chart)', '[{"insert": "Chapter 3: Diagram Garis (Line Chart)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Line chart menampilkan perubahan nilai sepanjang waktu, seperti suhu harian atau harga saham. Titik-titik dihubungkan garis sehingga tren naik, turun, atau musiman mudah terlihat. Banyak garis dapat dibandingkan dalam satu grafik dengan legenda."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "plt.plot(waktu, nilai, marker=\"o\")."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Beri label tiap garis dan panggil plt.legend()."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Hindari terlalu banyak garis (maks ±5) agar tidak berantakan."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Grafik terbaik untuk menunjukkan tren dari waktu ke waktu adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Treemap', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram kategori', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line chart', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Library dasar yang menjadi pondasi utama menggambar grafik di Python adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pandas', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NumPy', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Library visualisasi yang membuat grafik Matplotlib menjadi lebih modern dan estetik adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scikit-Learn', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Excel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Open-CV', false);

  -- Order 5: Chapter 4: Diagram Lingkaran (Pie Chart) & Scatter Plot (62 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Diagram Lingkaran (Pie Chart) & Scatter Plot', '[{"insert": "Chapter 4: Diagram Lingkaran (Pie Chart) & Scatter Plot"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Pie chart menunjukkan proporsi bagian terhadap keseluruhan (total 100%) dan cocok untuk sedikit kategori. Scatter plot menampilkan hubungan dua variabel numerik: tiap titik adalah satu data, sehingga korelasi dan outlier tampak jelas."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "plt.pie(nilai, labels=label, autopct=\"%1.1f%%\")."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "plt.scatter(x, y) untuk melihat hubungan, misal jam belajar vs nilai."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Pie chart sebaiknya ≤ 5–6 irisan."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Hubungan dua variabel numerik paling baik ditampilkan dengan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tabel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter plot', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar horizontal', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Grafik yang paling cocok untuk melihat tren dari waktu ke waktu adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Grafik yang paling tepat untuk membandingkan jumlah antar kategori adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram', false);

  -- Order 6: Chapter 5: Memilih Jenis Visualisasi yang Tepat (65 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Memilih Jenis Visualisasi yang Tepat', '[{"insert": "Chapter 5: Memilih Jenis Visualisasi yang Tepat"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Mulailah dari pertanyaan: kamu ingin menunjukkan apa? Perbandingan → bar. Tren waktu → line. Proporsi → pie/stacked bar. Hubungan → scatter. Sebaran → histogram/box plot. Hindari efek 3D dan warna berlebihan; gunakan warna untuk menonjolkan pesan utama."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Tentukan pesan utama, baru pilih grafik."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Gunakan warna konsisten dan ramah buta warna."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Hapus elemen yang tidak perlu (chartjunk)."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Untuk melihat sebaran (distribusi) data numerik paling tepat memakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tabel kategori', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line chart waktu', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Perintah Matplotlib untuk menampilkan jendela grafik ke layar adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.plot()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.draw()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.show()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.render()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Jenis grafik untuk melihat hubungan (korelasi) antara dua hal yang berbeda adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);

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

  -- Order 1: Chapter 0: Introduction — Statistik Itu Seru! (57 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Statistik Itu Seru!', '[{"insert": "Chapter 0: Introduction — Statistik Itu Seru!"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Statistik adalah \"kacamata\" untuk melihat makna di balik data: Berapa rata-rata nilai kelas? Seberapa beragam? Apakah hasil ini kebetulan? Tanpa statistik, data hanyalah kumpulan angka."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Tujuan: meringkas dan menafsirkan data dengan benar."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Alur: konsep → pemusatan → penyebaran → distribusi → interpretasi."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bekal: aritmetika dasar dan Python Dasar."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Statistik membantu kita untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mencetak data saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah data menjadi informasi bermakna', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menyembunyikan data', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Jika kamu ditugaskan mencari tahu "rasa seblak apa yang paling banyak dipesan mahasiswa hari ini", alat ukur statistik apa yang paling tepat kamu gunakan?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean (Rata-rata)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median (Nilai Tengah)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus (Nilai yang paling sering muncul)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Standar Deviasi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Mengapa dalam beberapa kasus, Median (Nilai Tengah) lebih disukai daripada Mean (Rata-rata) untuk menggambarkan suatu data?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median lebih mudah dihitung oleh komputer.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median kebal terhadap Outlier (angka yang nyeleneh / ekstrem banget), sehingga tidak merusak nilai pusat data.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median selalu menghasilkan angka bulat tanpa koma.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Mean sudah tidak digunakan lagi di era modern.', false);

  -- Order 2: Chapter 1: Pengenalan Statistik untuk Data Science (56 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan Statistik untuk Data Science', '[{"insert": "Chapter 1: Pengenalan Statistik untuk Data Science"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Statistik dibagi dua: deskriptif (meringkas data yang ada) dan inferensial (menarik kesimpulan populasi dari sampel). Populasi adalah seluruh objek, sampel adalah sebagian yang diamati. Data bisa kategorikal atau numerik."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Statistik deskriptif: mean, median, grafik."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Statistik inferensial: uji hipotesis, interval kepercayaan."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Sampel yang baik harus representatif dan acak."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Bagian dari populasi yang diamati disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sampel', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Parameter', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Outlier', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variabel', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Dua buah tim memiliki nilai rata-rata (Mean) skor yang sama, yaitu 80. Namun, Tim X memiliki Standar Deviasi 2, sedangkan Tim Y memiliki Standar Deviasi 15. Kesimpulan apa yang bisa diambil?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Anggota Tim X memiliki kemampuan yang kompak (nilainya mirip-mirip), sedangkan anggota Tim Y kemampuannya jomplang (ada yang sangat tinggi dan sangat rendah).', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tim Y pasti lebih pintar daripada Tim X.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tim X memiliki lebih banyak anggota daripada Tim Y.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak ada kesimpulan yang bisa diambil karena rata-ratanya sama.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Data Outlier (Pencilan) sering kali menjadi masalah di Data Science karena bisa merusak perhitungan rata-rata. Manakah contoh Outlier yang disebabkan oleh "Human Error" (kesalahan manusia)?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Gaji CEO perusahaan bernilai miliaran, sedangkan karyawan biasa hanya jutaan.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Usia seorang mahasiswa tercatat "200 tahun" karena admin salah mengetik angka.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Suhu udara tiba-tiba menjadi sangat dingin di musim salju.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mahasiswa mendapat nilai 100 karena belajar sangat giat.', false);

  -- Order 3: Chapter 2: Ukuran Pemusatan: Mean, Median, Modus (64 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Ukuran Pemusatan: Mean, Median, Modus', '[{"insert": "Chapter 2: Ukuran Pemusatan: Mean, Median, Modus"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Ukuran pemusatan menjawab \"nilai tipikalnya berapa?\". Mean = jumlah semua nilai dibagi banyak data. Median = nilai tengah setelah diurutkan. Modus = nilai paling sering muncul. Mean peka terhadap outlier, median lebih tahan."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Data 2,4,4,6,9: mean = 5, median = 4, modus = 4."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Gaji dengan outlier miliarder? Median lebih mewakili."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Python: statistics.mean(), median(), mode()."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Median dari data 3, 1, 7, 5, 9 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '7', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '9', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa fungsi utama kita mempelajari statistika dasar sebelum membuat model prediksi Machine Learning?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk membuat aplikasi di Android dan iOS.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk memastikan ukuran file database kita tidak lebih dari 1 GigaByte.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sebagai "kompas" untuk membaca cerita/pola di balik kumpulan angka acak.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar kita bisa menghitung manual tanpa menggunakan bantuan library Python.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Tiga serangkai ukuran titik pusat data (Central Tendency) adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Min, Max, Range', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean, Median, Modus', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variance, Standard Deviation, Outlier', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sample, Population, Correlation', false);

  -- Order 4: Chapter 3: Ukuran Penyebaran: Variansi & Standar Deviasi (63 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Ukuran Penyebaran: Variansi & Standar Deviasi', '[{"insert": "Chapter 3: Ukuran Penyebaran: Variansi & Standar Deviasi"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Dua kelas bisa punya rata-rata sama tetapi sebaran berbeda. Range = max − min. Variansi = rata-rata kuadrat selisih tiap nilai dari mean. Standar deviasi = akar variansi (satuannya sama dengan data). Semakin kecil, semakin seragam datanya."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Std kecil → data berkumpul dekat mean."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Std besar → data tersebar jauh."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "NumPy: np.var(), np.std()."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Standar deviasi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kuadrat dari mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selisih max-min', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Akar dari variansi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median dikali 2', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Kelemahan utama dari nilai Mean (rata-rata) adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sangat sulit dihitung.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sangat sensitif dan mudah rusak oleh adanya Outlier.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak bisa untuk angka bulat.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selalu bernilai desimal.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Nilai tengah dari data yang telah diurutkan dari terkecil ke terbesar dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Outlier', false);

  -- Order 5: Chapter 4: Distribusi Data (Normal Distribution) (62 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Distribusi Data (Normal Distribution)', '[{"insert": "Chapter 4: Distribusi Data (Normal Distribution)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Distribusi menunjukkan bagaimana nilai tersebar. Distribusi normal berbentuk lonceng simetris dengan mean = median = modus di tengah. Aturan empiris: ±1 std ≈ 68%, ±2 std ≈ 95%, ±3 std ≈ 99,7% data."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Banyak fenomena alam (tinggi badan) mendekati normal."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Distribusi condong (skewed) punya ekor panjang di satu sisi."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Histogram membantu melihat bentuk distribusi."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Pada distribusi normal, sekitar 95% data berada dalam ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±5 std', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±0,5 std', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±2 standar deviasi dari mean', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tepat di mean', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Nilai data yang paling sering muncul dalam suatu kumpulan data disebut...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Varians', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Fungsi utama dari Standar Deviasi adalah mengukur...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tingkat sebaran / ke-jomplang-an data dari rata-ratanya.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Harga jual produk.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Jumlah baris data.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Urutan data otomatis.', false);

  -- Order 6: Chapter 5: Interpretasi Hasil Analisis (60 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Interpretasi Hasil Analisis', '[{"insert": "Chapter 5: Interpretasi Hasil Analisis"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Angka tidak berbicara sendiri, kitalah yang menafsirkannya. Waspadai outlier, ukuran sampel kecil, dan jebakan korelasi ≠ kausalitas: dua hal yang bergerak bersama belum tentu saling menyebabkan. Sampaikan hasil dengan bahasa jelas dan jujur."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Korelasi mengukur hubungan; kausalitas butuh bukti lebih."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Laporkan konteks: ukuran sampel, rentang, dan keterbatasan."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Periksa bias pengambilan data sebelum menyimpulkan."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Pernyataan yang benar tentang korelasi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Korelasi tidak selalu berarti sebab-akibat', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Korelasi hanya ada jika data normal', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Korelasi tidak bisa dihitung', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Korelasi selalu berarti sebab-akibat', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Jika Standar Deviasi suatu kelas sangat kecil, hal itu berarti...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nilai siswa sangat jomplang.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nilai siswa sangat kompak / mirip satu sama lain.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Banyak siswa dapat nilai 0.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak ada nilai rata-rata.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Data yang nilainya sangat menyimpang atau aneh sendiri dibanding data lain dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Outlier', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variable', false);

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

  -- Order 1: Chapter 0: Introduction — Mesin yang Belajar (61 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Introduction — Mesin yang Belajar', '[{"insert": "Chapter 0: Introduction — Mesin yang Belajar"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Bagaimana Netflix tahu film yang kamu suka, atau Gmail menyaring spam? Jawabannya machine learning (ML): komputer belajar pola dari contoh data, bukan dari aturan yang diketik satu per satu."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Tujuan: memahami konsep dan alur dasar ML."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Alur: konsep → jenis → dataset → training → penerapan."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bekal: Python, Pandas, dan Statistik Dasar."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Machine learning adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Perangkat keras khusus', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengetik semua aturan manual', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Komputer belajar pola dari data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bahasa pemrograman', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Perbedaan paling mendasar antara Traditional Programming dengan Machine Learning adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming tidak butuh listrik, Machine Learning butuh.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming kita yang membuat aturan (IF-ELSE), sedangkan Machine Learning komputer yang mencari aturannya sendiri dari data masa lalu.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming menggunakan Python, Machine Learning menggunakan Microsoft Word.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Keduanya sama saja, hanya beda nama pembuatnya.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Sebuah bank ingin membuat sistem otomatis untuk mendeteksi apakah suatu transaksi kartu kredit itu "Aman" atau "Penipuan", berdasarkan ribuan data transaksi tahun lalu yang sudah diberi label "Aman/Penipuan". Metode ML apa yang paling cocok digunakan?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Deep Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reinforcement Learning', false);

  -- Order 2: Chapter 1: Pengenalan Machine Learning (58 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan Machine Learning', '[{"insert": "Chapter 1: Pengenalan Machine Learning"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Pemrograman tradisional: data + aturan → hasil. ML: data + hasil (contoh) → aturan (model). Model adalah \"pola\" yang dipelajari. Setelah belajar, model dipakai untuk memprediksi data baru."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Model dilatih (training) memakai data historis."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Prediksi = menerapkan model ke data baru."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kualitas data sangat menentukan kualitas model (\"garbage in, garbage out\")."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Pada ML, "model" adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kabel jaringan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Aplikasi desain', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pola yang dipelajari dari data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Jenis grafik', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Algoritma Clustering sering digunakan oleh toko online untuk mengelompokkan pelanggan yang sifat belanjanya mirip, padahal toko tersebut tidak memberikan "kunci jawaban/label" grup apa pun di awal. Ini adalah contoh dari...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Statistika Deskriptif', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Mengapa seorang Data Scientist harus membagi datanya menjadi Training Data (Data Latih) dan Testing Data (Data Uji)?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar ukuran file menjadi lebih kecil saat dikirim via email.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Python tidak bisa membaca file yang ukurannya terlalu besar.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk menguji apakah komputer benar-benar memahami pola, bukan sekadar menghafal jawaban dari data latih.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar tampilan grafiknya menjadi dua warna yang berbeda.', false);

  -- Order 3: Chapter 2: Jenis Machine Learning (Supervised vs Unsupervised) (162 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Jenis Machine Learning (Supervised vs Unsupervised)', '[{"insert": "Chapter 2: Jenis Machine Learning (Supervised vs Unsupervised)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Supervised learning belajar dari data berlabel (ada jawaban benar): klasifikasi (kategori, misal spam/ bukan) dan regresi (angka, misal harga rumah). Unsupervised learning mencari pola pada data tanpa label, misal clustering untuk mengelompokkan pelanggan. Ada juga reinforcement learning (belajar dari hadiah)."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Klasifikasi → output kategori; regresi → output angka."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Clustering (K-Means) termasuk unsupervised."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Reinforcement learning: agen belajar lewat reward, misal AI game."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "💻 Kode Full-nya (Bisa Langsung Kamu Copas & Coba!)"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "# 1. Panggil library yang dibutuhkan"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "from sklearn.linear_model import LinearRegression"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 2. Siapkan Data Masa Lalu (Data Latihan)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "data = {"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "''Jam Belajar'': [1, 2, 3, 4], # Kolom X (Fitur / Pertanyaan)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "''Nilai Ujian'': [50, 60, 70, 80] # Kolom Y (Target / Kunci Jawaban)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "}"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df = pd.DataFrame(data)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# Pisahkan mana X (pertanyaan) dan mana Y (jawaban)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "X = df[[''Jam Belajar'']]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "y = df[''Nilai Ujian'']"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 3. Panggil Otak AI-nya dan Suruh Belajar!"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "model_ai = LinearRegression()"}, {"insert": "\n", "attributes": {"code-block": true}}]'::jsonb, 3, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Memprediksi harga rumah termasuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reinforcement', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Clustering', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Klasifikasi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Regresi', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Library atau alat tambahan standar di Python yang paling populer dan sering digunakan untuk membangun model Machine Learning dasar adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scikit-Learn (sklearn)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Microsoft Excel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Tujuan utama dari Machine Learning adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus data lama.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bikin komputer belajar dari data masa lalu untuk membuat prediksi di masa depan.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti sistem operasi.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mematikan koneksi internet.', false);

  -- Order 4: Chapter 3: Dataset & Feature Engineering (66 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Dataset & Feature Engineering', '[{"insert": "Chapter 3: Dataset & Feature Engineering"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Dataset terdiri dari baris (sampel) dan kolom. Fitur (feature) adalah kolom masukan; label/target adalah jawaban yang ingin diprediksi. Feature engineering = menyiapkan fitur: membersihkan, mengubah teks jadi angka (encoding), menskalakan nilai, atau membuat fitur baru."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Contoh: fitur = luas & kamar; label = harga."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Data dibagi: train (belajar) dan test (menguji)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "One-hot encoding mengubah kategori menjadi kolom angka."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kolom yang ingin diprediksi disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Label/target', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Fitur', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Index', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Header', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Perbedaan pendekatan ML dibanding Traditional Programming adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ML tidak pakai data.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pada ML, kita memberi Data dan Jawaban, lalu komputer merumuskan Aturannya sendiri.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional programming hanya untuk Mac.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ML tidak menggunakan algoritma.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Metode ML yang belajar menggunakan data yang sudah dilengkapi ''kunci jawaban'' (label) adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reinforcement Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Deep Learning', false);

  -- Order 5: Chapter 4: Proses Training & Evaluation Model (58 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Proses Training & Evaluation Model', '[{"insert": "Chapter 4: Proses Training & Evaluation Model"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Alur: siapkan data → pilih algoritma → fit/training → predict → evaluasi. Metrik klasifikasi umum: accuracy (persentase tebakan benar). Waspadai overfitting (hafal data latih tapi gagal di data baru) dan underfitting (terlalu sederhana)."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "model.fit(X_train, y_train) untuk melatih."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "model.predict(X_test) lalu bandingkan dengan y_test."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Overfitting: skor train tinggi, skor test rendah."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Model yang sangat bagus di data latih tapi buruk di data baru mengalami ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Overfitting', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Underfitting', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Encoding', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Normalisasi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Metode ML yang mengelompokkan data sendiri tanpa adanya kunci jawaban adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Regression', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Coding', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Persentase pembagian data yang umumnya dipakai untuk Training Data adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '10%', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '20%', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '50%', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '80%', true);

  -- Order 6: Chapter 5: Contoh Penerapan ML di Dunia Nyata (55 kata, ~3 menit, 3 QUIZ)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: Contoh Penerapan ML di Dunia Nyata', '[{"insert": "Chapter 5: Contoh Penerapan ML di Dunia Nyata"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "ML ada di mana-mana: deteksi penipuan bank, diagnosis awal dari citra medis, prediksi cuaca, mobil otonom, hingga asisten suara. Namun ML punya tantangan: bias data, privasi, dan kebutuhan data berkualitas."}, {"insert": "\n"}, {"insert": "Poin Kunci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Kesehatan: deteksi penyakit dari citra."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Keuangan: deteksi transaksi mencurigakan."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Pertanian: prediksi panen dan deteksi hama."}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Contoh penerapan ML di sektor keuangan adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Deteksi penipuan transaksi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mencetak kartu', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengisi baterai', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengetik dokumen', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Library Python utama untuk membuat model Machine Learning dasar adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NumPy', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pandas', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scikit-Learn (sklearn)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Perintah di Scikit-Learn untuk melatih / menyuruh AI belajar dari data adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.predict()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.fit()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.train()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.learn()', false);

END $$;

COMMIT;

-- ============================================================================
-- VERIFIKASI HASIL PECAH CHAPTER DATA SCIENCE (SEMUA 6 MATERI = 6 CHAPTER)
-- ============================================================================
SELECT
  m."order" AS urutan,
  m.title AS materi,
  (SELECT COUNT(*) FROM public.hicode_chapters ch WHERE ch.material_id = m.id) AS jml_chapter,
  (SELECT COUNT(*) FROM public.hicode_questions q
   JOIN public.hicode_chapters ch ON ch.id = q.related_id
   WHERE ch.material_id = m.id AND q.question_type = 'QUIZ') AS jml_quiz,
  (SELECT COUNT(*) FROM public.hicode_questions q
   WHERE q.related_id = m.id AND q.question_type = 'FINAL_PRACTICE') AS jml_final,
  (SELECT COUNT(*) FROM public.hicode_questions q
   WHERE q.related_id = c.id AND q.question_type = 'OVERALL_EXAM') AS jml_ujian_bidang
FROM public.hicode_materials m
JOIN public.hicode_categories c ON c.id = m.category_id
WHERE c.name = 'Data Science'
ORDER BY m."order";
