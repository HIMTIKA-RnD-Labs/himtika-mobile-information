-- ============================================================================
-- SYNC SOAL & OPSI V1 LENGKAP (HTML, CSS, JavaScript, C++) DARI PROD KE DEV
-- Mengganti 80 soal & 320 opsi V1 di Supabase DEV yang sebelumnya terpotong
-- (0/1/2 opsi), sekaligus menyalin ulang 15 soal V1 ke OVERALL_EXAM Web Dev
-- lengkap dengan image_url soal & opsi.
--
-- JAMINAN KEAMANAN:
--   * HANYA menyentuh soal & opsi milik Materi 1-3 Web Dev (HTML/CSS/JS),
--     Materi 1 AI (C++), dan 15 soal V1 di OVERALL_EXAM Web Development.
--   * TIDAK menyentuh tabel hicode_chapters, materi V2 baru, kuis V2 baru,
--     10 soal Git/REST API di OVERALL_EXAM Web Dev, maupun progres user.
--   * IDEMPOTENT & TRANSACTION-WRAPPED (BEGIN ... COMMIT).
-- ============================================================================

BEGIN;

DO $$
DECLARE
  v_web_cat_id uuid;
  v_mat_id uuid;
  v_ch_id uuid;
  v_q_id uuid;
  v_src_q record;
  v_v1_mat_title text;
