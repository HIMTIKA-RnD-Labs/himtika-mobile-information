-- ============================================================================
-- HICODE V2 — DATABASE MIGRATION, SAFE DATA RELOCATION, & RPC FUNCTIONS
-- Branch: hicodeV2
-- Target: Supabase PostgreSQL
-- Sifat Skrip: Idempotent (Aman dijalankan ulang tanpa duplikasi/kehilangan data)
-- ============================================================================

BEGIN;

-- ============================================================================
-- BAGIAN 1: ALTER TABLE & PENYESUAIAN CONSTRAINT
-- ============================================================================

-- 1.1 Perkaya tabel hicode_categories (4 Bidang Kelas)
ALTER TABLE public.hicode_categories
  ALTER COLUMN icon_url SET DEFAULT '',
  ADD COLUMN IF NOT EXISTS short_name VARCHAR(30),
  ADD COLUMN IF NOT EXISTS description TEXT DEFAULT '',
  ADD COLUMN IF NOT EXISTS border_color VARCHAR(7) DEFAULT '#0175C8';

-- Pastikan kolom "order" memiliki default 0
ALTER TABLE public.hicode_categories
  ALTER COLUMN "order" SET DEFAULT 0;

-- 1.2 Pastikan kolom "order" di hicode_materials memiliki default 0
ALTER TABLE public.hicode_materials
  ALTER COLUMN "order" SET DEFAULT 0;

-- 1.3 Isolasi Leaderboard & Cooldown Ujian Akhir per Bidang (category_id)
ALTER TABLE public.hicode_leaderboard
  ADD COLUMN IF NOT EXISTS category_id UUID REFERENCES public.hicode_categories(id) ON DELETE CASCADE;

-- Hapus constraint lama UNIQUE(user_id) agar 1 user bisa punya skor di masing-masing bidang
ALTER TABLE public.hicode_leaderboard
  DROP CONSTRAINT IF EXISTS hicode_leaderboard_user_id_key;

-- Buat unique index baru:
-- (a) 1 baris per (user_id, category_id) untuk HiCode V2 (per bidang)
CREATE UNIQUE INDEX IF NOT EXISTS hicode_leaderboard_user_category_uidx
  ON public.hicode_leaderboard (user_id, category_id)
  WHERE category_id IS NOT NULL;

-- (b) Pertahankan kompatibilitas baris legacy v1 (category_id IS NULL)
CREATE UNIQUE INDEX IF NOT EXISTS hicode_leaderboard_user_legacy_uidx
  ON public.hicode_leaderboard (user_id)
  WHERE category_id IS NULL;


-- ============================================================================
-- BAGIAN 2: SEED 4 BIDANG, MIGRASI MATERI LAMA (HTML, CSS, JS, C++), & SEED 18 MATERI BARU
-- ============================================================================

DO $$
DECLARE
  v_web_id  UUID;
  v_net_id  UUID;
  v_data_id UUID;
  v_ai_id   UUID;
