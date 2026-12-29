-- ============================================================================
-- HICODE V2 SEED: KELAS DATA SCIENCE
-- Mengisi 6 Materi Data Science (Python Dasar 6 chapter + NumPy, Pandas, Data Visualization, Statistik Dasar, ML Dasar)
-- beserta seluruh soal QUIZ chapter dan soal FINAL_PRACTICE (pilihan ganda dari Modul Data Science).
-- AMAN: Hanya menyentuh kategori Data Science; tidak mengubah bidang lain maupun data user.
-- IDEMPOTENT: Aman dijalankan ulang di Supabase DEV maupun PROD.
-- ============================================================================

BEGIN;

DO $$
DECLARE
  v_cat_id uuid;
  v_mat_id uuid;
  v_ch_id uuid;
  v_q_id uuid;
BEGIN
  SELECT id INTO v_cat_id
  FROM public.hicode_categories
  WHERE name = 'Data Science'
  LIMIT 1;

  IF v_cat_id IS NULL THEN
    RAISE EXCEPTION 'Kategori Data Science tidak ditemukan. Jalankan schema_hicode_v2.sql terlebih dahulu.';
  END IF;

  -- ==========================================================================
  -- Materi 1 - Python Dasar
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 1 - Python Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 1 - Python Dasar tidak ditemukan.';
  END IF;

  -- Bersihkan data seed lama khusus materi ini agar idempotent
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE (q.question_type = 'FINAL_PRACTICE' AND q.related_id = v_mat_id)
       OR (q.question_type = 'QUIZ' AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id))
  );
  DELETE FROM public.hicode_questions
  WHERE (question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id)
     OR (question_type = 'QUIZ' AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id));
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 0: Halo, Data Science dan Python (334 kata, ~3 menit, quiz=3)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 0: Halo, Data Science dan Python', '[{"insert": "Chapter 0: Halo, Data Science dan Python"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "HICODE, Kelas Data Science, Materi Python Dasar"}, {"insert": "\n"}, {"insert": "Halo! Selamat datang di kelas Data Science. Sebelum kita pusing mikirin kode, mari kita bedah dulu apa itu data. Di akhir chapter ini, kamu paham apa itu data, apa itu Data Science, dan kenapa Python jadi teman belajarnya."}, {"insert": "\n"}, {"insert": "0.1 Konsep: Apa Sih Itu Data?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Data adalah sekumpulan fakta atau catatan dari sebuah kejadian. Coba ingat tiap kali kamu jajan Mie Hompimpa atau Udang Rambutan di Mie Gacoan. Saat kamu pesan di kasir, sistem mencatat banyak hal."}, {"insert": "\n"}, {"insert": "Menu apa saja yang dibeli"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Jam berapa transaksinya terjadi"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bayarnya pakai cash, QRIS, atau DANA"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Semua catatan itulah yang disebut data. Catatan dari ribuan pelanggan yang menggunung ini belum ada artinya kalau cuma didiamkan di database."}, {"insert": "\n"}, {"insert": "0.2 Lalu, Apa Itu Data Science?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Kalau data adalah bahan mentah, Data Science adalah ilmu untuk mengolahnya jadi informasi berguna (insight). Misalnya komputer menemukan pola bahwa setiap Sabtu sore stok Udang Keju habis lebih cepat dan kebanyakan pembelinya mahasiswa. Pemilik restoran jadi tahu harus menambah stok di akhir pekan."}, {"insert": "\n"}, {"insert": "Untuk melakukan itu, seorang Data Scientist menggabungkan tiga kemampuan."}, {"insert": "\n"}, {"insert": "Pemrograman"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Matematika dan statistik"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Pemahaman bisnis"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "0.3 Persiapan Lingkungan Kerja"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Alat masak utama kita adalah Python. Cara paling gampang untuk mulai adalah membuka Google Colab di browser, cukup pakai akun Google tanpa instal apa pun."}, {"insert": "\n"}, {"insert": "0.4 Contoh Ilustrasi"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Catatan kasir  >  Diolah  >  Ketemu pola  >  Ambil keputusan"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Gambar di atas dibaca dari kiri ke kanan. Kasir mencatat transaksi, misalnya siapa beli seblak dan jam berapa. Catatan itu lalu diolah dan dirapikan. Dari situ ketemu pola, contohnya seblak paling laris saat sore. Terakhir pemilik warung mengambil keputusan, yaitu menyiapkan bahan lebih banyak sebelum sore."}, {"insert": "\n"}, {"insert": "0.5 Jebakan Umum"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Mengira data itu cuma angka. Nama menu dan cara bayar juga data."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Mengira punya banyak data sudah cukup. Data baru berguna kalau diolah."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "0.6 Latihan Mandiri"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Ambil struk belanja terakhirmu dan temukan tiga data di dalamnya"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bayangkan satu keputusan yang bisa diambil toko dari data itu"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Buka Google Colab dan buat notebook baru"}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Minimarket mencatat penjualan sabun cuci selalu naik di akhir bulan. Penemuan pola ini disebut apa?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Insight hasil pengolahan data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error pada komputer kasir', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pencurian data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Kerusakan memori RAM', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa fungsi utama Data Science?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus semua file di database', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah data mentah jadi informasi untuk mengambil keputusan', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat desain logo website', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Merakit komponen komputer', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Kalau Data Science diibaratkan memasak, data berperan sebagai')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pelanggan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Meja makan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Piring', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bahan baku', true);

  -- Order 2: Chapter 1: Pengenalan Python dan Environment (272 kata, ~3 menit, quiz=3)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Pengenalan Python dan Environment', '[{"insert": "Chapter 1: Pengenalan Python dan Environment"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "HICODE, Kelas Data Science, Materi Python Dasar"}, {"insert": "\n"}, {"insert": "Kalau Data Science itu ibarat memasak, sekarang waktunya kenalan dengan alat masak utamanya. Di akhir chapter ini, kamu bisa menjalankan program Python pertamamu."}, {"insert": "\n"}, {"insert": "1.1 Konsep: Kenapa Harus Python?"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Python adalah bahasa pemrograman tingkat tinggi bertipe interpreted (kode dijalankan baris demi baris tanpa perlu dikompilasi dulu) yang paling populer di dunia Data Science karena sangat manusiawi. Sintaksnya atau aturan penulisannya gampang dibaca, mirip bahasa Inggris sehari-hari. Di bahasa lain kamu mungkin butuh 5 baris cuma buat menampilkan teks, di Python cukup 1 baris."}, {"insert": "\n"}, {"insert": "1.2 Perintah Pertama: print()"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Kalau mau menyuruh Python menampilkan sesuatu ke layar, gunakan "}, {"insert": "print()"}, {"insert": ". Ibaratnya kamu bilang, \"Tolong sebutkan kata ini di hadapanku!\""}, {"insert": "\n"}, {"insert": "Baris yang diawali tanda "}, {"insert": "#"}, {"insert": " adalah komentar. Python akan melewatinya, jadi bisa kamu pakai untuk mencatat."}, {"insert": "\n"}, {"insert": "1.3 Persiapan Lingkungan Kerja"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Environment adalah tempatmu menulis dan menjalankan kode. Pilih salah satu."}, {"insert": "\n"}, {"insert": "Google Colab atau Jupyter, cocok untuk belajar data"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "VS Code atau PyCharm kalau mau di laptop sendiri"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kalau Python terpasang di laptop, cek versinya di terminal."}, {"insert": "\n"}, {"insert": "python --version"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "1.4 Contoh Ilustrasi"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "# program pertamaku"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(\"Halo, anak UNSIKA!\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Kalau dijalankan, layar akan menampilkan "}, {"insert": "Halo, anak UNSIKA!"}, {"insert": ". Simpel banget, kan? Nggak perlu titik koma di akhir baris kayak di C++."}, {"insert": "\n"}, {"insert": "Baris pertama diawali "}, {"insert": "#"}, {"insert": ", jadi itu cuma catatan buat kamu dan tidak dijalankan. Baris kedua yang benar-benar bekerja. "}, {"insert": "print"}, {"insert": " adalah perintahnya, lalu teks di dalam tanda kutip adalah isi yang ditampilkan. Tanda kutipnya sendiri tidak ikut muncul di layar."}, {"insert": "\n"}, {"insert": "1.5 Jebakan Umum"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Menulis "}, {"insert": "Print"}, {"insert": " dengan huruf P besar. Python membedakan huruf besar dan kecil."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Lupa tanda kutip di sekitar teks."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Lupa menutup kurung."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "1.6 Latihan Mandiri"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Tampilkan namamu"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Tampilkan jurusanmu di baris kedua"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Tambahkan satu komentar di atas kodemu"}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 2, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kode mana yang akan berjalan tanpa error?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Print("Halo")', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'print("Halo")', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'print(Halo dunia)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'PRINT("Halo")', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Perintah untuk menampilkan tulisan Selamat Datang adalah')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'show("Selamat Datang")', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'display_text("Selamat Datang")', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'print("Selamat Datang")', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'echo("Selamat Datang")', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa fungsi tanda # di Python?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menandai komentar yang tidak dijalankan', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menampilkan teks', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus baris di atasnya', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengalikan angka', false);

  -- Order 3: Chapter 2: Variabel, Tipe Data, dan Operator (381 kata, ~3 menit, quiz=3)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 2: Variabel, Tipe Data, dan Operator', '[{"insert": "Chapter 2: Variabel, Tipe Data, dan Operator"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "HICODE, Kelas Data Science, Materi Python Dasar"}, {"insert": "\n"}, {"insert": "Di Data Science kita berurusan dengan banyak data, dan semuanya harus disimpan. Di akhir chapter ini, kamu bisa membuat variabel, mengenali tipe data, dan berhitung dengan Python."}, {"insert": "\n"}, {"insert": "2.1 Konsep: Variabel si Kotak Penyimpanan"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Bayangkan variabel seperti kardus kosong yang kamu tempeli stiker nama. Ke dalam kardus itu kamu bisa memasukkan barang."}, {"insert": "\n"}, {"insert": "kampus = \"UNSIKA\""}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "tahun = 2026"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Ada kardus bernama "}, {"insert": "kampus"}, {"insert": " berisi tulisan UNSIKA dan kardus bernama "}, {"insert": "tahun"}, {"insert": " berisi angka 2026."}, {"insert": "\n"}, {"insert": "2.2 Tipe Data Dasar"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Kalau variabel itu kardusnya, tipe data adalah jenis barang di dalamnya."}, {"insert": "\n"}, {"insert": "String", "attributes": {"bold": true}}, {"insert": " untuk teks dan wajib diapit kutip, contohnya "}, {"insert": "nama = \"Budi\""}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Integer", "attributes": {"bold": true}}, {"insert": " untuk angka bulat, contohnya "}, {"insert": "umur = 20"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Float", "attributes": {"bold": true}}, {"insert": " untuk angka desimal yang ditulis pakai titik, contohnya "}, {"insert": "ipk = 3.85"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Boolean", "attributes": {"bold": true}}, {"insert": " hanya berisi "}, {"insert": "True"}, {"insert": " atau "}, {"insert": "False"}, {"insert": " dengan huruf depan kapital, contohnya "}, {"insert": "mahasiswa_aktif = True"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Operator dipakai untuk mengolah nilai."}, {"insert": "\n"}, {"insert": "Operator | Arti | Contoh | Hasil", "attributes": {"bold": true}}, {"insert": "\n"}, {"insert": "+ | tambah | 7 + 2 | 9"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "- | kurang | 7 - 2 | 5"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "* | kali | 7 * 2 | 14"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "/ | bagi | 7 / 2 | 3.5"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "// | bagi bulat | 7 // 2 | 3"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "% | sisa bagi | 7 % 2 | 1"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "** | pangkat | 7 ** 2 | 49"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Ada juga operator pembanding seperti "}, {"insert": "=="}, {"insert": ", "}, {"insert": "!="}, {"insert": ", "}, {"insert": ">"}, {"insert": ", dan "}, {"insert": "<"}, {"insert": " yang hasilnya True atau False."}, {"insert": "\n"}, {"insert": "2.3 Persiapan Lingkungan Kerja"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buka notebook baru di Google Colab dan beri nama "}, {"insert": "latihan-variabel"}, {"insert": "."}, {"insert": "\n"}, {"insert": "2.4 Contoh Ilustrasi"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "nama = \"Budi\""}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "harga_cilok = 2000"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "jumlah = 5"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "total = harga_cilok * jumlah"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(f\"{nama} harus bayar {total}\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(type(total))"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Huruf "}, {"insert": "f"}, {"insert": " di depan teks membuat variabel bisa disisipkan ke dalam kurung kurawal."}, {"insert": "\n"}, {"insert": "Ceritanya begini. Budi jajan cilok seharga 2000 sebanyak 5 porsi."}, {"insert": "\n"}, {"insert": "Tiga baris pertama menyimpan nama, harga, dan jumlah ke dalam variabel."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Baris "}, {"insert": "total"}, {"insert": " mengalikan harga dengan jumlah, hasilnya 10000."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "print"}, {"insert": " pertama menampilkan "}, {"insert": "Budi harus bayar 10000"}, {"insert": "."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "type(total)"}, {"insert": " mengecek jenis datanya. Hasilnya "}, {"insert": "int"}, {"insert": " karena totalnya angka bulat."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2.5 Jebakan Umum"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Menulis "}, {"insert": "ipk = 3,85"}, {"insert": " pakai koma. Python akan menganggapnya dua angka."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Tertukar antara "}, {"insert": "="}, {"insert": " untuk mengisi nilai dan "}, {"insert": "=="}, {"insert": " untuk membandingkan."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Menulis "}, {"insert": "true"}, {"insert": " dengan huruf kecil."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2.6 Latihan Mandiri"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buat variabel nama, umur, dan IPK"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Tampilkan semuanya dalam satu kalimat"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Hitung kembalian jajan dari uang Rp20.000"}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 3, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kamu ingin menyimpan status apakah mahasiswa sudah bayar UKT. Tipe data apa yang paling pas?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Boolean', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Float', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'String panjang', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Complex number', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Penulisan String yang benar adalah')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'kampus = UNSIKA', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'kampus = "UNSIKA"', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'kampus = (UNSIKA)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'kampus == UNSIKA', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Nilai 3.8 termasuk tipe data')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Boolean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'String', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Integer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Float', true);

  -- Order 4: Chapter 3: Percabangan dan Perulangan (283 kata, ~3 menit, quiz=3)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 3: Percabangan dan Perulangan', '[{"insert": "Chapter 3: Percabangan dan Perulangan"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "HICODE, Kelas Data Science, Materi Python Dasar"}, {"insert": "\n"}, {"insert": "Saatnya bikin program yang bisa mikir sedikit. Di akhir chapter ini, kamu bisa menyuruh Python memilih dan mengulang pekerjaan."}, {"insert": "\n"}, {"insert": "3.1 Konsep: Memilih dan Mengulang"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Percabangan", "attributes": {"bold": true}}, {"insert": " itu seperti memilih jajan. Kalau uangmu cukup, beli ayam geprek. Kalau tidak, beli cilok saja."}, {"insert": "\n"}, {"insert": "Perulangan", "attributes": {"bold": true}}, {"insert": " itu seperti dosen yang mengabsen. Caranya sama, diulang untuk setiap nama."}, {"insert": "\n"}, {"insert": "3.2 Bagian Penting"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "if"}, {"insert": ", "}, {"insert": "elif"}, {"insert": ", dan "}, {"insert": "else"}, {"insert": " untuk memilih."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "for"}, {"insert": " untuk mengulang sebanyak jumlah tertentu atau untuk setiap isi data."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "while"}, {"insert": " untuk mengulang selama kondisinya masih True."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "range(5)"}, {"insert": " menghasilkan angka 0 sampai 4."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Indentasi atau spasi di awal baris menandai isi blok kode, jadi wajib rapi."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "3.3 Persiapan Lingkungan Kerja"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buat notebook baru bernama "}, {"insert": "latihan-logika"}, {"insert": " di Google Colab."}, {"insert": "\n"}, {"insert": "3.4 Contoh Ilustrasi"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "nilai = 80"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "if nilai >= 75:"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    print(\"Lulus\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "elif nilai >= 60:"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    print(\"Remedial\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "else:"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    print(\"Mengulang\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "for i in range(3):"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    print(\"Absen ke\", i + 1)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "stok = 3"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "while stok > 0:"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    print(\"Jual satu, sisa\", stok - 1)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    stok = stok - 1"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Kode di atas punya tiga bagian."}, {"insert": "\n"}, {"insert": "Bagian "}, {"insert": "if"}, {"insert": " mengecek nilai dari atas ke bawah. Karena 80 sudah memenuhi syarat pertama, yang muncul "}, {"insert": "Lulus"}, {"insert": " dan syarat lainnya dilewati."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bagian "}, {"insert": "for"}, {"insert": " berjalan tiga kali. Angka "}, {"insert": "i"}, {"insert": " mulai dari 0, makanya ditambah 1 supaya absennya mulai dari 1."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bagian "}, {"insert": "while"}, {"insert": " terus menjual selama stok masih ada. Stok berkurang satu tiap putaran dan berhenti saat sudah 0."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "3.5 Jebakan Umum"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Lupa titik dua di akhir baris "}, {"insert": "if"}, {"insert": ", "}, {"insert": "for"}, {"insert": ", atau "}, {"insert": "while"}, {"insert": "."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Indentasi berantakan sehingga muncul error."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kondisi "}, {"insert": "while"}, {"insert": " tidak pernah berubah sehingga berulang tanpa henti."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "3.6 Latihan Mandiri"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buat program penentu diskon untuk belanja di atas Rp50.000"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Cetak angka 1 sampai 10 dengan "}, {"insert": "for"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Buat hitung mundur dari 5 dengan "}, {"insert": "while"}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 4, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kamu ingin mencetak nama 40 mahasiswa dari sebuah daftar. Apa yang paling pas?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menulis print 40 kali', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memakai for', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memakai if saja', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus seluruh daftar', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'range(5) menghasilkan angka')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '0 sampai 5', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1 sampai 5', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '0 sampai 4', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1 sampai 4', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Mengapa indentasi penting di Python?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena menentukan blok kode', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena membuat program memakai internet', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena mengubah warna teks', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena menghemat baterai', false);

  -- Order 5: Chapter 4: Function dan Collection (List, Tuple, Dictionary) (258 kata, ~3 menit, quiz=3)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 4: Function dan Collection (List, Tuple, Dictionary)', '[{"insert": "Chapter 4: Function dan Collection (List, Tuple, Dictionary)"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "HICODE, Kelas Data Science, Materi Python Dasar"}, {"insert": "\n"}, {"insert": "Di chapter ini kamu akan belajar menyimpan banyak data sekaligus dan membungkus kode supaya bisa dipakai berulang. Di akhir chapter, kamu siap menyambut tabel data di materi Pandas nanti."}, {"insert": "\n"}, {"insert": "4.1 Konsep: Resep dan Laci"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Function", "attributes": {"bold": true}}, {"insert": " itu seperti resep. Ditulis sekali, lalu bisa dimasak berkali-kali."}, {"insert": "\n"}, {"insert": "Collection", "attributes": {"bold": true}}, {"insert": " itu seperti laci yang bisa menampung banyak barang sekaligus."}, {"insert": "\n"}, {"insert": "4.2 Bagian Penting"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "List", "attributes": {"bold": true}}, {"insert": " ditulis dengan "}, {"insert": "[ ]"}, {"insert": " dan isinya bisa diubah. Nomor urutnya mulai dari 0."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Tuple", "attributes": {"bold": true}}, {"insert": " ditulis dengan "}, {"insert": "( )"}, {"insert": " dan isinya tidak bisa diubah."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Dictionary", "attributes": {"bold": true}}, {"insert": " ditulis dengan "}, {"insert": "{ }"}, {"insert": " berisi pasangan nama dan nilai, ibarat laci berlabel."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "append()"}, {"insert": " menambah isi list dan "}, {"insert": "len()"}, {"insert": " menghitung jumlah isi."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "def"}, {"insert": " untuk membuat function dan "}, {"insert": "return"}, {"insert": " untuk mengembalikan hasilnya."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "4.3 Persiapan Lingkungan Kerja"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buat notebook baru bernama "}, {"insert": "latihan-function"}, {"insert": " di Google Colab."}, {"insert": "\n"}, {"insert": "4.4 Contoh Ilustrasi"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "nilai = [80, 85, 90]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "nilai.append(75)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai[0])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(len(nilai))"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "mahasiswa = {\"nama\": \"Citra\", \"ipk\": 3.85}"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(mahasiswa[\"nama\"])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "def rata_rata(daftar):"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    return sum(daftar) / len(daftar)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(rata_rata(nilai))"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Mari baca kodenya per bagian."}, {"insert": "\n"}, {"insert": "List "}, {"insert": "nilai"}, {"insert": " awalnya berisi tiga angka, lalu "}, {"insert": "append"}, {"insert": " menambahkan 75. "}, {"insert": "nilai[0]"}, {"insert": " menampilkan 80 dan "}, {"insert": "len"}, {"insert": " menghasilkan 4."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Dictionary "}, {"insert": "mahasiswa"}, {"insert": " diambil isinya lewat label. Label "}, {"insert": "nama"}, {"insert": " menghasilkan Citra."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Function "}, {"insert": "rata_rata"}, {"insert": " menjumlahkan semua nilai lalu membaginya dengan banyaknya data. Hasilnya 82.5."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "4.5 Jebakan Umum"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Mengira isi pertama list ada di nomor 1, padahal di nomor 0."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Lupa "}, {"insert": "return"}, {"insert": " sehingga hasil function kosong."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Mencoba mengubah isi tuple."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "4.6 Latihan Mandiri"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buat list berisi lima jajanan favoritmu"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Tambahkan satu lagi lalu hitung jumlahnya"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Buat dictionary tentang dirimu"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Buat function untuk menghitung total belanja"}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 5, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kalau buah = ["apel", "jeruk", "mangga"], apa hasil buah[1]?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'apel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'jeruk', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'mangga', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error karena list tidak punya indeks', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Collection yang tidak bisa diubah setelah dibuat adalah')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tuple', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'List', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Set', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dictionary', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Apa fungsi return?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengulang program dari awal', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus variabel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menampilkan grafik', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengembalikan hasil dari function', true);

  -- Order 6: Chapter 5: File Handling dan Library Dasar (268 kata, ~3 menit, quiz=3)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 5: File Handling dan Library Dasar', '[{"insert": "Chapter 5: File Handling dan Library Dasar"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "HICODE, Kelas Data Science, Materi Python Dasar"}, {"insert": "\n"}, {"insert": "Ini chapter terakhir materi Python Dasar. Data biasanya tersimpan di file, jadi kamu perlu tahu cara membukanya. Di akhir chapter, kamu bisa menulis dan membaca file serta memanggil library."}, {"insert": "\n"}, {"insert": "5.1 Konsep: File dan Library"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Variabel itu seperti ingatan sementara. Begitu program ditutup, isinya hilang. File itu seperti buku catatan yang tetap tersimpan."}, {"insert": "\n"}, {"insert": "Library adalah kumpulan kode siap pakai. Ibarat pinjam alat masak, kamu nggak perlu bikin wajan sendiri."}, {"insert": "\n"}, {"insert": "5.2 Bagian Penting"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "open()"}, {"insert": " dipakai bersama "}, {"insert": "with"}, {"insert": " supaya file otomatis tertutup."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Mode "}, {"insert": "\"r\""}, {"insert": " untuk membaca."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Mode "}, {"insert": "\"w\""}, {"insert": " untuk menulis dan akan menimpa isi lama."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Mode "}, {"insert": "\"a\""}, {"insert": " untuk menambah di akhir file."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "import"}, {"insert": " untuk memanggil library, misalnya "}, {"insert": "math"}, {"insert": ", "}, {"insert": "random"}, {"insert": ", dan "}, {"insert": "csv"}, {"insert": "."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "pip install nama-library"}, {"insert": " di terminal untuk memasang library tambahan."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "5.3 Persiapan Lingkungan Kerja"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buat notebook baru di Google Colab. File yang dibuat di Colab bisa dilihat di ikon folder sebelah kiri dan akan hilang saat sesi berakhir."}, {"insert": "\n"}, {"insert": "5.4 Contoh Ilustrasi"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "with open(\"jajan.txt\", \"w\") as f:"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    f.write(\"Cilok\\n\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "with open(\"jajan.txt\", \"a\") as f:"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    f.write(\"Seblak\\n\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "with open(\"jajan.txt\", \"r\") as f:"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    print(f.read())"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "import random"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(random.choice([\"Cilok\", \"Seblak\", \"Mie\"]))"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Urutannya seperti mengisi buku catatan. Mode "}, {"insert": "w"}, {"insert": " membuat file baru dan menulis Cilok. Mode "}, {"insert": "a"}, {"insert": " menambahkan Seblak di bawahnya tanpa menghapus Cilok. Mode "}, {"insert": "r"}, {"insert": " membaca isinya sehingga keduanya tampil di layar. Terakhir, "}, {"insert": "random.choice"}, {"insert": " memilih satu jajanan secara acak, jadi hasilnya bisa berbeda setiap dijalankan."}, {"insert": "\n"}, {"insert": "5.5 Jebakan Umum"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Memakai mode "}, {"insert": "\"w\""}, {"insert": " padahal ingin menambah, sehingga isi lama hilang."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Salah menulis nama file."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Lupa "}, {"insert": "import"}, {"insert": " sebelum memakai library."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "5.6 Latihan Mandiri"}, {"insert": "\n", "attributes": {"header": 2}}, {"insert": "Buat file berisi tiga target belajarmu"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Tambahkan satu target lagi"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Baca dan tampilkan isinya"}, {"insert": "\n", "attributes": {"list": "bullet"}}]'::jsonb, 3, 6, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Kamu ingin menambah catatan jajan tanpa menghapus yang lama. Mode apa yang dipakai?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '"w"', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '"r"', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '"a"', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '"x"', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Mengapa memakai with saat membuka file?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supaya file jadi berwarna', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supaya file otomatis tertutup walaupun terjadi error', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supaya file terkirim ke internet', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supaya tidak perlu nama file', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Kata untuk memanggil library di Python adalah')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'call', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'include', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'open', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import', true);

  -- Latihan Soal Final (7 Soal) untuk Materi 1 - Python Dasar
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Alasan utama Python sangat populer di kalangan Data Scientist adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sintaksnya rumit dan penuh simbol.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sintaksnya manusiawi dan mudah dibaca seperti bahasa Inggris.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Wajib memakai titik koma di akhir baris.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak menggunakan variabel.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perintah dasar Python untuk menampilkan output ke layar adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'input()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'display()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'print()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'show()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Tipe data yang digunakan untuk menyimpan angka desimal (dengan tanda titik) adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Integer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Float', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'String', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Boolean', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Perhatikan kode berikut: nama = "Budi". Tipe data dari variabel nama adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Integer', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Float', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'String', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Boolean', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Nilai yang valid untuk tipe data Boolean di Python adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'true dan false', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '"True" dan "False"', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'True dan False', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '1 dan -1', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Analogi ''kardus kosong berperekat stiker nama'' dalam Python merujuk pada...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tipe Data', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variabel', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Function', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Syntax', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Manakah penulisan tipe data Integer yang benar?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'umur = "20"', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'umur = 20', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'umur = 20.0', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'umur = True', false);

  -- ==========================================================================
  -- Materi 2 - NumPy
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 2 - NumPy' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 2 - NumPy tidak ditemukan.';
  END IF;

  -- Bersihkan data seed lama khusus materi ini agar idempotent
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE (q.question_type = 'FINAL_PRACTICE' AND q.related_id = v_mat_id)
       OR (q.question_type = 'QUIZ' AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id))
  );
  DELETE FROM public.hicode_questions
  WHERE (question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id)
     OR (question_type = 'QUIZ' AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id));
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 1: Mengenal NumPy & Operasi Array (309 kata, ~3 menit, quiz=5)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Mengenal NumPy & Operasi Array', '[{"insert": "CHAPTER 2 - NUMPY"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Apa Itu NumPy?"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "NumPy", "attributes": {"bold": true}}, {"insert": " (singkatan dari "}, {"insert": "Numerical Python", "attributes": {"italic": true}}, {"insert": ") adalah "}, {"insert": "library", "attributes": {"italic": true}}, {"insert": " atau alat khusus di Python yang super jago urusan angka dan matematika."}, {"insert": "\n"}, {"insert": "Kalau diibaratkan, Python biasa itu ibarat kalkulator warung yang cuma bisa ngitung satu-satu. Nah, NumPy ini adalah "}, {"insert": "kalkulator super", "attributes": {"bold": true}}, {"insert": " yang bisa ngitung ribuan angka dalam hitungan detik!"}, {"insert": "\n"}, {"insert": "NumPy Array vs List Python Biasa"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Di Python biasa, kita bisa nyimpen banyak data di dalam satu tempat yang namanya "}, {"insert": "List", "attributes": {"bold": true}}, {"insert": " (bentuknya pakai kurung siku "}, {"insert": "[]", "attributes": {"code": true}}, {"insert": "). Tapi List biasa punya kelemahan: dia lambat kalau dipakai buat matematika."}, {"insert": "\n"}, {"insert": "Coba bayangkan kamu punya daftar harga cilok, dan kamu mau kasih diskon Rp500 ke semua harga:"}, {"insert": "\n"}, {"insert": "Kalau pakai "}, {"insert": "List Python biasa", "attributes": {"bold": true}}, {"insert": ", kamu harus ngitung satu-satu pakai "}, {"insert": "looping", "attributes": {"italic": true}}, {"insert": " (perulangan). Repot banget!"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kalau pakai "}, {"insert": "NumPy Array", "attributes": {"bold": true}}, {"insert": ", kamu tinggal kurangin aja semuanya sekaligus. Ajaib, kan?"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Intinya: "}, {"insert": "NumPy Array jauh lebih cepat, hemat memori, dan gampang banget dipakai buat operasi matematika dibandingkan List bawaan Python.", "attributes": {"bold": true}}, {"insert": "\n"}, {"insert": "Cara Pakai NumPy (Gampang Banget!)"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Karena NumPy itu \"alat tambahan\", kita harus panggil dulu alatnya sebelum dipakai. Istilah kerennya adalah "}, {"insert": "Import", "attributes": {"bold": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "Biasanya, para "}, {"insert": "programmer", "attributes": {"italic": true}}, {"insert": " sepakat ngasih nama panggilan \"np\" buat NumPy biar nggak capek ngetik panjang-panjang. Kodenya begini:"}, {"insert": "\n"}, {"insert": "import numpy as np"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "(Artinya: \"Tolong panggil alat NumPy, dan mulai sekarang panggil saja dia ''np''\")", "attributes": {"italic": true}}, {"insert": "\n"}, {"insert": "Membuat Array Pertamamu"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Setelah dipanggil, sekarang kita bikin "}, {"insert": "Array", "attributes": {"bold": true}}, {"insert": " (kumpulan angka) pakai NumPy. Cukup masukkan list angka kamu ke dalam "}, {"insert": "np.array()", "attributes": {"code": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "# Bikin array berisi nilai mahasiswa"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "nilai = np.array([80, 85, 90, 75])"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# Hasilnya: [80 85 90 75]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Keajaiban Matematika NumPy"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Nah, ini dia alasan kenapa kita cinta NumPy. Mari kita kasih nilai bonus (tambah 5 poin) ke semua nilai mahasiswa tadi:"}, {"insert": "\n"}, {"insert": "nilai_baru = nilai + 5"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(nilai_baru)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# Hasilnya langsung: [85 90 95 80]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Keren kan? Kita nggak perlu capek-capek nambahin angkanya satu per satu. Cukup tambah "}, {"insert": "+ 5", "attributes": {"code": true}}, {"insert": ", dan NumPy bakal otomatis nambahin ke "}, {"insert": "semua", "attributes": {"bold": true}}, {"insert": " angka di dalam array tersebut!"}, {"insert": "\n"}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'NumPy adalah salah satu "alat tambahan" (library) di Python. NumPy sendiri merupakan singkatan dari apa?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Number Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numerical Python', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Normal Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numeric Platform', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Kenapa para Data Scientist lebih suka menggunakan NumPy Array daripada List Python biasa saat berurusan dengan banyak angka?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena List Python tidak bisa digunakan sama sekali.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy Array otomatis mengubah angka menjadi huruf.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy Array jauh lebih cepat dan bisa melakukan operasi matematika secara langsung ke seluruh angka.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena NumPy memiliki tampilan yang lebih estetik.', false);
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
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Coba tebak hasil dari kode ini! Jika data = np.array([1, 2, 3]), lalu kita jalankan perintah data * 2, maka apa hasilnya?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[1, 2, 3, 1, 2, 3]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[2, 4, 6]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[3, 4, 5]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error, karena tidak bisa dikali.', false);

  -- Latihan Soal Final (7 Soal) untuk Materi 2 - NumPy
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Kepanjangan dari NumPy adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Number Python', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numerical Python', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Numeric Performance', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'New Universal Python', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Keunggulan utama NumPy Array dibanding List biasa di Python adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak perlu menginstal Python.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Lebih cepat, hemat memori, dan mudah untuk operasi matematika.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya bisa menyimpan data teks.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Otomatis menampilkan grafik.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Kode standar untuk mengimpor library NumPy adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import numpy as numpy', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import numpy as np', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'using numpy as np', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'include numpy as np', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Fungsi yang digunakan untuk membuat NumPy Array dari sekumpulan angka adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.create_array()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.array()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'np.make()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'numpy.list()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Hasil dari kode np.array([10, 20, 30]) * 2 adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[10, 20, 30, 10, 20, 30]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[20 40 60]', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '[10, 20, 302]', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Error', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Apa yang terjadi jika kita menambah + 5 pada sebuah NumPy Array?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Angka 5 ditambah di akhir array.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Angka 5 ditambahkan ke seluruh elemen array secara otomatis.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya elemen pertama yang bertambah.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Terjadi Error.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Tampilan khas array NumPy saat dicetak menggunakan print() adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dipisahkan tanda koma.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dipisahkan spasi tanpa tanda koma di dalam kurung siku.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Diapit kurung biasa ()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Berbentuk tabel Excel.', false);

  -- ==========================================================================
  -- Materi 3 - Pandas
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 3 - Pandas' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 3 - Pandas tidak ditemukan.';
  END IF;

  -- Bersihkan data seed lama khusus materi ini agar idempotent
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE (q.question_type = 'FINAL_PRACTICE' AND q.related_id = v_mat_id)
       OR (q.question_type = 'QUIZ' AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id))
  );
  DELETE FROM public.hicode_questions
  WHERE (question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id)
     OR (question_type = 'QUIZ' AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id));
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 1: Mengelola Data Tabel dengan Pandas (399 kata, ~3 menit, quiz=5)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Mengelola Data Tabel dengan Pandas', '[{"insert": "CHAPTER 3 - PANDAS"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Di "}, {"insert": "Chapter", "attributes": {"italic": true}}, {"insert": " 2 kita sudah belajar NumPy yang jago banget ngitung angka. Tapi masalahnya, di dunia nyata, data itu nggak cuma berisi angka doang."}, {"insert": "\n"}, {"insert": "Ada nama orang, tanggal lahir, alamat, sampai status mahasiswa. Biasanya, data-data seperti ini bentuknya adalah "}, {"insert": "tabel", "attributes": {"bold": true}}, {"insert": " (ada baris dan kolom) kayak yang sering kamu lihat di Microsoft Excel. Nah, untuk ngurusin data berbentuk tabel ini, kita kenalan dengan bintang utamanya: "}, {"insert": "Pandas", "attributes": {"bold": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "(Sstt... namanya diambil dari \"Panel Data\", bukan dari hewan panda yang suka makan bambu itu, ya!)", "attributes": {"italic": true}}, {"insert": "\n"}, {"insert": "Kenapa Pakai Pandas? Kan Udah Ada Excel?"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Betul, Excel memang jagoan. Tapi coba bayangkan kamu harus membuka file Excel yang isinya "}, {"insert": "5 juta baris", "attributes": {"bold": true}}, {"insert": " data pelanggan. Dijamin, laptop kamu bakal "}, {"insert": "not responding", "attributes": {"italic": true}}, {"insert": " atau nge- "}, {"insert": "hang", "attributes": {"italic": true}}, {"insert": "!"}, {"insert": "\n"}, {"insert": "Di sinilah "}, {"insert": "Pandas", "attributes": {"bold": true}}, {"insert": " bersinar. Pandas itu ibarat Excel versi "}, {"insert": "steroid", "attributes": {"italic": true}}, {"insert": ". Dia bisa membaca, merapikan, dan memanipulasi data jutaan baris dengan sangat cepat hanya lewat beberapa baris kode Python."}, {"insert": "\n"}, {"insert": "Cara Memanggil Pandas"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Sama seperti NumPy, Pandas adalah "}, {"insert": "library", "attributes": {"italic": true}}, {"insert": " (alat tambahan). Jadi kita harus \"panggil\" dulu sebelum dipakai. Programmer sedunia punya kesepakatan untuk memanggil Pandas dengan singkatan "}, {"insert": "\"pd\"", "attributes": {"bold": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Saat kamu pakai Pandas, kamu wajib kenal dengan dua istilah ini. "}, {"insert": "\n"}, {"insert": "Series (Satu Kolom):", "attributes": {"bold": true}}, {"insert": " Bayangkan satu kolom panjang ke bawah di Excel. Misalnya, kolom yang isinya daftar nama mahasiswa doang. Itu namanya "}, {"insert": "Series", "attributes": {"italic": true}}, {"insert": "."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "DataFrame (Tabel Utuh):", "attributes": {"bold": true}}, {"insert": " Nah, kalau "}, {"insert": "DataFrame", "attributes": {"italic": true}}, {"insert": " ini adalah tabel utuh! Ada banyak kolom dan banyak baris. Di dunia Data Science, 99% waktu kamu bakal dihabiskan untuk ngotak-ngatik "}, {"insert": "DataFrame", "attributes": {"italic": true}}, {"insert": " ini."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Yuk, Bikin Tabel Pertamamu!"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Mari kita coba bikin satu "}, {"insert": "DataFrame", "attributes": {"italic": true}}, {"insert": " (tabel) sederhana yang berisi data nilai mahasiswa Informatika. Caranya kita gabungkan konsep "}, {"insert": "Dictionary", "attributes": {"italic": true}}, {"insert": " (laci data) yang ada di Python dasar, lalu kita ubah jadi "}, {"insert": "DataFrame", "attributes": {"italic": true}}, {"insert": " pakai "}, {"insert": "pd.DataFrame()", "attributes": {"code": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 1. Kita siapkan dulu datanya"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "data_kelas = {"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    \"Nama\": [\"Andi\", \"Budi\", \"Citra\"],"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    \"Mata Kuliah\": [\"Data Science\", \"Jaringan\", \"Web\"],"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    \"Nilai\": [85, 90, 88]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "}"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 2. Kita sulap jadi DataFrame (Tabel Pandas)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df = pd.DataFrame(data_kelas)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 3. Tampilkan hasilnya"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "print(df)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Hasilnya di layar komputermu akan jadi rapi seperti ini:", "attributes": {"bold": true}}, {"insert": "\n"}, {"insert": "Plaintext"}, {"insert": "\n"}, {"insert": "   Nama   Mata Kuliah  Nilai"}, {"insert": "\n"}, {"insert": "0   Andi  Data Science     85"}, {"insert": "\n"}, {"insert": "1   Budi      Jaringan     90"}, {"insert": "\n"}, {"insert": "2  Citra           Web     88"}, {"insert": "\n"}, {"insert": "(Angka 0, 1, 2 di sebelah kiri itu namanya ", "attributes": {"italic": true}}, {"insert": "Index", "attributes": {"bold": true, "italic": true}}, {"insert": " alias nomor urut baris yang dibuat otomatis oleh Pandas).", "attributes": {"italic": true}}, {"insert": "\n"}, {"insert": "Gimana? Keren banget, kan? Nanti kalau datanya beneran (misal dari file "}, {"insert": ".csv", "attributes": {"code": true}}, {"insert": " atau Excel sungguhan), kamu cuma butuh satu baris kode buat mindahin semua isi file itu ke dalam "}, {"insert": "DataFrame", "attributes": {"italic": true}}, {"insert": "!"}, {"insert": "\n"}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Dalam dunia Data Science menggunakan Python, apa fungsi utama dari library Pandas?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk membuat tampilan website menjadi lebih estetik.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk memanipulasi dan menganalisis data yang berbentuk tabel (baris dan kolom).', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk menghitung rumus matematika rumit pada gambar 3D.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk merakit komputer server.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Singkatan atau "nama panggilan" standar yang digunakan programmer saat melakukan import library Pandas adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pnd', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pd', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as ps', false);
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
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Mengapa seorang Data Scientist lebih memilih menggunakan Pandas dibandingkan Microsoft Excel saat mengolah data perusahaan?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Excel tidak bisa diinstal di komputer keluaran terbaru.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Pandas bisa memproses data berukuran raksasa (jutaan baris) dengan cepat tanpa membuat komputer nge-hang.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Pandas memiliki tampilan warna-warni yang lebih bagus dari Excel.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Pandas tidak membutuhkan bahasa pemrograman.', false);

  -- Latihan Soal Final (7 Soal) untuk Materi 3 - Pandas
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Nama Pandas diambil dari singkatan istilah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Panduan Data Sains', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Panel Data', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Parallel Data System', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nama hewan panda', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Fungsi utama dari Pandas dalam Data Science adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengolah data berbentuk tabel (baris dan kolom).', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membuat animasi 3D.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menggantikan fungsi kartu grafis.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menjalankan perintah jaringan.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Singkatan baku saat mengimpor library Pandas adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pan', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pd', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'import pandas as pds', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'using pandas as pd', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Struktur data Pandas yang mewakili 1 kolom tunggal dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matrix', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Vector', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Struktur data Pandas berbentuk tabel utuh (banyak baris & kolom) dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Series', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Array', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'DataFrame', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Dictionary', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Angka otomatis 0, 1, 2 di sebelah kiri DataFrame dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Key', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variable', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Index', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pointer', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Mengapa Pandas lebih unggul dari Excel untuk data besar (jutaan baris)?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memiliki tombol navigasi hijau.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mampu memproses jutaan baris data dengan cepat tanpa membuat laptop hang.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak perlu mengetik kode.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Hanya bisa digunakan di handphone.', false);

  -- ==========================================================================
  -- Materi 4 - Data Visualization
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 4 - Data Visualization' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 4 - Data Visualization tidak ditemukan.';
  END IF;

  -- Bersihkan data seed lama khusus materi ini agar idempotent
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE (q.question_type = 'FINAL_PRACTICE' AND q.related_id = v_mat_id)
       OR (q.question_type = 'QUIZ' AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id))
  );
  DELETE FROM public.hicode_questions
  WHERE (question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id)
     OR (question_type = 'QUIZ' AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id));
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 1: Visualisasi Data dengan Matplotlib & Seaborn (446 kata, ~3 menit, quiz=5)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Visualisasi Data dengan Matplotlib & Seaborn', '[{"insert": "CHAPTER 4 - DATA VISUALIZATION"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Di "}, {"insert": "Chapter", "attributes": {"italic": true}}, {"insert": " 3, kita sudah berhasil menyusun data ke dalam tabel pakai Pandas. Tapi jujur deh, kalau disuruh melihat tabel berisi ribuan angka, pasti mata langsung berkunang-kunang, kan? Bos kamu atau klien perusahaan juga pasti malas kalau disodorin tabel doang."}, {"insert": "\n"}, {"insert": "Nah, manusia itu makhluk visual. Otak kita memproses gambar jauh lebih cepat daripada memproses teks atau angka. Di sinilah "}, {"insert": "Data Visualization (Visualisasi Data)", "attributes": {"bold": true}}, {"insert": " mengambil peran!"}, {"insert": "\n"}, {"insert": "Apa Itu Visualisasi Data?"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Singkatnya, visualisasi data adalah proses "}, {"insert": "mengubah data berupa angka dan teks di dalam tabel menjadi grafik atau diagram (gambar)", "attributes": {"bold": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "Tujuannya cuma satu: Biar kita (dan orang lain) bisa langsung paham apa maksud dari data tersebut hanya dalam hitungan detik. Dari gambar, kita bisa langsung tahu apakah penjualan bulan ini naik, jurusan apa yang mahasiswanya paling banyak, atau ada keanehan apa di dalam data kita."}, {"insert": "\n"}, {"insert": "Untuk menggambar grafik di Python, kita punya dua alat atau "}, {"insert": "library", "attributes": {"italic": true}}, {"insert": " favorit:"}, {"insert": "\n"}, {"insert": "Matplotlib:", "attributes": {"bold": true}}, {"insert": " Ini adalah \"kakek buyut\" alias pondasi utama untuk menggambar di Python. Ibaratnya, ini kanvas dan kuas dasarnya. Biasanya dipanggil dengan singkatan "}, {"insert": "plt", "attributes": {"bold": true, "code": true}}, {"insert": "."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Seaborn:", "attributes": {"bold": true}}, {"insert": " Kalau Matplotlib itu kuas dasar, Seaborn ini ibarat "}, {"insert": "filter", "attributes": {"italic": true}}, {"insert": " Instagram. Seaborn dibangun di atas Matplotlib, tapi bikin grafik kita otomatis jadi lebih estetik, modern, dan berwarna tanpa perlu nulis kode panjang-panjang. Biasanya dipanggil dengan singkatan "}, {"insert": "sns", "attributes": {"bold": true, "code": true}}, {"insert": "."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "3 Jenis Grafik Paling Wajib Kamu Tahu"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Nggak semua grafik cocok buat semua data. Sebagai calon "}, {"insert": "Data Scientist", "attributes": {"italic": true}}, {"insert": ", kamu harus tahu kapan pakai grafik yang mana. Ini 3 grafik yang bakal paling sering kamu pakai:"}, {"insert": "\n"}, {"insert": "Line Chart (Grafik Garis):", "attributes": {"bold": true}}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kapan dipakai?", "attributes": {"bold": true}}, {"insert": " Kalau kamu mau melihat tren pergerakan data dari waktu ke waktu."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Contoh:", "attributes": {"italic": true}}, {"insert": " Grafik naik-turunnya harga Bitcoin dari bulan ke bulan, atau pergerakan IPK kamu dari semester 1 sampai 8."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Bar Chart (Diagram Batang):", "attributes": {"bold": true}}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kapan dipakai?", "attributes": {"bold": true}}, {"insert": " Kalau kamu mau membandingkan jumlah antar kategori yang berbeda."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Contoh:", "attributes": {"italic": true}}, {"insert": " Membandingkan jumlah mahasiswa di jurusan Informatika, Sistem Informasi, dan Teknik Komputer UNSIKA."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Scatter Plot (Grafik Titik-titik):", "attributes": {"bold": true}}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kapan dipakai?", "attributes": {"bold": true}}, {"insert": " Kalau kamu mau melihat hubungan (korelasi) antara dua hal yang berbeda."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Contoh:", "attributes": {"italic": true}}, {"insert": " Melihat apakah ada hubungannya antara \"Jumlah Jam Belajar\" dengan \"Nilai Ujian\" (biasanya kalau jam belajar naik, nilainya ikut naik, kan? Titik-titiknya bakal kelihatan membentuk pola miring ke atas)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Yuk, Bikin Grafik Pertamamu!"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Mari kita coba bikin "}, {"insert": "Bar Chart", "attributes": {"bold": true}}, {"insert": " sederhana pakai Matplotlib untuk melihat jurusan apa yang paling diminati."}, {"insert": "\n"}, {"insert": "# 1. Panggil alatnya dulu"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "import matplotlib.pyplot as plt"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 2. Siapkan datanya"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "jurusan = [\"Informatika\", \"Sistem Informasi\", \"Ilmu Komunikasi\"]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "jumlah_mhs = [150, 120, 90]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 3. Bikin diagram batangnya (bar chart)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.bar(jurusan, jumlah_mhs, color=''blue'')"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 4. Kasih judul biar jelas"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.title(\"Jumlah Mahasiswa Baru 2026\")"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 5. Tampilkan grafiknya!"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "plt.show()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "Hanya dengan 5 langkah simpel di atas, Python akan otomatis memunculkan jendela baru berisi diagram batang berwarna biru yang rapi! Keren, kan?"}, {"insert": "\n"}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Apa tujuan utama dari melakukan Visualisasi Data?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar ukuran file data menjadi lebih kecil saat disimpan.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah angka menjadi gambar (grafik) agar pola dan informasi di dalamnya lebih mudah dipahami oleh manusia.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk menghapus data yang rusak atau kosong.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar data tidak bisa dibaca oleh hacker.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Dua library (alat tambahan) Python yang paling sering digunakan untuk membuat visualisasi data adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pandas dan NumPy', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Word dan Excel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib dan Seaborn', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'HTML dan CSS', false);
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
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Apa kelebihan library Seaborn dibandingkan Matplotlib biasa?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn bisa merakit komputer secara otomatis.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn menghasilkan grafik dengan tampilan visual yang lebih estetik dan modern dengan kode yang lebih ringkas.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn tidak memerlukan bahasa Python untuk berjalan.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn hanya bisa digunakan untuk menghitung rumus matematika.', false);

  -- Latihan Soal Final (7 Soal) untuk Materi 4 - Data Visualization
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Tujuan utama pembuatan Visualisasi Data adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Memperbanyak baris data.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengubah angka/teks rumit menjadi grafik agar mudah dipahami secara cepat.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Membingungkan pembaca.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti semua kode menjadi gambar.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Library dasar yang menjadi pondasi utama menggambar grafik di Python adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pandas', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NumPy', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Library visualisasi yang membuat grafik Matplotlib menjadi lebih modern dan estetik adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scikit-Learn', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Excel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Open-CV', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Grafik yang paling cocok untuk melihat tren dari waktu ke waktu adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Grafik yang paling tepat untuk membandingkan jumlah antar kategori adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Histogram', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Perintah Matplotlib untuk menampilkan jendela grafik ke layar adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.plot()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.draw()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.show()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'plt.render()', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Jenis grafik untuk melihat hubungan (korelasi) antara dua hal yang berbeda adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scatter Plot', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bar Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Line Chart', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pie Chart', false);

  -- ==========================================================================
  -- Materi 5 - Statistik Dasar
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 5 - Statistik Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 5 - Statistik Dasar tidak ditemukan.';
  END IF;

  -- Bersihkan data seed lama khusus materi ini agar idempotent
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE (q.question_type = 'FINAL_PRACTICE' AND q.related_id = v_mat_id)
       OR (q.question_type = 'QUIZ' AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id))
  );
  DELETE FROM public.hicode_questions
  WHERE (question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id)
     OR (question_type = 'QUIZ' AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id));
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 1: Konsep Statistika Dasar untuk Data Science (463 kata, ~3 menit, quiz=5)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Konsep Statistika Dasar untuk Data Science', '[{"insert": "CHAPTER 5 - STATISTIKA DASAR"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Mendengar kata \"Statistika\" mungkin bikin sebagian dari kita langsung teringat rumus-rumus rumit di papan tulis kampus. Tapi tenang! Di Data Science, kita nggak akan menghitung rumus itu pakai kertas buram. Semuanya bakal dihitung oleh komputer."}, {"insert": "\n"}, {"insert": "Tugas kita sebagai "}, {"insert": "Data Scientist", "attributes": {"italic": true}}, {"insert": " cuma satu: "}, {"insert": "Paham konsepnya biar tahu kapan harus pakai alat yang mana.", "attributes": {"bold": true}}, {"insert": "\n"}, {"insert": "Statistika itu ibarat \"kompas\" buat kita. Tanpa statistika, data cuma sekumpulan angka mati yang nggak punya arti apa-apa. Yuk, kita pelajari 3 konsep statistik paling dasar yang bakal dipakai seumur hidupmu di Data Science!"}, {"insert": "\n"}, {"insert": "1. Titik Pusat Data (Central Tendency)"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Saat punya ribuan data, hal pertama yang biasanya ditanya bos adalah: "}, {"insert": "\"Secara umum, data kita ini angkanya berkisar di berapa sih?\"", "attributes": {"italic": true}}, {"insert": " Untuk menjawabnya, kita punya \"Tiga Serangkai\":"}, {"insert": "\n"}, {"insert": "Mean (Rata-rata):", "attributes": {"bold": true}}, {"insert": " Semua angka dijumlahkan, lalu dibagi jumlah datanya."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kelemahan:", "attributes": {"italic": true}}, {"insert": " Mean sangat rapuh! Bayangkan di tongkrongan ada 5 mahasiswa dengan uang saku Rp50 ribu/hari. Rata-ratanya ya Rp50 ribu. Tiba-tiba Rafathar (anak sultan) ikut nongkrong bawa uang saku Rp100 juta. Rata-rata uang saku tongkronganmu langsung meroket jadi belasan juta! Padahal kan yang kaya cuma satu orang."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Median (Nilai Tengah):", "attributes": {"bold": true}}, {"insert": " Datanya diurutkan dari terkecil sampai terbesar, lalu kita ambil angka yang paling tengah."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kelebihan:", "attributes": {"italic": true}}, {"insert": " Median \"kebal\" terhadap anak sultan tadi. Walau ada Rafathar, nilai tengah tongkronganmu akan tetap di kisaran Rp50 ribu. Jauh lebih masuk akal!"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Modus (Mode):", "attributes": {"bold": true}}, {"insert": " Nilai yang paling sering muncul."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Contoh dipakai:", "attributes": {"italic": true}}, {"insert": " Pemilik toko sepatu ingin tahu ukuran sepatu apa yang paling laku bulan ini biar bisa "}, {"insert": "restock", "attributes": {"italic": true}}, {"insert": " barang. Dia nggak butuh \"rata-rata\" ukuran sepatu (karena ukuran 40.75 itu nggak ada di pabrik!). Dia butuh "}, {"insert": "Modus", "attributes": {"bold": true}}, {"insert": ", misal: ukuran 41 yang paling banyak dibeli."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2. Standar Deviasi (Sebaran Data)"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Tahu rata-rata aja itu nggak cukup! Coba bayangkan dua kelas ini:"}, {"insert": "\n"}, {"insert": "Kelas A:", "attributes": {"bold": true}}, {"insert": " Nilai ujiannya 70, 70, 70, 70, 70 (Rata-rata = 70)"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kelas B:", "attributes": {"bold": true}}, {"insert": " Nilai ujiannya 40, 100, 40, 100, 70 (Rata-rata = 70)"}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Dua-duanya punya rata-rata 70, tapi ceritanya beda banget kan? Kelas A nilainya kompak, sedangkan Kelas B nilainya \"jomplang\" (ada yang pintar banget, ada yang hancur banget)."}, {"insert": "\n"}, {"insert": "Nah, jarak ke-jomplang-an inilah yang diukur pakai "}, {"insert": "Standar Deviasi (Standard Deviation)", "attributes": {"bold": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "Kalau Standar Deviasinya "}, {"insert": "kecil", "attributes": {"bold": true}}, {"insert": ", berarti datanya mirip-mirip (kompak kayak Kelas A)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kalau Standar Deviasinya "}, {"insert": "besar", "attributes": {"bold": true}}, {"insert": ", berarti datanya tersebar jauh ke mana-mana (kayak Kelas B)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "3. Outlier (Data Pencilan)"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Di cerita tongkrongan tadi, si Rafathar (anak sultan) yang bawa uang jajan Rp100 juta sendiri itu disebut sebagai "}, {"insert": "Outlier", "attributes": {"bold": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "Outlier adalah data yang nilainya nyeleneh atau aneh sendiri dibandingkan mayoritas data lainnya.", "attributes": {"bold": true}}, {"insert": " Di dunia Data Science, Outlier ini harus diwaspadai! Kenapa? Karena dia bisa merusak model "}, {"insert": "Machine Learning", "attributes": {"italic": true}}, {"insert": " kita nanti. Outlier biasanya muncul karena dua hal:"}, {"insert": "\n"}, {"insert": "Emang datanya valid (Rafathar emang beneran kaya)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kesalahan sistem / "}, {"insert": "typo", "attributes": {"italic": true}}, {"insert": " (Kasir salah input harga dari Rp10.000 jadi Rp10.000.000)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Mendeteksi dan mengurus Outlier adalah kerjaan wajib Data Scientist sebelum datanya diolah ke tahap selanjutnya!"}, {"insert": "\n"}]'::jsonb, 3, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Jika kamu ditugaskan mencari tahu "rasa seblak apa yang paling banyak dipesan mahasiswa hari ini", alat ukur statistik apa yang paling tepat kamu gunakan?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean (Rata-rata)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median (Nilai Tengah)', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus (Nilai yang paling sering muncul)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Standar Deviasi', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Mengapa dalam beberapa kasus, Median (Nilai Tengah) lebih disukai daripada Mean (Rata-rata) untuk menggambarkan suatu data?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median lebih mudah dihitung oleh komputer.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median kebal terhadap Outlier (angka yang nyeleneh / ekstrem banget), sehingga tidak merusak nilai pusat data.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Median selalu menghasilkan angka bulat tanpa koma.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Karena Mean sudah tidak digunakan lagi di era modern.', false);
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
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Apa fungsi utama kita mempelajari statistika dasar sebelum membuat model prediksi Machine Learning?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk membuat aplikasi di Android dan iOS.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Untuk memastikan ukuran file database kita tidak lebih dari 1 GigaByte.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sebagai "kompas" untuk membaca cerita/pola di balik kumpulan angka acak.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Agar kita bisa menghitung manual tanpa menggunakan bantuan library Python.', false);

  -- Latihan Soal Final (7 Soal) untuk Materi 5 - Statistik Dasar
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Tiga serangkai ukuran titik pusat data (Central Tendency) adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Min, Max, Range', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean, Median, Modus', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variance, Standard Deviation, Outlier', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sample, Population, Correlation', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Kelemahan utama dari nilai Mean (rata-rata) adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sangat sulit dihitung.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Sangat sensitif dan mudah rusak oleh adanya Outlier.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak bisa untuk angka bulat.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Selalu bernilai desimal.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Nilai tengah dari data yang telah diurutkan dari terkecil ke terbesar dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Outlier', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Nilai data yang paling sering muncul dalam suatu kumpulan data disebut...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mean', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Varians', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Fungsi utama dari Standar Deviasi adalah mengukur...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tingkat sebaran / ke-jomplang-an data dari rata-ratanya.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Harga jual produk.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Jumlah baris data.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Urutan data otomatis.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Jika Standar Deviasi suatu kelas sangat kecil, hal itu berarti...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nilai siswa sangat jomplang.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Nilai siswa sangat kompak / mirip satu sama lain.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Banyak siswa dapat nilai 0.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Tidak ada nilai rata-rata.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Data yang nilainya sangat menyimpang atau aneh sendiri dibanding data lain dinamakan...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Median', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Outlier', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Modus', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Variable', false);

  -- ==========================================================================
  -- Materi 6 - Machine Learning Dasar
  -- ==========================================================================
  SELECT id INTO v_mat_id FROM public.hicode_materials
  WHERE category_id = v_cat_id AND title = 'Materi 6 - Machine Learning Dasar' LIMIT 1;
  IF v_mat_id IS NULL THEN
    RAISE EXCEPTION 'Materi Materi 6 - Machine Learning Dasar tidak ditemukan.';
  END IF;

  -- Bersihkan data seed lama khusus materi ini agar idempotent
  DELETE FROM public.hicode_options
  WHERE question_id IN (
    SELECT q.id FROM public.hicode_questions q
    WHERE (q.question_type = 'FINAL_PRACTICE' AND q.related_id = v_mat_id)
       OR (q.question_type = 'QUIZ' AND q.related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id))
  );
  DELETE FROM public.hicode_questions
  WHERE (question_type = 'FINAL_PRACTICE' AND related_id = v_mat_id)
     OR (question_type = 'QUIZ' AND related_id IN (SELECT id FROM public.hicode_chapters WHERE material_id = v_mat_id));
  DELETE FROM public.hicode_chapters WHERE material_id = v_mat_id;

  -- Order 1: Chapter 1: Dasar Machine Learning & Scikit-Learn (798 kata, ~5 menit, quiz=5)
  INSERT INTO public.hicode_chapters (material_id, title, content, estimated_read_time, "order", is_quizless)
  VALUES (v_mat_id, 'Chapter 1: Dasar Machine Learning & Scikit-Learn', '[{"insert": "CHAPTER - 6 MACHINE LEARNING DASAR"}, {"insert": "\n", "attributes": {"header": 1}}, {"insert": "Di chapter-chapter sebelumnya, kita sudah belajar cara ngumpulin data, membersihkannya pakai Pandas, menggambarnya pakai Matplotlib, sampai mencari rata-ratanya pakai Statistika. Terus, buat apa semua itu?"}, {"insert": "\n"}, {"insert": "Tujuan akhirnya adalah "}, {"insert": "Machine Learning (ML)", "attributes": {"bold": true}}, {"insert": ". Ini adalah ilmu sihir yang bikin komputer bisa menebak masa depan!"}, {"insert": "\n"}, {"insert": "Bedanya "}, {"insert": "Coding", "attributes": {"italic": true}}, {"insert": " Biasa vs Machine Learning"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Biasanya, kalau anak Informatika disuruh bikin program penentu kelulusan mahasiswa, kodenya pasti penuh dengan aturan IF-ELSE:"}, {"insert": "\n"}, {"insert": "Jika nilai > 80, maka Lulus.", "attributes": {"italic": true}}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Jika nilai < 80, maka Gagal.", "attributes": {"italic": true}}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Pendekatan ini namanya "}, {"insert": "Traditional Programming", "attributes": {"bold": true}}, {"insert": ". Kita yang ngasih \"Aturan\" dan \"Data\", lalu komputer ngasih \"Jawaban\"."}, {"insert": "\n"}, {"insert": "Tapi di "}, {"insert": "Machine Learning", "attributes": {"bold": true}}, {"insert": ", pendekatannya dibalik! Kita ngasih komputer tumpukan \"Data Masa Lalu\" beserta \"Jawabannya\" (si A nilainya 80 dan dia lulus, si B nilainya 50 dan dia gagal). Nanti, komputernya sendiri yang akan belajar dan merumuskan \"Aturannya\"!"}, {"insert": "\n"}, {"insert": "Jadi, saat ada mahasiswa baru si C dapat nilai 75, komputer bisa nebak sendiri apakah dia lulus atau gagal tanpa perlu kita tuliskan kode IF-ELSE-nya. Canggih, kan?"}, {"insert": "\n"}, {"insert": "Di dunia ML, ada dua metode belajar yang paling sering dipakai:"}, {"insert": "\n"}, {"insert": "1. Supervised Learning (Belajar Pakai Kunci Jawaban)", "attributes": {"bold": true}}, {"insert": " Ini ibarat kamu belajar buat UAS sambil megang buku kisi-kisi yang ada kunci jawabannya. Komputer dikasih data masa lalu yang sudah jelas \"label\" atau hasilnya."}, {"insert": "\n"}, {"insert": "Contoh:", "attributes": {"italic": true}}, {"insert": " Memprediksi harga rumah. Komputer dikasih data ribuan rumah beserta harganya. Nanti dia belajar polanya (oh, kalau kamarnya 3 dan lokasinya di Galuh Mas, harganya pasti sekian ratus juta)."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "2. Unsupervised Learning (Belajar Tanpa Kunci Jawaban)", "attributes": {"bold": true}}, {"insert": " Ini ibarat kamu disuruh masuk ke gudang buku yang berantakan, dan dosenmu bilang: \"Tolong rapihin!\". Nggak ada aturannya. Kamu harus inisiatif sendiri mengelompokkan buku sejarah sama sejarah, novel sama novel."}, {"insert": "\n"}, {"insert": "Contoh:", "attributes": {"italic": true}}, {"insert": " Segmentasi pelanggan. Komputer menganalisis ribuan data pembeli minimarket dan otomatis mengelompokkannya jadi \"Grup Mahasiswa Irit\", \"Grup Ibu-ibu Belanja Bulanan\", dsb."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Konsep Train & Test (Latihan vs Ujian Sesungguhnya)"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Kalau kamu mau mengajari komputer (melatih model ML), kamu nggak boleh pakai 100% data yang kamu punya buat belajar. Kenapa? Nanti komputernya cuma \"menghafal\", bukan \"memahami pola\"!"}, {"insert": "\n"}, {"insert": "Biasanya, "}, {"insert": "Data Scientist", "attributes": {"italic": true}}, {"insert": " membelah datanya jadi dua bagian:"}, {"insert": "\n"}, {"insert": "Data Latihan (Training Data):", "attributes": {"bold": true}}, {"insert": " Biasanya 80% dari total data. Dipakai buat ngajarin komputer."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Data Ujian (Testing Data):", "attributes": {"bold": true}}, {"insert": " Sisanya 20%. Data ini disembunyikan dan baru dikeluarkan saat ujian, untuk mengetes seberapa akurat tebakan si komputer pada data yang belum pernah ia lihat sebelumnya."}, {"insert": "\n", "attributes": {"list": "bullet"}}, {"insert": "Kalau di pengolahan data kita pakai Pandas, di Machine Learning kita akan pakai "}, {"insert": "library", "attributes": {"italic": true}}, {"insert": " Python bernama "}, {"insert": "Scikit-Learn", "attributes": {"bold": true}}, {"insert": " (sering ditulis "}, {"insert": "sklearn", "attributes": {"code": true}}, {"insert": "). Dengan alat ini, kamu bisa membuat model AI dan "}, {"insert": "Machine Learning", "attributes": {"italic": true}}, {"insert": " yang super kompleks cuma dengan 3-4 baris kode saja!"}, {"insert": "\n"}, {"insert": "Biar nggak cuma ngebayangin teorinya doang, sekarang kita bakal "}, {"insert": "ngoding", "attributes": {"italic": true}}, {"insert": " langsung! Di mini project ini, kita akan membuat model "}, {"insert": "Machine Learning", "attributes": {"italic": true}}, {"insert": " super sederhana untuk "}, {"insert": "meramal Nilai Ujian seorang mahasiswa berdasarkan jumlah Jam Belajarnya.", "attributes": {"bold": true}}, {"insert": "\n"}, {"insert": "Kita akan menggunakan metode yang namanya "}, {"insert": "Linear Regression", "attributes": {"bold": true}}, {"insert": " (Regresi Linear). Intinya, AI ini bakal narik garis lurus dari pola masa lalu buat nebak masa depan."}, {"insert": "\n"}, {"insert": "Yuk, kita mulai tahapannya!"}, {"insert": "\n"}, {"insert": "Langkah 1: Siapkan Data Masa Lalu"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Kita bikin data pura-pura dari 4 orang mahasiswa. Ada yang belajar 1 jam dapat nilai 50, ada yang belajar 4 jam dapat nilai 80. Kita akan simpan data ini di dalam tabel (DataFrame) pakai Pandas."}, {"insert": "\n"}, {"insert": "Langkah 2: Panggil \"Otak\" AI-nya"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Kita akan pakai "}, {"insert": "library", "attributes": {"italic": true}}, {"insert": " "}, {"insert": "Scikit-Learn", "attributes": {"bold": true}}, {"insert": " yang udah kita bahas sebelumnya. Di dalam Scikit-Learn, udah disediain otak AI siap pakai bernama "}, {"insert": "LinearRegression", "attributes": {"code": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "Langkah 3: Proses \"Belajar\" (Fit)"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Ini tahapan paling krusial. Kita akan masukin data kita ke otak AI tadi, lalu menyuruhnya belajar mencari pola dengan menggunakan perintah "}, {"insert": ".fit()", "attributes": {"bold": true, "code": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "Langkah 4: Suruh Meramal! (Predict)"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Kalau AI-nya udah selesai belajar, kita tes! \"Hai AI, kalau ada mahasiswa UNSIKA yang belajar selama 5 jam, kira-kira dia bakal dapet nilai berapa ya?\". Kita gunakan perintah "}, {"insert": ".predict()", "attributes": {"bold": true, "code": true}}, {"insert": "."}, {"insert": "\n"}, {"insert": "💻 Kode Full-nya (Bisa Langsung Kamu Copas & Coba!)"}, {"insert": "\n", "attributes": {"header": 3}}, {"insert": "Coba perhatikan betapa singkatnya kode untuk membuat AI di bawah ini:"}, {"insert": "\n"}, {"insert": "# 1. Panggil library yang dibutuhkan"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "import pandas as pd"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "from sklearn.linear_model import LinearRegression"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 2. Siapkan Data Masa Lalu (Data Latihan)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "data = {"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    ''Jam Belajar'': [1, 2, 3, 4], # Kolom X (Fitur / Pertanyaan)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "    ''Nilai Ujian'': [50, 60, 70, 80] # Kolom Y (Target / Kunci Jawaban)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "}"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "df = pd.DataFrame(data)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# Pisahkan mana X (pertanyaan) dan mana Y (jawaban)"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "X = df[[''Jam Belajar'']]"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "y = df[''Nilai Ujian'']"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "# 3. Panggil Otak AI-nya dan Suruh Belajar!"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "model_ai = LinearRegression()"}, {"insert": "\n", "attributes": {"code-block": true}}, {"insert": "model_ai.fit(X, y) # Proses belajar dimulai (Mencari pola)"}, {"insert": "\n"}, {"insert": "# 4. Saatnya Meramal! (Berapa nilai untuk 5 jam belajar?)"}, {"insert": "\n"}, {"insert": "# Kita bikin data baru (belajar 5 jam)"}, {"insert": "\n"}, {"insert": "jam_baru = pd.DataFrame({''Jam Belajar'': [5]}) "}, {"insert": "\n"}, {"insert": "hasil_ramalan = model_ai.predict(jam_baru)"}, {"insert": "\n"}, {"insert": "print(\"Jika kamu belajar 5 jam, prediksinya kamu akan dapat nilai:\", hasil_ramalan[0])"}, {"insert": "\n"}, {"insert": "# Komputer akan otomatis menjawab: 90.0!"}, {"insert": "\n"}, {"insert": "Penjelasan Hasil:", "attributes": {"bold": true}}, {"insert": " Lihat polanya? Komputer otomatis sadar: "}, {"insert": "\"Oh, setiap nambah belajar 1 jam, nilainya naik 10 poin!\"", "attributes": {"italic": true}}, {"insert": ". Makanya ketika ditanya nilai untuk 5 jam, tanpa kita tulis rumus matematikanya, si AI langsung menebak angka "}, {"insert": "90", "attributes": {"bold": true}}, {"insert": ". Keren banget, kan?"}, {"insert": "\n"}]'::jsonb, 5, 1, false)
  RETURNING id INTO v_ch_id;
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Mudah', 'Perbedaan paling mendasar antara Traditional Programming dengan Machine Learning adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming tidak butuh listrik, Machine Learning butuh.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming kita yang membuat aturan (IF-ELSE), sedangkan Machine Learning komputer yang mencari aturannya sendiri dari data masa lalu.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Programming menggunakan Python, Machine Learning menggunakan Microsoft Word.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Keduanya sama saja, hanya beda nama pembuatnya.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Menengah', 'Sebuah bank ingin membuat sistem otomatis untuk mendeteksi apakah suatu transaksi kartu kredit itu "Aman" atau "Penipuan", berdasarkan ribuan data transaksi tahun lalu yang sudah diberi label "Aman/Penipuan". Metode ML apa yang paling cocok digunakan?')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Deep Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reinforcement Learning', false);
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
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_ch_id, 'QUIZ', 'Sulit', 'Library atau alat tambahan standar di Python yang paling populer dan sering digunakan untuk membangun model Machine Learning dasar adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scikit-Learn (sklearn)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Microsoft Excel', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Seaborn', false);

  -- Latihan Soal Final (7 Soal) untuk Materi 6 - Machine Learning Dasar
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Tujuan utama dari Machine Learning adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Menghapus data lama.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Bikin komputer belajar dari data masa lalu untuk membuat prediksi di masa depan.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mengganti sistem operasi.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Mematikan koneksi internet.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Mudah', 'Perbedaan pendekatan ML dibanding Traditional Programming adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ML tidak pakai data.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pada ML, kita memberi Data dan Jawaban, lalu komputer merumuskan Aturannya sendiri.', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional programming hanya untuk Mac.', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'ML tidak menggunakan algoritma.', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Metode ML yang belajar menggunakan data yang sudah dilengkapi ''kunci jawaban'' (label) adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Reinforcement Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Deep Learning', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Metode ML yang mengelompokkan data sendiri tanpa adanya kunci jawaban adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Supervised Learning', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Unsupervised Learning', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Regression', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Traditional Coding', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Menengah', 'Persentase pembagian data yang umumnya dipakai untuk Training Data adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '10%', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '20%', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '50%', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '80%', true);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Library Python utama untuk membuat model Machine Learning dasar adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'NumPy', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Pandas', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Scikit-Learn (sklearn)', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, 'Matplotlib', false);
  INSERT INTO public.hicode_questions (related_id, question_type, difficulty, question_text)
  VALUES (v_mat_id, 'FINAL_PRACTICE', 'Sulit', 'Perintah di Scikit-Learn untuk melatih / menyuruh AI belajar dari data adalah...')
  RETURNING id INTO v_q_id;
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.predict()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.fit()', true);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.train()', false);
  INSERT INTO public.hicode_options (question_id, option_text, is_correct) VALUES (v_q_id, '.learn()', false);

END $$;

COMMIT;

-- ============================================================================
-- VERIFIKASI HASIL SEED DATA SCIENCE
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
   WHERE q.related_id = m.category_id AND q.question_type = 'OVERALL_EXAM') AS jml_ujian_bidang
FROM public.hicode_materials m
JOIN public.hicode_categories c ON c.id = m.category_id
WHERE c.name = 'Data Science'
ORDER BY m."order";
