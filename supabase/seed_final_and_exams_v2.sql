-- ============================================================================
-- HICODE V2 SEED: LATIHAN FINAL (10 SOAL/MATERI) & UJIAN AKHIR BIDANG (OPSI A)
-- Sumber: HICODE.docx.pdf (Bank Soal Resmi Pilihan Ganda, 0 soal kembar)
--
-- CAKUPAN (HANYA SOAL FINAL_PRACTICE & OVERALL_EXAM):
--   1. Data Science    : 6 Materi x 10 FINAL_PRACTICE (60) + 30 OVERALL_EXAM
--   2. Networking      : 6 Materi x 10 FINAL_PRACTICE (60) + 30 OVERALL_EXAM
--   3. Web Development : Git & REST API x 10 FINAL_PRACTICE (20)
--                        + 25 OVERALL_EXAM (5 Git + 5 REST API + 5 HTML + 5 CSS + 5 JS)
--
-- JAMINAN KEAMANAN:
--   * TIDAK menyentuh tabel hicode_chapters (semua materi/chapter utuh 100%).
--   * TIDAK menyentuh soal QUIZ per chapter maupun progres/leaderboard user.
--   * TIDAK menyentuh materi HTML, CSS, JavaScript, maupun bidang AI & Robotics.
--   * IDEMPOTENT: Aman dijalankan ulang di Supabase DEV maupun PROD.
-- ============================================================================

BEGIN;

DO $$
DECLARE
  v_cat_id uuid;
  v_mat_id uuid;
  v_q_id uuid;
  v_src_q record;
  v_v1_mat_title text;