BEGIN
  -- 2.1 Upsert 4 Bidang Utama (Kategori Kelas)
  INSERT INTO public.hicode_categories (name, short_name, description, border_color, icon_url, "order")
  VALUES (
    'Web Development',
    'Web Dev',
    'Berisi pemahaman dasar mengenai alur pembuatan situs web modern, mulai dari struktur tampilan, penataan gaya visual, hingga logika interaktif yang berjalan di sisi pengguna maupun server.',
    '#F59E0B',
    '',
    1
  )
  ON CONFLICT (name) DO UPDATE SET
    short_name   = COALESCE(NULLIF(public.hicode_categories.short_name, ''), EXCLUDED.short_name),
    description  = CASE WHEN COALESCE(public.hicode_categories.description, '') = '' THEN EXCLUDED.description ELSE public.hicode_categories.description END,
    border_color = COALESCE(NULLIF(public.hicode_categories.border_color, '#0175C8'), EXCLUDED.border_color),
    "order"      = 1
  RETURNING id INTO v_web_id;

  INSERT INTO public.hicode_categories (name, short_name, description, border_color, icon_url, "order")
  VALUES (
    'Networking',
    'Networking',
    'Mempelajari konsep dasar jaringan komputer, arsitektur komunikasi data, pengalamatan IP, perutean paket, hingga perlindungan keamanan jaringan dasar.',
    '#29B6F6',
    '',
    2
  )
  ON CONFLICT (name) DO UPDATE SET
    short_name   = COALESCE(NULLIF(public.hicode_categories.short_name, ''), EXCLUDED.short_name),
    description  = CASE WHEN COALESCE(public.hicode_categories.description, '') = '' THEN EXCLUDED.description ELSE public.hicode_categories.description END,
    border_color = COALESCE(NULLIF(public.hicode_categories.border_color, '#0175C8'), EXCLUDED.border_color),
    "order"      = 2
  RETURNING id INTO v_net_id;

  INSERT INTO public.hicode_categories (name, short_name, description, border_color, icon_url, "order")
  VALUES (
    'Data Science',
    'Data Science',
    'Mempelajari pengolahan, analisis, dan visualisasi data menggunakan Python, statistik dasar, hingga pengenalan model Machine Learning.',
    '#9575CD',
    '',
    3
  )
  ON CONFLICT (name) DO UPDATE SET
    short_name   = COALESCE(NULLIF(public.hicode_categories.short_name, ''), EXCLUDED.short_name),
    description  = CASE WHEN COALESCE(public.hicode_categories.description, '') = '' THEN EXCLUDED.description ELSE public.hicode_categories.description END,
    border_color = COALESCE(NULLIF(public.hicode_categories.border_color, '#0175C8'), EXCLUDED.border_color),
    "order"      = 3
  RETURNING id INTO v_data_id;

  INSERT INTO public.hicode_categories (name, short_name, description, border_color, icon_url, "order")
  VALUES (
    'Artificial Intelligence',
    'AI',
    'Mempelajari fondasi pemrograman C++, sistem tertanam (Arduino, sensor, dan aktuator), Internet of Things (IoT), hingga konsep dasar kecerdasan buatan.',
    '#26C6DA',
    '',
    4
  )
  ON CONFLICT (name) DO UPDATE SET
    short_name   = COALESCE(NULLIF(public.hicode_categories.short_name, ''), EXCLUDED.short_name),
    description  = CASE WHEN COALESCE(public.hicode_categories.description, '') = '' THEN EXCLUDED.description ELSE public.hicode_categories.description END,
    border_color = COALESCE(NULLIF(public.hicode_categories.border_color, '#0175C8'), EXCLUDED.border_color),
    "order"      = 4
  RETURNING id INTO v_ai_id;

  -- 2.2 Relokasi Aman 4 Materi Eksisting (Chapter, Soal, & Progres User 100% Tetap Utuh)
  -- HTML -> Web Development (Urutan 1)
  UPDATE public.hicode_materials
  SET category_id = v_web_id,
      title       = 'Materi 1 - HTML',
      "order"     = 1
  WHERE id = '1c298e83-290d-4760-a355-36a0a8c3fbcb'
     OR title ILIKE '%HTML%';

  -- CSS -> Web Development (Urutan 2)
  UPDATE public.hicode_materials
  SET category_id = v_web_id,
      title       = 'Materi 2 - CSS',
      "order"     = 2
  WHERE id = 'd49962bf-315e-4b13-85dc-05eadeb8ca3e'
     OR title ILIKE '%CSS%';

  -- JavaScript -> Web Development (Urutan 3)
  UPDATE public.hicode_materials
  SET category_id = v_web_id,
      title       = 'Materi 3 - JavaScript',
      "order"     = 3
  WHERE id = '67a026b4-27f4-45e7-b628-7169b1f174b4'
     OR title ILIKE '%JavaScript%';

  -- C++ -> Artificial Intelligence / AI-Robotics (Urutan 1, rename dari "Materi 4 - C++" ke "Materi 1 - C++")
  UPDATE public.hicode_materials
  SET category_id = v_ai_id,
      title       = 'Materi 1 - C++',
      "order"     = 1
  WHERE id = 'c03e6b3e-9b14-46db-9a08-8c147bf89830'
     OR title ILIKE '%C++%';

  -- 2.3 Hapus 4 Kategori Lama (HTML, CSS, JavaScript, C++) HANYA JIKA sudah kosong (tidak direferensikan materi mana pun)
  DELETE FROM public.hicode_categories old_cat
  WHERE old_cat.name IN ('HTML', 'CSS', 'JavaScript', 'C++')
    AND NOT EXISTS (
      SELECT 1 FROM public.hicode_materials m WHERE m.category_id = old_cat.id
    );

  -- 2.4 Seed 18 Materi Baru sesuai Flowchart Kurikulum HiCode V2 (Idempotent)

  -- [A] Tambahan Materi Bidang 1: Web Development (Order 4..5)
  INSERT INTO public.hicode_materials (category_id, title, description, border_color, "order")
  SELECT v_web_id, t.title, t.description, t.border_color, t.ord
  FROM (VALUES
    ('Materi 4 - Git & GitHub', 'Mempelajari sistem kontrol versi menggunakan Git dan kolaborasi kode proyek menggunakan repositori GitHub.', '#F05032', 4),
    ('Materi 5 - REST API', 'Memahami cara komunikasi pertukaran data antara aplikasi client dan server melalui protokol HTTP dan format JSON.', '#0284C7', 5)
  ) AS t(title, description, border_color, ord)
  WHERE NOT EXISTS (
    SELECT 1 FROM public.hicode_materials m
    WHERE m.category_id = v_web_id AND m.title = t.title
  );

  -- [B] Materi Bidang 2: Networking (Order 1..6)
  INSERT INTO public.hicode_materials (category_id, title, description, border_color, "order")
  SELECT v_net_id, t.title, t.description, t.border_color, t.ord
  FROM (VALUES
    ('Materi 1 - Dasar Jaringan', 'Pengenalan konsep jaringan komputer, topologi, perangkat keras jaringan, serta media transmisi data.', '#29B6F6', 1),
    ('Materi 2 - Model OSI', 'Memahami 7 lapisan standar Model OSI beserta peran masing-masing layer dalam proses komunikasi jaringan.', '#0288D1', 2),
    ('Materi 3 - TCP/IP', 'Mempelajari arsitektur protokol TCP/IP, cara kerja paket data, port, serta perbandingan TCP dan UDP.', '#039BE5', 3),
    ('Materi 4 - IP Address & Subnetting', 'Memahami pengalamatan IPv4/IPv6, kelas IP, CIDR, serta perhitungan subnetting jaringan secara praktis.', '#00ACC1', 4),
    ('Materi 5 - Routing', 'Mempelajari konsep perutean paket antar-jaringan, tabel routing, static routing, dan dynamic routing dasar.', '#00897B', 5),
    ('Materi 6 - Network Security Dasar', 'Pengenalan ancaman jaringan, konsep firewall, enkripsi komunikasi, dan praktik pengamanan jaringan dasar.', '#3949AB', 6)
  ) AS t(title, description, border_color, ord)
  WHERE NOT EXISTS (
    SELECT 1 FROM public.hicode_materials m
    WHERE m.category_id = v_net_id AND m.title = t.title
  );

  -- [C] Materi Bidang 3: Data Science (Order 1..6)
  INSERT INTO public.hicode_materials (category_id, title, description, border_color, "order")
  SELECT v_data_id, t.title, t.description, t.border_color, t.ord
  FROM (VALUES
    ('Materi 1 - Python Dasar', 'Menguasai sintaks dasar bahasa pemrograman Python, tipe data, struktur kontrol, dan fungsi untuk pengolahan data.', '#7E57C2', 1),
    ('Materi 2 - NumPy', 'Mempelajari komputasi numerik cepat menggunakan array multidimensi dan operasi matriks dengan pustaka NumPy.', '#5C6BC0', 2),
    ('Materi 3 - Pandas', 'Mengelola, membersihkan, dan memanipulasi data berbentuk tabel (DataFrame & Series) menggunakan pustaka Pandas.', '#8E24AA', 3),
    ('Materi 4 - Data Visualization', 'Menyajikan wawasan data secara visual menggunakan grafik dan diagram informatif (Matplotlib & Seaborn).', '#AB47BC', 4),
    ('Materi 5 - Statistik Dasar', 'Memahami ukuran pemusatan data, sebaran, distribusi probabilitas, dan korelasi sebagai fondasi analisis data.', '#673AB7', 5),
    ('Materi 6 - Machine Learning Dasar', 'Pengenalan konsep pembelajaran mesin (supervised & unsupervised learning), alur pelatihan model, dan evaluasi.', '#5E35B1', 6)
  ) AS t(title, description, border_color, ord)
  WHERE NOT EXISTS (
    SELECT 1 FROM public.hicode_materials m
    WHERE m.category_id = v_data_id AND m.title = t.title
  );

  -- [D] Tambahan Materi Bidang 4: Artificial Intelligence / AI-Robotics (Order 2..5; Order 1 adalah C++)
  INSERT INTO public.hicode_materials (category_id, title, description, border_color, "order")
  SELECT v_ai_id, t.title, t.description, t.border_color, t.ord
  FROM (VALUES
    ('Materi 2 - Arduino Dasar', 'Pengenalan papan mikrokontroler Arduino, pin digital/analog, serta struktur pemrograman sketch dasar.', '#0097A7', 2),
    ('Materi 3 - Sensor & Aktuator', 'Mempelajari pembacaan input berbagai sensor lingkungan serta pengendalian komponen aktuator/motor.', '#00838F', 3),
    ('Materi 4 - Internet of Things (IoT)', 'Menghubungkan perangkat mikrokontroler ke internet untuk pemantauan dan kendali jarak jauh secara real-time.', '#26A69A', 4),
    ('Materi 5 - Dasar Artificial Intelligence', 'Memahami konsep dasar kecerdasan buatan, representasi pengetahuan, pencarian solusi, dan penerapannya.', '#00BFA5', 5)
  ) AS t(title, description, border_color, ord)
  WHERE NOT EXISTS (
    SELECT 1 FROM public.hicode_materials m
    WHERE m.category_id = v_ai_id AND m.title = t.title
  );
