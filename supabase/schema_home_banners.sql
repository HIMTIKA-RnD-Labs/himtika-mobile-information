-- =============================================================================
-- Schema & Storage Bucket untuk Manajemen Banner Beranda HIMFO
-- Idempotent: aman dijalankan berulang kali di Supabase SQL Editor
-- =============================================================================

CREATE TABLE IF NOT EXISTS public.home_banners (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL DEFAULT '',
    subtitle TEXT,
    image_url TEXT NOT NULL,
    link_url TEXT,
    "order" INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now())
);

-- Migrasi aman jika tabel home_banners sudah pernah dibuat sebelumnya
ALTER TABLE public.home_banners ADD COLUMN IF NOT EXISTS title TEXT NOT NULL DEFAULT '';
ALTER TABLE public.home_banners ADD COLUMN IF NOT EXISTS subtitle TEXT;
ALTER TABLE public.home_banners ADD COLUMN IF NOT EXISTS image_url TEXT NOT NULL DEFAULT '';
ALTER TABLE public.home_banners ADD COLUMN IF NOT EXISTS link_url TEXT;
ALTER TABLE public.home_banners ADD COLUMN IF NOT EXISTS "order" INT NOT NULL DEFAULT 0;
ALTER TABLE public.home_banners ADD COLUMN IF NOT EXISTS created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now());
ALTER TABLE public.home_banners ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now());

CREATE INDEX IF NOT EXISTS idx_home_banners_order ON public.home_banners ("order");

-- Row Level Security
ALTER TABLE public.home_banners ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public Read Home Banners" ON public.home_banners;
DROP POLICY IF EXISTS "Admin All Access Home Banners" ON public.home_banners;

CREATE POLICY "Public Read Home Banners" ON public.home_banners
    FOR SELECT USING (true);

CREATE POLICY "Admin All Access Home Banners" ON public.home_banners
    FOR ALL
    USING (auth.role() = 'authenticated')
    WITH CHECK (auth.role() = 'authenticated');

-- ==================== STORAGE BUCKET ====================
INSERT INTO storage.buckets (id, name, public)
VALUES ('home-banners', 'home-banners', true)
ON CONFLICT (id) DO UPDATE SET public = true;

DROP POLICY IF EXISTS "Public Read Home Banners Assets" ON storage.objects;
DROP POLICY IF EXISTS "Admin Upload Home Banners Assets" ON storage.objects;
DROP POLICY IF EXISTS "Admin Update Home Banners Assets" ON storage.objects;
DROP POLICY IF EXISTS "Admin Delete Home Banners Assets" ON storage.objects;

CREATE POLICY "Public Read Home Banners Assets" ON storage.objects
    FOR SELECT USING (bucket_id = 'home-banners');

CREATE POLICY "Admin Upload Home Banners Assets" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'home-banners' AND auth.role() = 'authenticated');

CREATE POLICY "Admin Update Home Banners Assets" ON storage.objects
    FOR UPDATE USING (bucket_id = 'home-banners' AND auth.role() = 'authenticated');

CREATE POLICY "Admin Delete Home Banners Assets" ON storage.objects
    FOR DELETE USING (bucket_id = 'home-banners' AND auth.role() = 'authenticated');