BEGIN
  SELECT id INTO v_web_cat_id FROM public.hicode_categories
  WHERE name = 'Web Development' LIMIT 1;

  -- 1. Bersihkan soal & opsi lama HANYA untuk 4 materi V1 (termasuk salinan V1 lama di OVERALL_EXAM Web Dev)
  IF v_web_cat_id IS NOT NULL THEN
    DELETE FROM public.hicode_options
    WHERE question_id IN (
      SELECT q.id FROM public.hicode_questions q
      WHERE q.question_type = 'OVERALL_EXAM'
        AND q.related_id = v_web_cat_id
        AND q.question_text IN (
          SELECT v1q.question_text FROM public.hicode_questions v1q
          WHERE (v1q.question_type = 'FINAL_PRACTICE' AND v1q.related_id IN (
                   '1c298e83-290d-4760-a355-36a0a8c3fbcb',
                   'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
                   '67a026b4-27f4-45e7-b628-7169b1f174b4'))
             OR (v1q.question_type = 'QUIZ' AND v1q.related_id IN (
                   SELECT ch.id FROM public.hicode_chapters ch WHERE ch.material_id IN (
                     '1c298e83-290d-4760-a355-36a0a8c3fbcb',
                     'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
                     '67a026b4-27f4-45e7-b628-7169b1f174b4')))
        )
    );
    DELETE FROM public.hicode_questions
    WHERE question_type = 'OVERALL_EXAM'
      AND related_id = v_web_cat_id
      AND question_text IN (
        SELECT v1q.question_text FROM public.hicode_questions v1q
        WHERE (v1q.question_type = 'FINAL_PRACTICE' AND v1q.related_id IN (
                 '1c298e83-290d-4760-a355-36a0a8c3fbcb',
                 'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
                 '67a026b4-27f4-45e7-b628-7169b1f174b4'))
           OR (v1q.question_type = 'QUIZ' AND v1q.related_id IN (
                 SELECT ch.id FROM public.hicode_chapters ch WHERE ch.material_id IN (
                   '1c298e83-290d-4760-a355-36a0a8c3fbcb',
                   'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
                   '67a026b4-27f4-45e7-b628-7169b1f174b4')))
      );
  END IF;

  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE (q.question_type = 'FINAL_PRACTICE' AND q.related_id IN (
             '1c298e83-290d-4760-a355-36a0a8c3fbcb',
             'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
             '67a026b4-27f4-45e7-b628-7169b1f174b4',
             'c03e6b3e-9b14-46db-9a08-8c147bf89830'))
       OR (q.question_type = 'QUIZ' AND q.related_id IN (
             SELECT ch.id FROM public.hicode_chapters ch WHERE ch.material_id IN (
               '1c298e83-290d-4760-a355-36a0a8c3fbcb',
               'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
               '67a026b4-27f4-45e7-b628-7169b1f174b4',
               'c03e6b3e-9b14-46db-9a08-8c147bf89830')))
  );
  DELETE FROM public.hicode_questions
  WHERE (question_type = 'FINAL_PRACTICE' AND related_id IN (
           '1c298e83-290d-4760-a355-36a0a8c3fbcb',
           'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
           '67a026b4-27f4-45e7-b628-7169b1f174b4',
           'c03e6b3e-9b14-46db-9a08-8c147bf89830'))
     OR (question_type = 'QUIZ' AND related_id IN (
           SELECT ch.id FROM public.hicode_chapters ch WHERE ch.material_id IN (
             '1c298e83-290d-4760-a355-36a0a8c3fbcb',
             'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
             '67a026b4-27f4-45e7-b628-7169b1f174b4',
             'c03e6b3e-9b14-46db-9a08-8c147bf89830')));

  -- 2. Insert ulang 80 soal & 320 opsi lengkap dari PROD

  -- ==========================================================================
  -- Materi 1 - HTML (20 Soal, 80 Opsi)
  -- ==========================================================================
  v_mat_id := '1c298e83-290d-4760-a355-36a0a8c3fbcb'::uuid;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Apa keuntungan utama dari menggunakan elemen semantik HTML5 seperti <nav>, <section>, dan <article> dibandingkan <div> biasa?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Membantu pembaca layar (screen reader) dan mesin pencari memahami struktur halaman', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Lebih mudah diwarnai dengan CSS', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Tidak perlu lagi menambahkan class dan id', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Kode HTML otomatis lebih cepat dimuat', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Apa perbedaan utama antara <section> dan <div>?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<section> hanya bisa di dalam <article>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<div> hanya digunakan dalam formulir', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<section> memiliki makna semantik, sedangkan <div> tidak', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<div> tidak bisa diberi class', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', E'Perhatikan gambar berikut:\nDari kode tersebut yang termasuk “Tag pembuka elemen paragraf” & “Atribut pada tag <img> adalah…', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762766174342_1000136020_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<p> dan src=”foto.jpg”', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<div> dan alt=”Foto Saya”', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<img> dan src=”foto.jpg”', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<p> dan alt=”Foto Saya”', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Manakah struktur HTML semantik berikut untuk menampilkan artikel berita dengan judul, isi paragraf, dan nama penulis?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<div>', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762766361235_1000136031_out.jpg', false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<section>', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762766360988_1000136030_out.jpg', false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<article>', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762766360337_1000136029_out.jpg', true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<main>', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762766361415_1000136032_out.jpg', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Mengapa tag <label> penting saat membuat formulir HTML yang dapat diakses (accessible)?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Untuk memberi warna pada input', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, E'Untuk menghubungkan teks deskriptif dengan elemen input, terutama\rbagi pembaca layar', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Untuk memperbesar ukuran input', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Karena tanpa label, input tidak bisa dikirim ke server', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'HTML adalah singkatan dari…', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Hyper Technology Machine Language', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Hyperlink and Text Markup Language', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'HyperText Markup Language', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'HyperText Machine Logic', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Apa keluaran yang dihasilkan oleh kode berikut ini dalam browser:', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762767002351_1000136055_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Error karena tidak ada tag penutup </li>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menampilkan daftar bullet dengan 2 item saja', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Tidak Menampilkan apa-apa', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menampilkan daftar bullet dengan 3 item', NULL, true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Dari potongan kode berikut, Apa yang akan dikirim ke server jika kotak centang tidak dicentang saat tombol submit ditekan?', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762766558564_1000136035_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'tidak ada data setuju yang dikirim', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'setuju=undefined', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'setuju=off', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'setuju=false', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Apa yang terjadi jika Anda menulis:', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762767203592_1000136056_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Akan error di browser', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Tidak terjadi apa-apa', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Gambar ditampilkan, tapi tidak bisa di klik', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Gambar menjadi sebuah tautan yang bisa di klik', NULL, true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Manakah kombinasi tag yang paling tepat digunakan untuk menyusun menu navigasi utama dengan tautan ke halaman lain?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<article>', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762766871139_1000136049_out.jpg', false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<nav>', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762766870934_1000136048_out.jpg', true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<div>', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762766870199_1000136047_out.jpg', false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<menu>', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762766871835_1000136050_out.jpg', false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 2 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 2 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Struktur dasar HTML yang benar adalah...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<body> <html> <head> </head> </html> </body>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<head> <html> <title> </title> <body> </body>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<html> <title> <head> </head> <body> </body> </html>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<html> <head> <title> </title> </head> <body> </body> </html>', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 2 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 2 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Di mana <title> ditulis dalam dokumen HTML?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Di luar <html>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Di dalam <footer>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Di dalam <body>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Di dalam <head>', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 3 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 3 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Manakah tag HTML yang digunakan untuk membuat tautan?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<link>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<href>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<a>', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<nav>', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 3 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 3 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', E'<img src="foto.jpg" alt="Deskripsi Gambar">\r\n\nPada kode di atas, manakah yang merupakan tag dan atribut?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'img dan alt adalah tag, src adalah atribut', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'img adalah atribut, src adalah tag', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'img adalah tag, src dan alt adalah atribut', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'src adalah tag, img dan alt atribut', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 4 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 4 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa perbedaan utama antara tag <th> dan <td>?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<th> untuk header kolom dan <td> untuk membuat garis', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<th> untuk data dan <td> untuk judul', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<th> untuk membuat garis baru dan <td> untuk membuat kolom', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<th> untuk header kolom dan <td> untuk isi sel data', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 4 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 4 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa tag HTML yang digunakan untuk membuat daftar tidak berurutan (bullet)?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<dl>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<ul>', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<ol>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<li>', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 5 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 5 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa fungsi tag <input type=”text”>', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menampilkan tombol submit', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menampilkan teks biasa', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Membuat kolom untuk mengetik', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mengirim data ke server', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 5 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 5 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Atribut apa yang digunakan untuk menentukan ke mana data dikirim saat formulir disubmit?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'method', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'target', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'action', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'value', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 6 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 6 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Manakah tag yang merupakan elemen semantik HTML5?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<div>, <span>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<header>, <article>', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<font>, <center>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<b>, <i>', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 6 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 6 di Materi 1 - HTML tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Mengapa penting memisahkan HTML dan CSS dalam pengembangan web?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Agar web bisa diakses offline', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Agar tampilan tidak berubah di semua perangkat', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Agar javaScript tidak perlu digunakan', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Agar kode lebih rapi, mudah dipelihara dan efisien', NULL, true);

  -- ==========================================================================
  -- Materi 2 - CSS (20 Soal, 80 Opsi)
  -- ==========================================================================
  v_mat_id := 'd49962bf-315e-4b13-85dc-05eadeb8ca3e'::uuid;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', E'Bagian dari box model yang berfungsi menciptakan ruang antara elemen dengan\relemen lain adalah...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Content', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Padding', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Margin', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Border', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Apa fungsi utama dari CSS?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menentukan tampilan dan gaya halaman', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mengatur logika program', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menentukan struktur halaman', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menghubungkan ke database', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Perbedaan antara em dan rem dalam unit font adalah...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'rem berdasarkan ukuran font parent, em berdasarkan root', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'em selalu sama dengan px', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'em berdasarkan parent, rem berdasarkan root element', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'em hanya digunakan untuk margin', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Flexbox paling cocok digunakan untuk...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Layout kolom dan baris kompleks', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Membuat animasi', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Layout satu dimensi (row/column)', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Membuat grid dua dimensi', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perintah untuk membuat teks menjadi rata tengah adalah...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'font-align: center;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'align: center;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'text-align: center;', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'text-style: center;', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Manakah sintaks CSS yang benar untuk memilih semua elemen dengan class "menu"?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '.menu', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'menu()', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '#menu', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '*menu', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', E'Perintah media query yang digunakan untuk menerapkan gaya ketika lebar layar\rminimal 768px adalah...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '@media all (min-width: 768px)', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '@media screen and (max-width: 768px)', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '@media screen and (min-width: 768px)', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '@media (width: 768px)', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', E'Jika Anda ingin menetapkan padding sebesar 10px di semua sisi, maka sintaks CSS\r\nyang benar adalah...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'border: 10px;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'padding: 10px 0 10px 0;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'padding: 10px;', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'margin: 10px;', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Nilai dari properti flex-grow digunakan untuk...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menentukan urutan elemen', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyusutkan ukuran elemen', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyembunyikan elemen', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menentukan seberapa besar elemen dapat tumbuh', NULL, true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Warna RGB rgb(255, 0, 0) menghasilkan warna...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Merah', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Biru', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Hitam', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Hijau', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 2 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 2 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', E'Manakah dari berikut ini yang merupakan sintaks CSS yang benar untuk mengubah\r\nwarna teks paragraf menjadi merah?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'p { color: red; }', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<p style="text:red;">', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<style p>red</style>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'color = red(p);', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 2 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 2 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa keuntungan utama menggunakan file CSS eksternal dibandingkan inline CSS?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Lebih cepat diproses browser', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Bisa digunakan tanpa HTML', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Lebih mudah dihapus', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mudah digunakan di banyak halaman HTML', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 3 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 3 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Manakah yang merupakan selektor ID dalam CSS?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '.judul', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '@judul', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'judul', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '#judul', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 3 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 3 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Properti apa yang digunakan untuk membuat teks menjadi tebal?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'font-style', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'text-align', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'font-weight', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'text-decoration', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 4 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 4 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', E'Properti CSS apa yang digunakan untuk membuat elemen berada di tengah secara\rhorizontal?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'text-align: center;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'margin: auto;', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'position: middle;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'align: center;', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 4 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 4 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Dalam CSS box model, urutan dari dalam ke luar adalah...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Content → Padding → Border → Margin', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Padding → Margin → Content → Border', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Border → Content → Margin → Padding', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Margin → Border → Padding → Content', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 5 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 5 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', E'Properti CSS apa yang digunakan untuk membuat elemen anak berbaris horizontal\rdalam Flexbox?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'position: relative;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'display: flex;', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'flex-direction: column;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'display: block;', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 5 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 5 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', E'Untuk memusatkan item secara horizontal dalam Flexbox, properti yang digunakan\radalah...', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'flex-wrap: wrap;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'justify-content: center;', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'align-items: center;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'margin: auto;', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 6 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 6 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', E'Tag HTML apa yang digunakan untuk mendukung desain responsif di perangkat\r\nseluler?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<meta name="viewport">', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<responsive>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<meta responsive>', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '<viewport>', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 6 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 6 di Materi 2 - CSS tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Manakah unit ukuran berikut yang tergantung pada ukuran layar (viewport)?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'px', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'vw', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'em', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'pt', NULL, false);

  -- ==========================================================================
  -- Materi 3 - JavaScript (20 Soal, 80 Opsi)
  -- ==========================================================================
  v_mat_id := '67a026b4-27f4-45e7-b628-7169b1f174b4'::uuid;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Kapan struktur perulangan do...while lebih cocok digunakan daripada while biasa?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Saat kita ingin menjalankan kode minimal sekali', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Saat kita ingin mengecek kondisi terlebih dahulu', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Saat kita ingin menghentikan perulangan tanpa kondisi', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Saat kita ingin perulangan tidak terjadi sama sekali', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Bagaimana cara mengakses elemen ketiga dalam array let angka = [5, 10, 15, 20]; ?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'angka[2]', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'angka[1]', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'angka.3', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'angka[3]', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Di antara pilihan berikut, manakah contoh penulisan array yang valid di JavaScript?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'let data = {1, 2, 3};', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'let data = "1", "2", "3";', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'let data = [1, 2, 3];', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'let data = (1, 2, 3);', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', E'Perhatikan potongan kode berikut:\n\nlet x = 10;\r\nx += 5;\r\nconsole.log(x);\r\n\nBerapa output yang ditampilkan?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '15', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '10', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '105', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '5', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', E'Perhatikan kode berikut:\r\n\nlet hasil = 10 % 4;\r\nconsole.log(hasil);\r\n\nNilai hasil adalah:', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '0', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '6', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '2', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '1', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', E'Apa hasil dari kode berikut?\n\nlet x;\r\nconsole.log(x);', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'undefined', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '0', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'null', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Error', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Siapakah pencipta JavaScript dan dalam berapa hari versi pertamanya dibuat?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Brendan Eich (10 hari)', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Douglas Crockford (30 hari)', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Tim Berners-Lee (7 hari)', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mark Zuckerberg (14 hari)', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', E'Berapa kali perulangan terjadi dari kode ini?\r\n\nlet i = 3;\r\nwhile (i < 5) {\r\nconsole.log(i);\r\ni++;\r\n}', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '1', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '2', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '5', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '3', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Apa fungsi utama dari JavaScript dalam pengembangan web?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Memberikan interaktivitas pada halaman', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyimpan data pengguna', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menentukan struktur halaman', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mengatur tampilan visual halaman', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Apa kelebihan utama penggunaan const dibanding var dalam deklarasi variabel?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'const tidak bisa di-reassign sehingga lebih aman', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'const membuat variabel dapat diubah', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'const lebih pendek daripada var', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'const berlaku global', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 2 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 2 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', E'Manakah baris kode JavaScript berikut yang akan menampilkan kotak pesan pop-up di\rbrowser dengan tulisan "Halo Dunia"?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'console.log("Halo Dunia");', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'message("Halo Dunia");', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'print("Halo Dunia");', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'alert("Halo Dunia");', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 2 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 2 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa peran utama JavaScript dalam pengembangan web?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Memberikan interaktivitas pada halaman web', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mengatur tampilan visual halaman web', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyusun struktur halaman web', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mengatur koneksi ke database secara langsung', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 3 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 3 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa hasil dari kode di atas?', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762912654847_1000252416_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'false dan false', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'false dan true', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'true dan false', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'true dan true', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 3 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 3 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa tipe data dari nilai false dalam JavaScript?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'String', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Null', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Number', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Boolean', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 4 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 4 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', E'Loop manakah yang selalu mengeksekusi blok kode setidaknya satu kali, bahkan jika kondisi\rawal bernilai false?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'while', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'for', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Semua jawaban benar', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'do...while', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 4 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 4 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa output dari potongan kode JavaScript di atas?', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762912852708_1000252419_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Nilai Anda: B', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Nilai Anda: A', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Nilai Anda: C', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Nilai Anda: D', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 5 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 5 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa hasil dari program berikut?', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762913124091_1000252422_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'undefined', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mangga', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Jeruk', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Apel', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 5 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 5 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Manakah dari pernyataan berikut yang benar mengenai array di JavaScript?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Metode .pop() menghapus elemen terakhir dari array', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Properti .length menunjukkan jumlah indeks maksimum', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Metode .push() menambahkan elemen di awal array', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Index array dimulai dari 1', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 6 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 6 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa hasil dari kode berikut ini?', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762913248754_1000252425_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Tidak terjadi perubahan pada halaman', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Muncul error karena elemen tidak ditemukan', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Paragraf akan menampilkan "Halo Dunia"', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Paragraf akan menampilkan "Halo JavaScript!"', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 6 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 6 di Materi 3 - JavaScript tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa yang dimaksud dengan Document Object Model (DOM) dalam JavaScript?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Struktur data array dari JavaScript', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Bahasa pemrograman berbasis objek', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Fungsi bawaan JavaScript untuk membuat tampilan web', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Representasi objek dari halaman HTML yang dimuat oleh browser', NULL, true);

  -- ==========================================================================
  -- Materi 1 - C++ (20 Soal, 80 Opsi)
  -- ==========================================================================
  v_mat_id := 'c03e6b3e-9b14-46db-9a08-8c147bf89830'::uuid;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Fungsi void tampil() tidak mengembalikan nilai karena', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Memiliki kesalahan sintaks', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Tidak menggunakan parameter', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menggunakan void sebagai tipe kembalian', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Fungsi belum selesai dibuat', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Berikut yang merupakan parameter fungsi adalah', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'return', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'int angka', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'std::cout', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'main', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Apa yang akan terjadi jika return 0; dihilangkan dari main()', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Program tetap bisa berjalan', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Komputer crash', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Tidak bisa dikompilasi', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Program tidak jalan', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Apa output dari program berikut', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762914552784_1000252441_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Error', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Salah', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Benar', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Tidak ada output', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Manakah berikut ini merupakan fungsi utama dalam program C++', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'init()', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'start()', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'main()', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'execute()', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Manakah tipe data yang dapat menyimpan angka desimal', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'bool', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'char', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'double', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'int', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Untuk menyimpan 10 nilai ujian, kita gunakan', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '10 variabel bertipe char', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Fungsi', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Pointer', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Array', NULL, true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Manakah berikut ini merupakan cara yang benar untuk mencetak teks', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'std::output("Halo");', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'std::cout << "Halo";', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'print("Halo");', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'echo "Halo";', NULL, false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Bagian program std::cin >> nama; berfungsi untuk', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyimpan hasil perhitungan', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menghapus variabel', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mencetak nama ke layar', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Membaca input dari pengguna', NULL, true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Struktur pengulangan yang minimal dijalankan satu kali', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'do-while', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'for', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'while', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'repeat-until', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 2 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 2 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa output dari kode berikut?', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762887173700_1000332398_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Hello World!', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Halo Dunia!', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '(gambar)', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/opsi/1762887174313_1000332403_out.jpg', true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Halo Dunia', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 2 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 2 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa fungsi dari #include <iostream> dalam program C++?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyimpan variabel', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyertakan pustaka input/output standar', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mengatur struktur kontrol', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menentukan tipe data', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 3 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 3 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Manakah deklarasi variabel yang benar di C++?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'bool = true nama;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'int 2angka;', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'double nilai = 90.5;', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'char huruf = "A";', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 3 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 3 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa hasil dari ekspresi berikut', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762887515936_1000332405_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'error', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '3', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '4', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '3.5', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 4 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 4 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Fungsi utama dari switch adalah:', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyimpan data', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Membandingkan nilai bertipe string', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menghitung hasil matematika', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Memilih satu dari banyak kemungkinan nilai integer', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 4 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 4 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Pernyataan if (x == 5) akan bernilai true jika:', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'x tidak sama dengan 5', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'x lebih besar dari 5', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'x kurang dari 5', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'x sama dengan 5', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 5 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 5 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa hasil dari program berikut', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762888117525_1000332410_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '1', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'error', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '321', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '123', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 5 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 5 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Struktur for paling cocok digunakan ketika:', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Data berasal dari database', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Jumlah pengulangan tidak diketahui', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Digunakan dalam pengambilan keputusan', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Jumlah pengulangan telah diketahui', NULL, true);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 6 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 6 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa output dari fungsi berikut', 'https://kezvxliamqwfvlpuckvm.supabase.co/storage/v1/object/public/hicode_assets/soal/1762888324510_1000332412_out.jpg')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '5', NULL, true);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '3', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, '2', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'error', NULL, false);
  SELECT id INTO v_ch_id FROM public.hicode_chapters WHERE material_id = v_mat_id AND "order" = 6 LIMIT 1;
  IF v_ch_id IS NULL THEN RAISE EXCEPTION 'Chapter order 6 di Materi 1 - C++ tidak ditemukan.'; END IF;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa keuntungan menggunakan fungsi dalam program?', NULL)
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Membuat program lebih lambat', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyulitkan debugging', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Mengurangi jumlah komentar', NULL, false);
  INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct) VALUES (v_q_id, 'Menyusun kode lebih modular dan mudah dibaca', NULL, true);

  -- 3. Salin ulang 5 soal masing-masing dari HTML, CSS, & JavaScript ke OVERALL_EXAM Web Dev
  --    (lengkap dengan image_url soal & opsi)
  IF v_web_cat_id IS NOT NULL THEN
    -- Bersihkan sisa duplikat/soal V1 rusak yang tidak sengaja tersisa (jika ada)
    DELETE FROM public.hicode_options
    WHERE question_id IN (
      SELECT q.id FROM public.hicode_questions q
      LEFT JOIN public.hicode_options o ON o.question_id = q.id
      WHERE q.question_type = 'OVERALL_EXAM' AND q.related_id = v_web_cat_id
      GROUP BY q.id HAVING COUNT(o.id) < 4
    );
    DELETE FROM public.hicode_questions q
    WHERE q.question_type = 'OVERALL_EXAM' AND q.related_id = v_web_cat_id
      AND (SELECT COUNT(*) FROM public.hicode_options o WHERE o.question_id = q.id) < 4;

    FOREACH v_v1_mat_title IN ARRAY ARRAY['Materi 1 - HTML', 'Materi 2 - CSS', 'Materi 3 - JavaScript'] LOOP
      SELECT id INTO v_mat_id FROM public.hicode_materials
      WHERE category_id = v_web_cat_id AND title = v_v1_mat_title LIMIT 1;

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
          IF NOT EXISTS (
            SELECT 1 FROM public.hicode_questions ex
            WHERE ex.question_type = 'OVERALL_EXAM'
              AND ex.related_id = v_web_cat_id
              AND ex.question_text = v_src_q.question_text
          ) THEN
            INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text, image_url)
            VALUES (v_web_cat_id, 'OVERALL_EXAM', COALESCE(v_src_q.difficulty, 'Menengah'), v_src_q.question_text, v_src_q.image_url)
            RETURNING id INTO v_q_id;

            INSERT INTO public.hicode_options (question_id, option_text, image_url, is_correct)
            SELECT v_q_id, o.option_text, o.image_url, o.is_correct
            FROM public.hicode_options o
            WHERE o.question_id = v_src_q.id;
          END IF;
        END LOOP;
      END IF;
    END LOOP;
  END IF;