END $$;

-- Perbarui FK hicode_materials -> hicode_categories agar mendukung ON DELETE CASCADE sesuai peringatan Admin UI
ALTER TABLE public.hicode_materials
  DROP CONSTRAINT IF EXISTS hicode_materials_category_id_fkey;

ALTER TABLE public.hicode_materials
  ADD CONSTRAINT hicode_materials_category_id_fkey
  FOREIGN KEY (category_id) REFERENCES public.hicode_categories(id) ON DELETE CASCADE;


-- ============================================================================
-- BAGIAN 3: STORED PROCEDURES / RPC UNTUK USER CLIENT (HICODE V2)
-- ============================================================================

-- 3.1 Cek Cooldown Mingguan Ujian Akhir Spesifik per Bidang (Overload 2 Parameter)
CREATE OR REPLACE FUNCTION public.check_overall_exam_availability(
  p_user_id uuid,
  p_category_id uuid
)
RETURNS boolean
LANGUAGE plpgsql
STABLE SECURITY DEFINER
AS $function$
DECLARE
  v_last_exam_time timestamptz;
  v_start_of_current_week timestamptz;
BEGIN
  v_start_of_current_week := date_trunc('week', now());

  SELECT lb.last_exam_timestamp
  INTO v_last_exam_time
  FROM public.hicode_leaderboard lb
  WHERE lb.user_id = p_user_id
    AND lb.category_id = p_category_id;

  IF NOT FOUND OR v_last_exam_time IS NULL THEN
    RETURN TRUE;
  END IF;

  RETURN v_last_exam_time < v_start_of_current_week;
END;
$function$;


-- 3.2 RPC Layar 1: get_hicode_main_screen (Diperkaya untuk 4 Bidang Kelas + tetap kompatibel v1)
CREATE OR REPLACE FUNCTION public.get_hicode_main_screen(p_user_id uuid)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $function$
DECLARE
  v_category_data jsonb;
  v_material_data jsonb;
  v_required_material_count INT;
  v_completed_material_count INT;
  v_all_chapters_done BOOLEAN;
  v_can_take_exam_today BOOLEAN;
  v_materials_are_complete BOOLEAN;
  v_next_exam_time timestamptz;
BEGIN
  -- 1. Ambil 4 Bidang (Kategori Kelas) beserta akumulasi Chapter & Latihan Soal untuk Layar 1
  SELECT jsonb_agg(cats ORDER BY cats.cat_order, cats.created_at)
  INTO v_category_data
  FROM (
    SELECT
      c.id,
      c.name,
      COALESCE(NULLIF(c.short_name, ''), c.name) AS short_name,
      COALESCE(c.description, '') AS description,
      COALESCE(c.icon_url, '') AS icon_url,
      COALESCE(c.border_color, '#0175C8') AS border_color,
      COALESCE(c."order", 0) AS cat_order,
      c.created_at,
      -- Jumlah materi di bidang ini
      (SELECT COUNT(*)::int FROM public.hicode_materials m WHERE m.category_id = c.id) AS total_materials,
      (SELECT COUNT(*)::int
       FROM public.hicode_material_progress mp
       JOIN public.hicode_materials m ON mp.material_id = m.id
       WHERE mp.user_id = p_user_id AND m.category_id = c.id AND mp.is_completed = true
      ) AS completed_materials,
      -- Akumulasi chapter di seluruh materi dalam bidang ini
      (SELECT COUNT(*)::int
       FROM public.hicode_chapters ch
       JOIN public.hicode_materials m ON ch.material_id = m.id
       WHERE m.category_id = c.id
      ) AS total_chapters,
      (SELECT COUNT(*)::int
       FROM public.hicode_user_progress up
       JOIN public.hicode_chapters ch ON up.chapter_id = ch.id
       JOIN public.hicode_materials m ON ch.material_id = m.id
       WHERE up.user_id = p_user_id AND m.category_id = c.id AND up.is_completed = true
      ) AS completed_chapters,
      -- Akumulasi soal latihan (Kuis Chapter + Latihan Final Materi) di bidang ini
      (SELECT COUNT(*)::int
       FROM public.hicode_questions q
       WHERE (
         q.question_type = 'FINAL_PRACTICE'
         AND EXISTS (SELECT 1 FROM public.hicode_materials m WHERE m.id = q.related_id AND m.category_id = c.id)
       ) OR (
         q.question_type = 'QUIZ'
         AND EXISTS (
           SELECT 1 FROM public.hicode_chapters ch
           JOIN public.hicode_materials m ON ch.material_id = m.id
           WHERE ch.id = q.related_id AND m.category_id = c.id
         )
       )
      ) AS total_practice_questions
    FROM public.hicode_categories c
  ) cats;

  -- 2. Tetap sertakan daftar materials & flag lama agar klien v1 tidak rusak selama masa transisi
  SELECT jsonb_agg(mats ORDER BY mats.mat_order, mats.created_at)
  INTO v_material_data
  FROM (
    SELECT
      m.id,
      m.category_id,
      m.title,
      m.image_url,
      m.border_color,
      COALESCE(m."order", 0) AS mat_order,
      m.created_at,
      (SELECT COUNT(*)::int FROM public.hicode_chapters ch WHERE ch.material_id = m.id) AS total_chapters,
      (SELECT COUNT(*)::int
       FROM public.hicode_user_progress up
       JOIN public.hicode_chapters ch ON up.chapter_id = ch.id
       WHERE up.user_id = p_user_id AND ch.material_id = m.id AND up.is_completed = true
      ) AS completed_chapters
    FROM public.hicode_materials m
  ) mats;

  SELECT COUNT(DISTINCT m.id) INTO v_required_material_count
  FROM public.hicode_materials m
  WHERE EXISTS (SELECT 1 FROM public.hicode_chapters ch WHERE ch.material_id = m.id);

  SELECT COUNT(DISTINCT mp.material_id) INTO v_completed_material_count
  FROM public.hicode_material_progress mp
  JOIN public.hicode_materials m ON mp.material_id = m.id
  WHERE mp.user_id = p_user_id
    AND mp.is_completed = true
    AND EXISTS (SELECT 1 FROM public.hicode_chapters ch WHERE ch.material_id = m.id);

  SELECT NOT EXISTS (
    SELECT 1
    FROM public.hicode_material_progress mp
    JOIN public.hicode_chapters ch ON mp.material_id = ch.material_id
    WHERE mp.user_id = p_user_id AND mp.is_completed = true
      AND NOT EXISTS (
        SELECT 1 FROM public.hicode_user_progress up
        WHERE up.user_id = p_user_id AND up.chapter_id = ch.id AND up.is_completed = true
      )
  ) INTO v_all_chapters_done;

  v_materials_are_complete := (v_required_material_count > 0)
                              AND (v_completed_material_count = v_required_material_count)
                              AND v_all_chapters_done;

  SELECT public.check_overall_exam_availability(p_user_id) INTO v_can_take_exam_today;

  IF v_can_take_exam_today THEN
    v_next_exam_time := NULL;
  ELSE
    v_next_exam_time := date_trunc('week', now() + interval '1 week');
  END IF;

  RETURN jsonb_build_object(
    'categories', COALESCE(v_category_data, '[]'::jsonb),
    'materials', COALESCE(v_material_data, '[]'::jsonb),
    'all_materials_complete', v_materials_are_complete,
    'can_take_exam_today', v_can_take_exam_today,
    'next_exam_available_at', v_next_exam_time
  );