BEGIN

  -- ==========================================================================
  -- BIDANG: DATA SCIENCE
  -- ==========================================================================
  SELECT id INTO v_cat_id FROM public.hicode_categories
  WHERE name = 'Data Science' LIMIT 1;
  IF v_cat_id IS NULL THEN
    RAISE EXCEPTION 'Kategori Data Science tidak ditemukan. Jalankan schema_hicode_v2.sql terlebih dahulu.';
  END IF;

  -- [FINAL_PRACTICE] Materi 1 - Python Dasar (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 1 - Python Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 1 - Python Dasar tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Python adalah bahasa pemrograman bertipe ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Markup', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya kode mesin', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Interpreted tingkat tinggi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya untuk desain grafis', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Tipe data untuk teks adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'float', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'int', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'bool', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'str', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Hasil dari 2 ** 3 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '9', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '8', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '6', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Hasil dari 10 % 3 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3.33', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '0', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Nilai yang valid bertipe bool adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '"True"', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1.0', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'True', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'yes', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Cara membuat list yang benar adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'buah = {"apel","jeruk":}', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'buah = <apel,jeruk>', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'buah = (apel jeruk)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'buah = ["apel","jeruk"]', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Method untuk menambah item di akhir list adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'append()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'insert_end()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'add()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'push_back()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Hasil len([4,5,6]) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '4', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '2', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '6', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Kata kunci untuk mendefinisikan function adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'define', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'func', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'def', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'function', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Blok kode setelah if ditandai dengan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Indentasi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Titik koma', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tanda kurung siku', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kurung kurawal { }', false);

  -- [FINAL_PRACTICE] Materi 2 - NumPy (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 2 - NumPy' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 2 - NumPy tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Objek utama pada NumPy disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'series', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ndarray', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'tensorlist', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'dataframe', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perintah memasang NumPy adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'install numpy', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pip install numpy', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'python numpy.exe', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'get numpy', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'np.zeros(3) menghasilkan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[0. 0. 0.]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[3]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[0 3]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[1 1 1]', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'np.ones((2,2)) menghasilkan matriks berisi ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kosong', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Acak', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Satu semua', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nol semua', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Atribut jumlah dimensi array adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'dims', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'dimension_count', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ndim', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'rank_of', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Hasil np.array([1,2,3,4]).sum() adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '4', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '6', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '10', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '24', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Hasil np.array([2,4,6]).mean() adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '4', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '6', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '12', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'arr.reshape(2,3) hanya dapat dilakukan jika arr memiliki ... elemen')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '4', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '7', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '6', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Elemen pada ndarray harus ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya boolean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bertipe sama (homogen)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya teks', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bertipe berbeda', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'np.linspace(0,1,5) menghasilkan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '10 angka', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1 angka', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5 angka berjarak sama dari 0 sampai 1', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Angka acak', false);

  -- [FINAL_PRACTICE] Materi 3 - Pandas (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 3 - Pandas' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 3 - Pandas tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Alias umum untuk Pandas adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pa', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pn', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pnd', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Satu kolom data pada Pandas disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'List', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Row', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Frame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Method untuk melihat ringkasan statistik kolom numerik adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.summary()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.stats()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.describe()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.about()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Method untuk melihat tipe data dan jumlah non-null adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.dtype_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.meta()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.types()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.info()', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Method untuk menghitung nilai kosong per kolom adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.count_na', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.isna().sum()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.empty()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'df.null()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Method untuk membuang baris yang mengandung NaN adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'clean()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'dropna()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'delna()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'remove_nan()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Method untuk menghapus data duplikat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'clean_dup()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'unique_only()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'drop_duplicates()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'remove_dup()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'df.loc bekerja berdasarkan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Warna', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Label', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Ukuran file', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Posisi saja', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'df.shape menghasilkan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nama kolom', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '(jumlah baris, jumlah kolom)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tipe data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Isi pertama', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Untuk mengurutkan data berdasarkan kolom dipakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'sort_values()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'arrange()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'rank_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'order()', false);

  -- [FINAL_PRACTICE] Materi 4 - Data Visualization (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 4 - Data Visualization' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 4 - Data Visualization tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Library visualisasi dasar Python adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Flask', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tkinter-only', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Requests', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perintah impor yang umum untuk Matplotlib adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'from plt import *', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import matplotlib.pyplot as plt', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import plot as mp', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import matplotlib.show', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Fungsi membuat bar chart vertikal adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.bar()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.stick()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.column()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.barv()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Fungsi membuat grafik garis adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.curve()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.plot()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.line_only()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.draw()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Fungsi membuat scatter plot adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.scatter()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.spread()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.dots()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.point()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Fungsi membuat pie chart adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.round()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.slice()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.circle()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.pie()', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Fungsi memberi judul grafik adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.name()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.caption_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.head()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.title()', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Parameter autopct pada plt.pie berfungsi ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus label', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menampilkan persentase pada irisan', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah warna otomatis', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memutar grafik', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Histogram dipakai untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membandingkan 2 kota', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Daftar nama', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menampilkan peta', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Melihat distribusi data', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Box plot menampilkan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median, kuartil, dan outlier', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya rata-rata', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Gambar', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya jumlah data', false);

  -- [FINAL_PRACTICE] Materi 5 - Statistik Dasar (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 5 - Statistik Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 5 - Statistik Dasar tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Statistik yang meringkas data yang ada disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Acak', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Inferensial', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Deskriptif', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Prediktif saja', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Nilai yang paling sering muncul disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Range', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Mean dari 10, 20, 30 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '60', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '10', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '30', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '20', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Median dari 2, 8, 4, 6 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '6', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '8', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '4', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Range dari data 5, 9, 12, 20 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '15', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '20', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '9', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Ukuran yang PALING tahan terhadap outlier adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variansi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Jumlah', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Variansi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median kuadrat', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Akar mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Rata-rata kuadrat selisih dari mean', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selisih terbesar', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Satuan standar deviasi sama dengan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kuadrat data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tanpa satuan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Persen', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Satuan data asli', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Distribusi normal berbentuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Persegi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Zig-zag', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Lonceng', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Garis lurus', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Dalam distribusi normal, ±1 std mencakup ± ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '99,7%', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '68%', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '50%', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '95%', false);

  -- [FINAL_PRACTICE] Materi 6 - Machine Learning Dasar (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 6 - Machine Learning Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 6 - Machine Learning Dasar tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Library ML populer di Python adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Flask', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Requests', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'scikit-learn', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Django', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Prediksi spam/bukan spam termasuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Clustering', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Regresi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Klasifikasi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Visualisasi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Prediksi suhu esok hari (angka) termasuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Clustering', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Encoding', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Regresi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Klasifikasi biner', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Mengelompokkan pelanggan tanpa label adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Clustering', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Klasifikasi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Labeling', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Regresi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Algoritma K-Means termasuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Rule-based', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Database', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Kolom masukan untuk model disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Output', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Label', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Epoch', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Fitur', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Fungsi scikit-learn untuk melatih model adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'learn_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'fit()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'start()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'train_now()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Fungsi untuk membuat prediksi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'fit_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'guess()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'predict()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'show()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Pembagian data latih dan uji biasa memakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'data_cut', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'test_only', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'split_all', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'train_test_split', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Underfitting artinya model ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Terlalu hafal data latih', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak punya data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Terlalu sederhana sehingga gagal menangkap pola', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selalu benar', false);

  -- [OVERALL_EXAM] Ujian Akhir Bidang Data Science
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'OVERALL_EXAM' AND related_id = v_cat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'OVERALL_EXAM' AND related_id = v_cat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Perulangan yang berjalan selama kondisi bernilai True adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'while', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'loop', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'for', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'repeat', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Cara mengakses nilai "nama" dari dict siswa adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'siswa(nama)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'siswa.nama()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'siswa->nama', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'siswa["nama"]', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Perintah memasukkan library math adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import math', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'include math', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'require math', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'using math', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Index pertama sebuah list adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '-1', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'tergantung isi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '0', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Hasil type("100") adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'bool', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'str', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'int', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'float', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Untuk mengambil kolom pertama matriks m dipakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'm.col(0)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'm[0]0', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'm[:,0]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'm[0,:]', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Operasi np.array([1,2,3]) * 3 menghasilkan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[1 2 3 1 2 3 1 2 3]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[1 2 3 3]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[3 6 9]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Fungsi menghitung standar deviasi di NumPy adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.std', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.sd', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.dev', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.sigma', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'arr[arr > 3] disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Broadcasting', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Casting', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reshaping', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Boolean indexing', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Dalam slicing arr[1:4], elemen indeks 4 ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Ikut terambil', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Terambil dua kali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menyebabkan error', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak ikut terambil', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Untuk menghitung rata-rata per kelompok dipakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'split()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'merge()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pivot_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'groupby()', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Menggabungkan dua DataFrame berdasarkan kolom kunci memakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'glue()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'link()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'attach()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'merge()', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Untuk mengganti nama kolom dipakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'alias()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'rename()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'relabel_all()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'retitle()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Kondisi gabungan "dan" pada filter Pandas ditulis dengan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '&', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '+', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'and', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '&&', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Untuk membaca Excel dengan Pandas dipakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.read_excel()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.open_xlsx()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.load_excel()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pd.excel()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Grafik yang paling cocok untuk korelasi jam belajar vs nilai adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Peta', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar kategori', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter plot', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Grafik untuk proporsi bagian terhadap total adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie chart', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Fungsi memberi label sumbu x adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.xtext()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.xname()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.xlabel()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.xtitle_all()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Library visualisasi statistik berbasis Matplotlib yang lebih cantik adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pillow', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pytest', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NumPy', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Pada grafik yang baik, warna sebaiknya dipakai untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengacak pembaca', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menyembunyikan data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menonjolkan pesan utama', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghias sebanyak mungkin', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Data kategorikal contohnya ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Warna favorit', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Berat badan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tinggi badan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Suhu', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Sampel yang baik haruslah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dipilih sesuka hati', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Representatif', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sedikit saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya yang setuju', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Titik data yang jauh dari pola umum disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kuartil', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Outlier', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Berdasarkan aturan empiris Distribusi Normal, sekitar 95% data berada dalam rentang ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±1 standar deviasi dari mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±2 standar deviasi dari mean', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±3 standar deviasi dari mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '±5 standar deviasi dari mean', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Korelasi positif berarti ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Saat X naik Y cenderung naik', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'X dan Y tak berhubungan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Y selalu 0', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Saat X naik Y turun', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Overfitting dapat dikurangi dengan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mematikan komputer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menambah data & menyederhanakan model', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menambah noise saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus data uji', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'One-hot encoding dipakai untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menyimpan file', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus outlier', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah kategori menjadi angka biner', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menggambar grafik', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Metrik yang mengukur persentase prediksi benar adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variance', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Epoch', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Latency', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Accuracy', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Pada supervised learning, data harus memiliki ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Label', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Suara', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Gambar', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Warna', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Reinforcement learning belajar dari ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Gambar saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Label statis', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reward/hadiah', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Teks saja', false);


  -- ==========================================================================
  -- BIDANG: NETWORKING
  -- ==========================================================================
  SELECT id INTO v_cat_id FROM public.hicode_categories
  WHERE name = 'Networking' LIMIT 1;
  IF v_cat_id IS NULL THEN
    RAISE EXCEPTION 'Kategori Networking tidak ditemukan. Jalankan schema_hicode_v2.sql terlebih dahulu.';
  END IF;

  -- [FINAL_PRACTICE] Materi 1 - Dasar Jaringan (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 1 - Dasar Jaringan' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 1 - Dasar Jaringan tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Jaringan yang mencakup satu kota disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'MAN', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'PAN', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'LAN', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'WLAN', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Alamat fisik perangkat jaringan disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'MAC address', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IP publik', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Domain', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Port', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perangkat yang meneruskan data berdasar MAC address adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modem', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Switch', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Router', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Repeater', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Perangkat yang menentukan jalur antar jaringan berdasar IP adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Router', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Switch', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NIC', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hub', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Topologi yang berpusat pada satu perangkat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bus', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Star', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Point', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Ring', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Kabel jaringan yang memakai cahaya adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Koaksial', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'UTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Fiber optic', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HDMI', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Standar kabel UTP yang umum untuk jaringan gigabit adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Cat6', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Cat1', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Cat0', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Cat9', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Frekuensi umum Wi-Fi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '100 MHz saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '2,4 GHz dan 5 GHz', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1 THz', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '10 Hz', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Kepanjangan LAN adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Large Area Network', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Local Area Network', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Linked Access Node', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Long Area Net', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Model jaringan dengan satu penyedia layanan dan banyak peminta disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Peer-to-peer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Client-server', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Star-only', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Ring-only', false);

  -- [FINAL_PRACTICE] Materi 2 - Model OSI (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 2 - Model OSI' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 2 - Model OSI tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Layer 4 pada OSI adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Transport', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Presentation', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Session', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Layer 3 pada OSI adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Data Link', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Application', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Transport', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perangkat utama Layer 2 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Router', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Switch', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Gateway', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Firewall aplikasi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Perangkat utama Layer 3 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Router', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kabel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hub', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Repeater', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Unit data (PDU) Layer 4 TCP adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bit', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Frame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Packet', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Segment', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Unit data Layer 3 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Segment', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Frame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Packet', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bit', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Enkripsi dan kompresi merupakan tugas layer ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Physical', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Presentation', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Session', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Protokol berikut yang berada di Layer 7 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HTTP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ARP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Ethernet', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Hub dan repeater bekerja pada layer ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Transport', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Physical', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Application', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Kabel UTP termasuk layer ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Data Link', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Physical', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Session', false);

  -- [FINAL_PRACTICE] Materi 3 - TCP/IP (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 3 - TCP/IP' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 3 - TCP/IP tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Protokol yang andal dan berorientasi koneksi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'UDP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'TCP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ARP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ICMP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Protokol cepat tanpa koneksi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'TCP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SSH', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'UDP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'FTP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Port default HTTP adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '443', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '53', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '22', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '80', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Port default DNS adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '53', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '110', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3306', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '80', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Port default SSH adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '22', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '25', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '23', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '21', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Protokol pemetaan IP ke MAC adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SMTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DHCP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DNS', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ARP', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Protokol untuk mengirim email adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SMTP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HTTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SNMP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NTP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Jumlah bit alamat IPv4 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '16', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '128', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '64', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '32', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Protokol utama pengalamatan di Internet layer adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HTTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'UDP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'TCP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Traceroute memanfaatkan protokol ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'FTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ICMP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'POP3', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SMTP', false);

  -- [FINAL_PRACTICE] Materi 4 - IP Address & Subnetting (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 4 - IP Address & Subnetting' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 4 - IP Address & Subnetting tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Panjang alamat IPv4 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '48 bit', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '128 bit', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '64 bit', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '32 bit', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Panjang alamat IPv6 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '64 bit', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '256 bit', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '32 bit', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '128 bit', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Nilai maksimum satu oktet IPv4 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '128', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '256', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '254', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Subnet mask /24 sama dengan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.255.255.192', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.255.255.0', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.0.0.0', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.255.0.0', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Jumlah host valid pada /24 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '254', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '252', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '256', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Jumlah host valid pada /30 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '6', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '8', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '2', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '4', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Subnet mask /25 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.255.255.192', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.255.255.0', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.255.254.0', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.255.255.128', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Alamat 192.168.5.20 termasuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IP publik', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Multicast', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IP privat', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Loopback', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Alamat 172.16.5.1 termasuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Loopback', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IP privat', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'APIPA', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IP publik', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Alamat yang dipakai untuk mengirim ke semua host dalam subnet adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Gateway', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Broadcast', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Loopback', false);

  -- [FINAL_PRACTICE] Materi 5 - Routing (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 5 - Routing' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 5 - Routing tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perangkat utama routing adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Repeater', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Router', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Switch Layer 1', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hub', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Tabel yang berisi daftar rute disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Routing table', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DNS cache', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ARP cache saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'MAC table', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Router bekerja pada OSI layer ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '7', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '2', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Default route ditulis sebagai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '127.0.0.0/8', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1.1.1.1/32', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '0.0.0.0/0', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255.0.0.0/8', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Rute yang dimasukkan manual disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dynamic route', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Static route', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'RIP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'OSPF', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Protokol routing berbasis hop count adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'RIP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'BGP saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'OSPF', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DNS', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Maksimum hop RIP adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '15', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '10', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '16', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '255', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Protokol link-state yang populer adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'OSPF', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'RIP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'FTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ARP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'OSPF memakai algoritma ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dijkstra (SPF)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Huffman', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Binary search', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bubble sort', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Administrative distance static route default adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '120', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '110', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '0 selalu', false);

  -- [FINAL_PRACTICE] Materi 6 - Network Security Dasar (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 6 - Network Security Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 6 - Network Security Dasar tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'CIA Triad terdiri dari ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Code, Input, Output', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Copy, Install, Apply', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Cache, Index, Access', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Confidentiality, Integrity, Availability', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Firewall berfungsi untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memutar musik', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengompres file', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memfilter lalu lintas jaringan', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengisi daya', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Penipuan lewat email/pesan palsu untuk mencuri data disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Routing', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Phishing', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Caching', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Subnetting', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Malware yang mengunci data dan meminta tebusan adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Driver', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Adware ringan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Spreadsheet', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Ransomware', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Serangan yang menyadap antara dua pihak disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reboot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Man-in-the-middle', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Ping', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DHCP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', '2FA berarti ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dua password sama', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dua router', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Autentikasi dua faktor', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dua firewall', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Enkripsi Wi-Fi yang paling aman saat ini adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tanpa enkripsi', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'WPA', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'WPA3', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'WEP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Tindakan terbaik pada Wi-Fi publik adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menonaktifkan antivirus', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menggunakan VPN', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengirim data bank tanpa perlindungan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membagikan password', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Password yang kuat sebaiknya ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '123456', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nama sendiri', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Panjang, unik, dan kombinasi karakter', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tanggal lahir', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Patch/update berkala berguna untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menutup celah keamanan', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti warna', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memperlambat perangkat', false);

  -- [OVERALL_EXAM] Ujian Akhir Bidang Networking
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'OVERALL_EXAM' AND related_id = v_cat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'OVERALL_EXAM' AND related_id = v_cat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Alamat logis perangkat pada jaringan adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Serial number', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'MAC address', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IP address', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Baud rate', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Layanan yang memberikan IP otomatis pada perangkat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DHCP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HTTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DNS', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SMTP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Perintah untuk menguji konektivitas ke host lain adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'cd', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'dir', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ping', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'echo', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Kelemahan utama topologi star adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Terlalu murah', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Perlu satu kabel panjang', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Switch pusat gagal membuat semua terdampak', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak bisa dipakai', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Bluetooth termasuk jenis jaringan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'WAN', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'PAN', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SAN', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'MAN', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Proses membungkus data dengan header disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Switching', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Encapsulation', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Decryption', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Routing', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Layer yang mengatur sesi (buka-kelola-tutup) adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Transport', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Session', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Physical', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'IP address bekerja pada layer ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Physical', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Data Link', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Presentation', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Jembatan keledai "Please Do Not Throw Sausage Pizza Away" dimulai dari layer ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Physical', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Session', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Application', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Layer yang bertanggung jawab atas port adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Physical', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Data Link', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Transport', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Streaming video langsung sering memakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Telnet', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'UDP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'POP3', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'FTP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Transfer file yang butuh akurasi sebaiknya memakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'TCP', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ICMP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Broadcast', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'UDP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Application layer TCP/IP setara dengan OSI layer ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '5, 6, dan 7', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1 dan 2', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '4', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '3', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Protokol untuk mengambil email dari server selain POP3 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ARP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SNMP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SMTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'IMAP', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'HTTPS memakai enkripsi ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'FTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'RIP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ARP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'TLS', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Alamat pertama dalam blok subnet disebut alamat ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Loopback', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Broadcast', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Network', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Gateway', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Teknik pembagian subnet dengan ukuran berbeda adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'VLSM', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'FLSM', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DHCP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NAT', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', '/27 memiliki jumlah alamat total ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '64', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '27', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '16', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '32', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Alamat broadcast subnet 192.168.1.0/26 adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '192.168.1.62', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '192.168.1.63', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '192.168.1.255', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '192.168.1.64', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Perangkat yang menjadi pintu keluar jaringan disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Repeater', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Switch', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hub', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Default gateway', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Perintah traceroute pada Windows adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'hop', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'trace', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'tracert', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'route-find', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Longest prefix match artinya ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Rute paling lama', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Rute acak', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Rute paling spesifik dipilih', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Rute terpendek nama', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Router mencatat alamat tujuan berikutnya yang disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Next hop', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Next frame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Backhop', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Main port', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Dynamic routing unggul pada ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak butuh IP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tanpa konfigurasi sama sekali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Penyesuaian otomatis saat topologi berubah', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak butuh router', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Protokol routing antar sistem otonom di internet adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'STP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'RIP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DHCP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'BGP', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'VPN berfungsi untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mempercepat printer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menaikkan RAM', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat terowongan terenkripsi', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti IP printer', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Serangan DDoS bertujuan untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mencuri foto saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat layanan tidak tersedia', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menambah storage', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah wallpaper', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Prinsip least privilege adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memberi hak akses seperlunya', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memberi semua hak ke semua orang', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tanpa login', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus semua akun', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Jenis firewall yang melacak status koneksi adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Printer spooling', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mail filter', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Static page', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Stateful inspection', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Social engineering menyerang ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Faktor manusia', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya listrik', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya monitor', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya kabel', false);


  -- ==========================================================================
  -- BIDANG: WEB DEVELOPMENT
  -- ==========================================================================
  SELECT id INTO v_cat_id FROM public.hicode_categories
  WHERE name = 'Web Development' LIMIT 1;
  IF v_cat_id IS NULL THEN
    RAISE EXCEPTION 'Kategori Web Development tidak ditemukan. Jalankan schema_hicode_v2.sql terlebih dahulu.';
  END IF;

  -- [FINAL_PRACTICE] Materi 4 - Git & GitHub (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 4 - Git & GitHub' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 4 - Git & GitHub tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perintah membuat repository Git baru di folder saat ini adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git start', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git new', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git create', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git init', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perintah menyalin repository dari GitHub ke komputer adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git fork', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git copy', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git clone', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git download', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perintah yang menyimpan snapshot staging ke riwayat adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git commit', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git stage', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git log', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git save', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Area tempat perubahan menunggu sebelum di-commit disebut ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Branch', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Staging area', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Stash', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Remote', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Perintah untuk melihat riwayat commit adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git status', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git show-all', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git history', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git log', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'File .gitignore berfungsi untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus file permanen', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mempercepat commit', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengunci repo', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengabaikan file/folder agar tidak dilacak Git', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Perintah yang menggabungkan branch fitur ke branch aktif adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git join', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git push', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git combine', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git merge', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Perintah untuk melihat daftar branch lokal adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git branch', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git tree', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git switch', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git list', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Perintah untuk mengambil dan menggabungkan perubahan dari remote adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git push', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git add', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git pull', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git init', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Nama remote default saat melakukan git clone adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'server', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'origin', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'master', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'upstream', false);

  -- [FINAL_PRACTICE] Materi 5 - REST API (10 Soal)
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 5 - REST API' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 5 - REST API tidak ditemukan.';
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'REST API umumnya berjalan di atas protokol ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'FTP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SSH', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HTTP/HTTPS', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'SMTP', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Method HTTP untuk membuat data baru adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'POST', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'GET', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'TRACE', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HEAD', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Status code 201 berarti ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Created (berhasil dibuat)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Not Found', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Server Error', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unauthorized', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Status code 500 menandakan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Redirect', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sukses', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kesalahan di sisi server', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kesalahan input client', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Status code 401 berarti ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'OK', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unauthorized (belum terautentikasi)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Gateway Timeout', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Created', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Header yang memberi tahu server bahwa body berformat JSON adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Content-Type: application/json', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Host-Name', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Cache-Only', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Accept-Language', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Untuk mengirim objek JS sebagai body JSON kita memakai ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Object.text()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'String.json()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'JSON.stringify()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'JSON.read()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'fetch() mengembalikan ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'String', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Array', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Promise', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Boolean', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Kata kunci yang membuat kode menunggu hasil Promise adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'stop', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'await', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'pause', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'hold', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Method yang idempoten untuk mengganti seluruh resource adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'CONNECT', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'POST', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'PUT', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'OPTIONS', false);

  -- [OVERALL_EXAM] Ujian Akhir Bidang Web Development
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT id FROM public.hicode_questions
    WHERE question_type = 'OVERALL_EXAM' AND related_id = v_cat_id
  );
  DELETE FROM public.hicode_questions
  WHERE question_type = 'OVERALL_EXAM' AND related_id = v_cat_id;

  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Fork di GitHub artinya ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengunci branch', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus repo', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menggabungkan dua branch', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menyalin repo orang lain ke akun sendiri', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Berikut yang BUKAN bagian dari alur Pull Request adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Review kode', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memformat ulang laptop', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Diskusi perubahan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Merge ke branch tujuan', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Perintah menambahkan SEMUA perubahan ke staging adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git stage --none', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git push all', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git add .', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'git commit all', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Git dibuat pertama kali oleh ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bill Gates', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Guido van Rossum', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Linus Torvalds', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mark Zuckerberg', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Perintah git switch main digunakan untuk ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus main', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menggabungkan main', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat repo', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Berpindah ke branch main', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Method yang dipakai untuk MENGHAPUS resource adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DROP', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'REMOVE', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DELETE', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'CLEAR', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Prinsip "stateless" pada REST berarti ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Server menyimpan sesi tiap client', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tiap request membawa semua informasi yang dibutuhkan', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'API tanpa data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'API tidak punya URL', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Menengah', 'Berikut contoh URL endpoint yang benar adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'users@5.com', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ftp:///users', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'api//contoh::users', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'https://api.contoh.com/users/5', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Sulit', 'Cara aman menyisipkan teks dari API ke DOM tanpa risiko XSS adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'document.write', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'eval', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'innerHTML', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'textContent', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_cat_id, 'OVERALL_EXAM', 'Mudah', 'Berikut yang termasuk format respons JSON valid adalah ...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '{nama:Budi;umur:17}', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '{"nama":"Budi","umur":17}', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'nama=Budi&umur=17 saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '<nama>Budi', false);

  -- Salin 5 soal masing-masing dari HTML, CSS, & JavaScript V1 ke OVERALL_EXAM Web Development
  -- (Hanya COPY ke OVERALL_EXAM; soal asli HTML/CSS/JS sama sekali tidak diubah)
  FOREACH v_v1_mat_title IN ARRAY ARRAY['Materi 1 - HTML', 'Materi 2 - CSS', 'Materi 3 - JavaScript'] LOOP
    SELECT id INTO v_mat_id FROM public.hicode_materials
    WHERE category_id = v_cat_id AND title = v_v1_mat_title LIMIT 1;

    IF v_mat_id IS NOT NULL THEN
      FOR v_src_q IN (
        SELECT q.id, q.difficulty, q.question_text, q.image_url
        FROM public.hicode_questions q
        WHERE (q.question_type = 'FINAL_PRACTICE' AND q.related_id = v_mat_id)
           OR (q.question_type = 'QUIZ' AND q.related_id IN (
                 SELECT ch.id FROM public.hicode_chapters ch WHERE ch.material_id = v_mat_id
               ))
        ORDER BY CASE WHEN q.question_type = 'FINAL_PRACTICE' THEN 0 ELSE 1 END, q.created_at, q.id
        LIMIT 5
      ) LOOP
        INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
        VALUES (v_cat_id, 'OVERALL_EXAM', COALESCE(v_src_q.difficulty, 'Menengah'), v_src_q.question_text, v_src_q.image_url)
        RETURNING id INTO v_q_id;

        INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct)
        SELECT v_q_id, o.option_text, o.image_url, o.is_correct
        FROM public.hicode_options o
        WHERE o.question_id = v_src_q.id;
      END LOOP;
    END IF;
  END LOOP;

END $$;

COMMIT;

-- ============================================================================
-- VERIFIKASI HASIL SEED FINAL & UJIAN AKHIR SEMUA 4 BIDANG
-- ============================================================================
SELECT
  c."order" AS ord_bidang,
  c.name AS bidang,
  m."order" AS ord_materi,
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
ORDER BY c."order", m."order";