END $$;

COMMIT;

-- ============================================================================
-- VERIFIKASI: 4 Materi V1 + Ujian Akhir Bidang Web Development
-- ============================================================================
SELECT
  bagian,
  COUNT(*) AS total_soal,
  COUNT(*) FILTER (WHERE opt_cnt = 4 AND benar_cnt = 1) AS soal_lengkap,
  COUNT(*) FILTER (WHERE opt_cnt < 4 OR benar_cnt <> 1) AS soal_bermasalah
FROM (
  SELECT
    CASE
      WHEN q.question_type = 'OVERALL_EXAM' THEN 'Ujian Akhir: Web Development'
      ELSE m.title
    END AS bagian,
    (SELECT COUNT(*)::int FROM public.hicode_options o WHERE o.question_id = q.id) AS opt_cnt,
    (SELECT COUNT(*)::int FROM public.hicode_options o WHERE o.question_id = q.id AND o.is_correct = true) AS benar_cnt
  FROM public.hicode_questions q
  LEFT JOIN public.hicode_chapters ch ON q.question_type = 'QUIZ' AND ch.id = q.related_id
  LEFT JOIN public.hicode_materials m ON m.id = CASE
    WHEN q.question_type = 'QUIZ' THEN ch.material_id
    WHEN q.question_type = 'FINAL_PRACTICE' THEN q.related_id
  END
  WHERE m.id IN (
          '1c298e83-290d-4760-a355-36a0a8c3fbcb',
          'd49962bf-315e-4b13-85dc-05eadeb8ca3e',
          '67a026b4-27f4-45e7-b628-7169b1f174b4',
          'c03e6b3e-9b14-46db-9a08-8c147bf89830')
     OR (q.question_type = 'OVERALL_EXAM' AND q.related_id = (
          SELECT id FROM public.hicode_categories WHERE name = 'Web Development' LIMIT 1))
) t
GROUP BY bagian
ORDER BY bagian;