END;
$function$;


-- 3.3 RPC BARU untuk Layar 2: get_hicode_category_detail(p_user_id, p_category_id)
CREATE OR REPLACE FUNCTION public.get_hicode_category_detail(
  p_user_id uuid,
  p_category_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $function$
DECLARE
  v_cat RECORD;
  v_materials jsonb;
  v_required_material_count INT;
  v_completed_material_count INT;
  v_all_chapters_done BOOLEAN;
  v_materials_are_complete BOOLEAN;
  v_can_take_exam_today BOOLEAN;
  v_next_exam_time timestamptz;
  v_exam_question_count INT;
BEGIN
  -- 1. Ambil informasi bidang
  SELECT
    c.id,
    c.name,
    COALESCE(NULLIF(c.short_name, ''), c.name) AS short_name,
    COALESCE(c.description, '') AS description,
    COALESCE(c.icon_url, '') AS icon_url,
    COALESCE(c.border_color, '#0175C8') AS border_color
  INTO v_cat
  FROM public.hicode_categories c
  WHERE c.id = p_category_id;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'Kategori bidang tidak ditemukan.';
  END IF;

  -- 2. Ambil daftar materi khusus bidang ini
  SELECT jsonb_agg(mats ORDER BY mats.mat_order, mats.created_at)
  INTO v_materials
  FROM (
    SELECT
      m.id,
      m.category_id,
      m.title,
      -- Nama pendek untuk shortcut ikon horizontal (misal: "Materi 1 - HTML" -> "HTML")
      TRIM(regexp_replace(m.title, '^Materi\s+\d+\s*[-–]\s*', '', 'i')) AS short_title,
      COALESCE(m.description, '') AS description,
      m.image_url,
      COALESCE(m.border_color, v_cat.border_color) AS border_color,
      COALESCE(m."order", 0) AS mat_order,
      m.created_at,
      (SELECT COUNT(*)::int FROM public.hicode_chapters ch WHERE ch.material_id = m.id) AS total_chapters,
      (SELECT COUNT(*)::int
       FROM public.hicode_user_progress up
       JOIN public.hicode_chapters ch ON up.chapter_id = ch.id
       WHERE up.user_id = p_user_id AND ch.material_id = m.id AND up.is_completed = true
      ) AS completed_chapters,
      (SELECT COUNT(*)::int
       FROM public.hicode_questions q
       WHERE q.related_id = m.id AND q.question_type = 'FINAL_PRACTICE'
      ) AS final_practice_count,
      EXISTS (
        SELECT 1 FROM public.hicode_material_progress mp
        WHERE mp.user_id = p_user_id AND mp.material_id = m.id AND mp.is_completed = true
      ) AS is_completed
    FROM public.hicode_materials m
    WHERE m.category_id = p_category_id
  ) mats;

  -- 3. Cek Kesiapan Ujian Akhir KHUSUS Bidang ini
  SELECT COUNT(DISTINCT m.id)
  INTO v_required_material_count
  FROM public.hicode_materials m
  WHERE m.category_id = p_category_id
    AND EXISTS (SELECT 1 FROM public.hicode_chapters ch WHERE ch.material_id = m.id);

  SELECT COUNT(DISTINCT mp.material_id)
  INTO v_completed_material_count
  FROM public.hicode_material_progress mp
  JOIN public.hicode_materials m ON mp.material_id = m.id
  WHERE mp.user_id = p_user_id
    AND mp.is_completed = true
    AND m.category_id = p_category_id
    AND EXISTS (SELECT 1 FROM public.hicode_chapters ch WHERE ch.material_id = m.id);

  SELECT NOT EXISTS (
    SELECT 1
    FROM public.hicode_material_progress mp
    JOIN public.hicode_materials m ON mp.material_id = m.id
    JOIN public.hicode_chapters ch ON m.id = ch.material_id
    WHERE mp.user_id = p_user_id
      AND mp.is_completed = true
      AND m.category_id = p_category_id
      AND NOT EXISTS (
        SELECT 1 FROM public.hicode_user_progress up
        WHERE up.user_id = p_user_id AND up.chapter_id = ch.id AND up.is_completed = true
      )
  ) INTO v_all_chapters_done;

  v_materials_are_complete := (v_required_material_count > 0)
                              AND (v_completed_material_count = v_required_material_count)
                              AND v_all_chapters_done;

  SELECT public.check_overall_exam_availability(p_user_id, p_category_id)
  INTO v_can_take_exam_today;

  IF v_can_take_exam_today THEN
    v_next_exam_time := NULL;
  ELSE
    v_next_exam_time := date_trunc('week', now() + interval '1 week');
  END IF;

  SELECT COUNT(*)::int
  INTO v_exam_question_count
  FROM public.hicode_questions q
  WHERE q.related_id = p_category_id
    AND q.question_type = 'OVERALL_EXAM';

  RETURN jsonb_build_object(
    'id', v_cat.id,
    'name', v_cat.name,
    'short_name', v_cat.short_name,
    'description', v_cat.description,
    'icon_url', v_cat.icon_url,
    'border_color', v_cat.border_color,
    'materials', COALESCE(v_materials, '[]'::jsonb),
    'all_materials_complete', v_materials_are_complete,
    'can_take_exam_today', v_can_take_exam_today,
    'next_exam_available_at', v_next_exam_time,
    'exam_question_count', v_exam_question_count
  );
END;
$function$;


-- 3.4 Update get_chapter_list (Tambahkan info is_final_practice_completed untuk Layar 3)
CREATE OR REPLACE FUNCTION public.get_chapter_list(
  p_user_id uuid,
  p_material_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $function$
DECLARE
  material_info jsonb;
  chapters_data jsonb;
  all_chapters_completed boolean;
  final_practice_status text;
  final_practice_question_count INT;
  v_is_final_practice_completed boolean;
BEGIN
  SELECT jsonb_build_object(
    'title', m.title,
    'description', m.description,
    'icon_path', m.image_url
  )
  INTO material_info
  FROM public.hicode_materials m
  WHERE m.id = p_material_id;

  IF material_info IS NULL THEN
    RETURN jsonb_build_object(
      'title', 'Materi Tidak Ditemukan',
      'description', '',
      'icon_path', '',
      'chapters', '[]'::jsonb,
      'final_practice_status', 'locked',
      'final_practice_question_count', 0,
      'is_final_practice_completed', false
    );
  END IF;

  SELECT count(*)::int
  INTO final_practice_question_count
  FROM public.hicode_questions q
  WHERE q.related_id = p_material_id AND q.question_type = 'FINAL_PRACTICE';

  SELECT jsonb_agg(ch_data ORDER BY ch_data.chapter_order)
  INTO chapters_data
  FROM (
    SELECT
      ch.id,
      ch.title,
      ch."order" AS chapter_order,
      COALESCE(
        (SELECT count(*)::text || ' Soal Kuis'
         FROM public.hicode_questions q
         WHERE q.related_id = ch.id AND q.question_type = 'QUIZ'),
        '0 Soal Kuis'
      ) AS details,
      EXISTS(
        SELECT 1 FROM public.hicode_user_progress up_check
        WHERE up_check.chapter_id = ch.id AND up_check.user_id = p_user_id AND up_check.is_completed = true
      ) AS is_completed,
      (
        ch."order" > 1
        AND NOT EXISTS (
          SELECT 1
          FROM public.hicode_chapters ch_prev
          JOIN public.hicode_user_progress up_prev ON ch_prev.id = up_prev.chapter_id
          WHERE ch_prev.material_id = p_material_id
            AND ch_prev."order" = (ch."order" - 1)
            AND up_prev.user_id = p_user_id
            AND up_prev.is_completed = true
        )
      ) AS is_locked
    FROM public.hicode_chapters ch
    WHERE ch.material_id = p_material_id
  ) ch_data;

  SELECT NOT EXISTS (
    SELECT 1
    FROM public.hicode_chapters ch_all
    WHERE ch_all.material_id = p_material_id
      AND NOT EXISTS (
        SELECT 1 FROM public.hicode_user_progress up_all
        WHERE up_all.chapter_id = ch_all.id AND up_all.user_id = p_user_id AND up_all.is_completed = true
      )
  ) INTO all_chapters_completed;

  IF all_chapters_completed AND EXISTS (SELECT 1 FROM public.hicode_chapters WHERE material_id = p_material_id) THEN
    final_practice_status := 'unlocked';
  ELSE
    final_practice_status := 'locked';
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM public.hicode_material_progress mp
    WHERE mp.user_id = p_user_id AND mp.material_id = p_material_id AND mp.is_completed = true
  ) INTO v_is_final_practice_completed;

  RETURN material_info || jsonb_build_object(
    'chapters', COALESCE(chapters_data, '[]'::jsonb),
    'final_practice_status', final_practice_status,
    'final_practice_question_count', final_practice_question_count,
    'is_final_practice_completed', v_is_final_practice_completed
  );
END;
$function$;


-- 3.5 Update get_hicode_questions (Batasi maksimal 30 soal acak jika OVERALL_EXAM memiliki >30 soal di bank)
CREATE OR REPLACE FUNCTION public.get_hicode_questions(
  p_related_id uuid,
  p_question_type text
)
RETURNS SETOF hicode_question_with_options_type
LANGUAGE plpgsql
STABLE SECURITY DEFINER
AS $function$
BEGIN
  RETURN QUERY
  SELECT
    q.id,
    q.question_text,
    q.image_url,
    ARRAY(
      SELECT ROW(o.id, o.option_text, o.image_url)::hicode_option_type
      FROM public.hicode_options o
      WHERE o.question_id = q.id
      ORDER BY random()
    ) AS options
  FROM public.hicode_questions q
  WHERE q.related_id = p_related_id
    AND q.question_type = p_question_type
  ORDER BY random()
  LIMIT CASE WHEN p_question_type = 'OVERALL_EXAM' THEN 30 ELSE 1000 END;
END;
$function$;


-- 3.6 Update submit_hicode_answers (Mendukung Ujian Akhir per Bidang berbasis category_id)
DROP FUNCTION IF EXISTS public.submit_hicode_answers(uuid, jsonb);

CREATE OR REPLACE FUNCTION public.submit_hicode_answers(
  p_user_id uuid,
  p_answers jsonb,
  p_time_taken_seconds integer DEFAULT NULL::integer
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
AS $function$
DECLARE
  answer_data jsonb;
  question_id_uuid uuid;
  option_id_uuid uuid;
  correct_option_id uuid;
  question_difficulty text;
  total_score INT := 0;
  correct_count INT := 0;
  question_count_submitted INT := 0;
  first_question_related_id uuid := NULL;
  first_question_type text := NULL;
  current_material_id uuid := NULL;
  v_exam_category_id uuid := NULL;
  existing_leaderboard RECORD;
  total_questions_in_quiz INT := 0;
BEGIN
  IF jsonb_typeof(p_answers) <> 'array' THEN
    RAISE EXCEPTION 'Invalid format for p_answers. Expected JSON array.';
  END IF;

  question_count_submitted := jsonb_array_length(p_answers);

  FOR answer_data IN SELECT * FROM jsonb_array_elements(p_answers)
  LOOP
    question_id_uuid := (answer_data->>'questionId')::uuid;
    option_id_uuid := (answer_data->>'optionId')::uuid;

    SELECT o.id, q.difficulty
    INTO correct_option_id, question_difficulty
    FROM public.hicode_options o
    JOIN public.hicode_questions q ON o.question_id = q.id
    WHERE o.question_id = question_id_uuid AND o.is_correct = true
    LIMIT 1;

    IF first_question_type IS NULL THEN
      SELECT
        q.related_id,
        q.question_type,
        CASE WHEN q.question_type = 'FINAL_PRACTICE' THEN q.related_id ELSE NULL END
      INTO first_question_related_id, first_question_type, current_material_id
      FROM public.hicode_questions q
      WHERE q.id = question_id_uuid
      LIMIT 1;
    END IF;

    IF option_id_uuid = correct_option_id THEN
      correct_count := correct_count + 1;
      CASE question_difficulty
        WHEN 'Mudah' THEN total_score := total_score + 5;
        WHEN 'Menengah' THEN total_score := total_score + 10;
        WHEN 'Sulit' THEN total_score := total_score + 15;
        ELSE total_score := total_score + 0;
      END CASE;
    END IF;
  END LOOP;

  IF first_question_type IS NOT NULL THEN
    SELECT count(*)::int
    INTO total_questions_in_quiz
    FROM public.hicode_questions q
    WHERE q.related_id = first_question_related_id
      AND q.question_type = first_question_type;

    IF first_question_type = 'OVERALL_EXAM' THEN
      total_questions_in_quiz := LEAST(total_questions_in_quiz, 30);
    END IF;
  END IF;

  IF question_count_submitted = 0 AND total_questions_in_quiz > 0 THEN
    RAISE EXCEPTION 'Anda harus menjawab setidaknya satu soal.';
  END IF;

  -- 1. KUIS CHAPTER ('QUIZ')
  IF first_question_type = 'QUIZ' AND first_question_related_id IS NOT NULL THEN
    IF total_questions_in_quiz > 0 AND correct_count = total_questions_in_quiz THEN
      INSERT INTO public.hicode_user_progress (user_id, chapter_id, is_completed, completed_at, has_reached_bottom)
      VALUES (p_user_id, first_question_related_id, true, now(), true)
      ON CONFLICT (user_id, chapter_id) DO UPDATE
      SET is_completed = true,
          completed_at = now(),
          has_reached_bottom = true;
    END IF;

  -- 2. LATIHAN FINAL MATERI ('FINAL_PRACTICE')
  ELSIF first_question_type = 'FINAL_PRACTICE' AND current_material_id IS NOT NULL THEN
    IF total_questions_in_quiz > 0 AND (correct_count::decimal / total_questions_in_quiz::decimal) >= 0.6 THEN
      INSERT INTO public.hicode_material_progress (user_id, material_id, is_completed, completed_at)
      VALUES (p_user_id, current_material_id, true, now())
      ON CONFLICT (user_id, material_id) DO UPDATE
      SET is_completed = true,
          completed_at = now();
    END IF;

  -- 3. UJIAN AKHIR BIDANG ('OVERALL_EXAM')
  ELSIF first_question_type = 'OVERALL_EXAM' THEN
    IF p_time_taken_seconds IS NULL OR p_time_taken_seconds <= 0 THEN
      RAISE EXCEPTION 'Waktu pengerjaan (p_time_taken_seconds) harus valid untuk Ujian Akhir.';
    END IF;

    -- Jika related_id adalah UUID bidang (bukan dummy 00000000-...), simpan ke bidang tersebut
    IF first_question_related_id IS NOT NULL
       AND first_question_related_id <> '00000000-0000-0000-0000-000000000000'::uuid
       AND EXISTS (SELECT 1 FROM public.hicode_categories c WHERE c.id = first_question_related_id)
    THEN
      v_exam_category_id := first_question_related_id;
    ELSE
      v_exam_category_id := NULL;
    END IF;

    SELECT *
    INTO existing_leaderboard
    FROM public.hicode_leaderboard lb
    WHERE lb.user_id = p_user_id
      AND lb.category_id IS NOT DISTINCT FROM v_exam_category_id
    LIMIT 1;

    IF NOT FOUND THEN
      INSERT INTO public.hicode_leaderboard (user_id, category_id, highest_score, fastest_time_seconds, last_exam_timestamp)
      VALUES (p_user_id, v_exam_category_id, total_score, p_time_taken_seconds, now());
    ELSE
      IF total_score > existing_leaderboard.highest_score OR
         (total_score = existing_leaderboard.highest_score AND p_time_taken_seconds < existing_leaderboard.fastest_time_seconds)
      THEN
        UPDATE public.hicode_leaderboard
        SET highest_score = total_score,
            fastest_time_seconds = p_time_taken_seconds,
            last_exam_timestamp = now()
        WHERE id = existing_leaderboard.id;
      ELSE
        UPDATE public.hicode_leaderboard
        SET last_exam_timestamp = now()
        WHERE id = existing_leaderboard.id;
      END IF;
    END IF;
  END IF;

  RETURN jsonb_build_object(
    'score', total_score,
    'correct_count', correct_count,
    'total_questions', total_questions_in_quiz
  );
END;
$function$;


-- 3.7 Update get_leaderboard (Mendukung Filter per Bidang p_category_id + kompatibel 1 argumen)
DROP FUNCTION IF EXISTS public.get_leaderboard(text);
DROP FUNCTION IF EXISTS public.get_leaderboard(text, uuid);

CREATE OR REPLACE FUNCTION public.get_leaderboard(
  p_filter text DEFAULT 'all'::text,
  p_category_id uuid DEFAULT NULL::uuid
)
RETURNS TABLE(
  rank bigint,
  user_id uuid,
  username text,
  full_name text,
  profile_url text,
  highest_score integer,
  fastest_time_seconds integer,
  last_exam_timestamp timestamp with time zone
)
LANGUAGE plpgsql
STABLE SECURITY DEFINER
AS $function$
BEGIN
  RETURN QUERY
  SELECT
    RANK() OVER (ORDER BY lb.highest_score DESC, lb.fastest_time_seconds ASC) AS rank,
    u.id AS user_id,
    u.username,
    u.full_name,
    COALESCE(u.profile_url, au.raw_user_meta_data->>'avatar_url') AS profile_url,
    lb.highest_score,
    lb.fastest_time_seconds,
    lb.last_exam_timestamp
  FROM public.hicode_leaderboard lb
  JOIN public.users u ON lb.user_id = u.id
  LEFT JOIN auth.users au ON u.auth_id = au.id
  WHERE
    (
      (p_category_id IS NOT NULL AND lb.category_id = p_category_id)
      OR (p_category_id IS NULL AND lb.category_id IS NULL)
    )
    AND (
      CASE
        WHEN p_filter = 'weekly' THEN lb.last_exam_timestamp >= date_trunc('week', now())
        ELSE true
      END
    )
  ORDER BY
    RANK() OVER (ORDER BY lb.highest_score DESC, lb.fastest_time_seconds ASC) ASC,
    lb.last_exam_timestamp DESC
  LIMIT 100;
END;
$function$;


-- ============================================================================
-- BAGIAN 4: STORED PROCEDURES / RPC UNTUK ADMIN PANEL (HICODE V2)
-- ============================================================================

-- 4.1 Get Categories (Sertakan short_name, description, border_color, order)
DROP FUNCTION IF EXISTS public.get_hicode_categories();

CREATE OR REPLACE FUNCTION public.get_hicode_categories()
RETURNS TABLE(
  id uuid,
  name text,
  short_name text,
  description text,
  border_color text,
  icon_url text,
  "order" smallint
)
LANGUAGE sql
STABLE
AS $function$
  SELECT
    c.id,
    c.name,
    COALESCE(NULLIF(c.short_name, ''), c.name) AS short_name,
    COALESCE(c.description, '') AS description,
    COALESCE(c.border_color, '#0175C8') AS border_color,
    COALESCE(c.icon_url, '') AS icon_url,
    COALESCE(c."order", 0::smallint) AS "order"
  FROM public.hicode_categories c
  ORDER BY c."order" ASC, c.created_at ASC;
$function$;


-- 4.2 Create & Update Category (Mendukung atribut baru dengan parameter DEFAULT agar backward-compatible)
DROP FUNCTION IF EXISTS public.create_hicode_category(text, text);
DROP FUNCTION IF EXISTS public.create_hicode_category(text, text, text, text, text, smallint);

CREATE OR REPLACE FUNCTION public.create_hicode_category(
  p_name text,
  p_icon_url text DEFAULT ''::text,
  p_description text DEFAULT ''::text,
  p_border_color text DEFAULT '#0175C8'::text,
  p_short_name text DEFAULT NULL::text,
  p_order smallint DEFAULT NULL::smallint
)
RETURNS void
LANGUAGE plpgsql
AS $function$
DECLARE
  v_order smallint;
BEGIN
  IF p_order IS NULL THEN
    SELECT COALESCE(MAX("order"), 0) + 1 INTO v_order FROM public.hicode_categories;
  ELSE
    v_order := p_order;
  END IF;

  INSERT INTO public.hicode_categories (name, short_name, description, border_color, icon_url, "order")
  VALUES (
    p_name,
    COALESCE(NULLIF(TRIM(p_short_name), ''), p_name),
    COALESCE(p_description, ''),
    COALESCE(NULLIF(TRIM(p_border_color), ''), '#0175C8'),
    COALESCE(p_icon_url, ''),
    v_order
  );
END;
$function$;


DROP FUNCTION IF EXISTS public.update_hicode_category(uuid, text, text);
DROP FUNCTION IF EXISTS public.update_hicode_category(uuid, text, text, text, text, text, smallint);

CREATE OR REPLACE FUNCTION public.update_hicode_category(
  p_id uuid,
  p_name text,
  p_icon_url text DEFAULT NULL::text,
  p_description text DEFAULT NULL::text,
  p_border_color text DEFAULT NULL::text,
  p_short_name text DEFAULT NULL::text,
  p_order smallint DEFAULT NULL::smallint
)
RETURNS void
LANGUAGE plpgsql
AS $function$
BEGIN
  UPDATE public.hicode_categories
  SET
    name         = COALESCE(p_name, name),
    icon_url     = COALESCE(p_icon_url, icon_url),
    description  = COALESCE(p_description, description),
    border_color = COALESCE(NULLIF(TRIM(p_border_color), ''), border_color),
    short_name   = COALESCE(NULLIF(TRIM(p_short_name), ''), short_name),
    "order"      = COALESCE(p_order, "order")
  WHERE id = p_id;
END;
$function$;


-- 4.3 Get Admin Materials (Sertakan category_id & order, mendukung filter per bidang)
DROP FUNCTION IF EXISTS public.get_admin_hicode_materials();
DROP FUNCTION IF EXISTS public.get_admin_hicode_materials(uuid);

CREATE OR REPLACE FUNCTION public.get_admin_hicode_materials(
  p_category_id uuid DEFAULT NULL::uuid
)
RETURNS TABLE(
  id uuid,
  category_id uuid,
  title text,
  category_name text,
  "order" smallint,
  chapter_count bigint
)
LANGUAGE sql
STABLE
AS $function$
  SELECT
    m.id,
    m.category_id,
    m.title,
    c.name AS category_name,
    COALESCE(m."order", 0::smallint) AS "order",
    (SELECT count(*) FROM public.hicode_chapters ch WHERE ch.material_id = m.id) AS chapter_count
  FROM public.hicode_materials m
  LEFT JOIN public.hicode_categories c ON m.category_id = c.id
  WHERE (p_category_id IS NULL OR m.category_id = p_category_id)
  ORDER BY COALESCE(c."order", 999) ASC, COALESCE(m."order", 999) ASC, m.created_at ASC;
$function$;


-- 4.4 Create & Update Material (Mendukung p_order otomatis maupun manual)
DROP FUNCTION IF EXISTS public.create_hicode_material(uuid, text, text, text, text);
DROP FUNCTION IF EXISTS public.create_hicode_material(uuid, text, text, text, text, smallint);

CREATE OR REPLACE FUNCTION public.create_hicode_material(
  p_category_id uuid,
  p_title text,
  p_description text,
  p_image_url text,
  p_border_color text,
  p_order smallint DEFAULT NULL::smallint
)
RETURNS void
LANGUAGE plpgsql
AS $function$
DECLARE
  v_order smallint;
BEGIN
  IF p_order IS NULL THEN
    SELECT COALESCE(MAX("order"), 0) + 1
    INTO v_order
    FROM public.hicode_materials
    WHERE category_id = p_category_id;
  ELSE
    v_order := p_order;
  END IF;

  INSERT INTO public.hicode_materials (category_id, title, description, image_url, border_color, "order")
  VALUES (p_category_id, p_title, p_description, p_image_url, p_border_color, v_order);
END;
$function$;


DROP FUNCTION IF EXISTS public.update_hicode_material(uuid, uuid, text, text, text, text);
DROP FUNCTION IF EXISTS public.update_hicode_material(uuid, uuid, text, text, text, text, smallint);

CREATE OR REPLACE FUNCTION public.update_hicode_material(
  p_id uuid,
  p_category_id uuid,
  p_title text,
  p_description text,
  p_image_url text,
  p_border_color text,
  p_order smallint DEFAULT NULL::smallint
)
RETURNS void
LANGUAGE plpgsql
AS $function$
BEGIN
  UPDATE public.hicode_materials
  SET
    category_id  = p_category_id,
    title        = p_title,
    description  = p_description,
    image_url    = COALESCE(p_image_url, image_url),
    border_color = p_border_color,
    "order"      = COALESCE(p_order, "order")
  WHERE id = p_id;
END;
$function$;


-- 4.5 Dropdown Materi untuk Admin Question Bank (Sertakan category_id untuk filter bertingkat)
DROP FUNCTION IF EXISTS public.get_all_materials_for_admin();

CREATE OR REPLACE FUNCTION public.get_all_materials_for_admin()
RETURNS TABLE(id uuid, title text, category_id uuid)
LANGUAGE sql
STABLE SECURITY DEFINER
AS $function$
  SELECT m.id, m.title, m.category_id
  FROM public.hicode_materials m
  LEFT JOIN public.hicode_categories c ON m.category_id = c.id
  ORDER BY COALESCE(c."order", 999) ASC, COALESCE(m."order", 999) ASC, m.title ASC;
$function$;


-- 4.6 Get Questions Admin (Satukan semua overload lama + tampilkan nama Bidang untuk OVERALL_EXAM + filter bidang)
DROP FUNCTION IF EXISTS public.get_hicode_questions_admin(integer, integer);
DROP FUNCTION IF EXISTS public.get_hicode_questions_admin(integer, integer, text);
DROP FUNCTION IF EXISTS public.get_hicode_questions_admin(integer, integer, text, uuid);
DROP FUNCTION IF EXISTS public.get_hicode_questions_admin(integer, integer, text, uuid, uuid);

CREATE OR REPLACE FUNCTION public.get_hicode_questions_admin(
  p_limit integer DEFAULT 50,
  p_offset integer DEFAULT 0,
  p_question_type text DEFAULT NULL::text,
  p_related_id uuid DEFAULT NULL::uuid,
  p_category_id uuid DEFAULT NULL::uuid
)
RETURNS TABLE(
  id uuid,
  question_text text,
  question_type text,
  difficulty text,
  related_id uuid,
  related_title text,
  option_count integer,
  created_at timestamp with time zone
)
LANGUAGE sql
STABLE SECURITY DEFINER
AS $function$
  SELECT
    q.id,
    q.question_text,
    q.question_type,
    q.difficulty,
    q.related_id,
    COALESCE(
      (SELECT ch.title FROM public.hicode_chapters ch WHERE ch.id = q.related_id AND q.question_type = 'QUIZ'),
      (SELECT m.title FROM public.hicode_materials m WHERE m.id = q.related_id AND q.question_type = 'FINAL_PRACTICE'),
      (SELECT 'Ujian Akhir: ' || c.name FROM public.hicode_categories c WHERE c.id = q.related_id AND q.question_type = 'OVERALL_EXAM'),
      'Ujian Akhir (Legacy)'
    ) AS related_title,
    (SELECT count(*) FROM public.hicode_options opt WHERE opt.question_id = q.id)::int AS option_count,
    q.created_at
  FROM public.hicode_questions q
  WHERE
    (p_question_type IS NULL OR q.question_type = p_question_type)
    AND (p_related_id IS NULL OR q.related_id = p_related_id)
    AND (
      p_category_id IS NULL
      OR (q.question_type = 'OVERALL_EXAM' AND q.related_id = p_category_id)
      OR (q.question_type = 'FINAL_PRACTICE' AND EXISTS (
        SELECT 1 FROM public.hicode_materials m WHERE m.id = q.related_id AND m.category_id = p_category_id
      ))
      OR (q.question_type = 'QUIZ' AND EXISTS (
        SELECT 1 FROM public.hicode_chapters ch
        JOIN public.hicode_materials m ON ch.material_id = m.id
        WHERE ch.id = q.related_id AND m.category_id = p_category_id
      ))
    )
  ORDER BY q.created_at DESC
  LIMIT p_limit
  OFFSET p_offset;
$function$;

COMMIT;

-- ============================================================================
-- VERIFIKASI OTOMATIS HASIL MIGRASI (Tampil di tab Results setelah di-Run)
-- ============================================================================
SELECT
  c."order" AS urutan_bidang,
  c.name AS nama_bidang,
  c.short_name AS label_ikon,
  c.border_color AS warna_tema,
  COUNT(m.id) AS jumlah_materi,
  STRING_AGG(m.title, ', ' ORDER BY m."order") AS daftar_materi
FROM public.hicode_categories c
LEFT JOIN public.hicode_materials m ON m.category_id = c.id
GROUP BY c.id, c."order", c.name, c.short_name, c.border_color
ORDER BY c."order";

