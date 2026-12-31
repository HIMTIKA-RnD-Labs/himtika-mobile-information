-- =============================================================================
-- Schema & Storage Bucket untuk Fitur User Profile & Portfolio HIMFO
-- Idempotent: aman dijalankan berulang kali di Supabase SQL Editor (DEV / PROD)
-- =============================================================================

-- 1. Tambah kolom bio & interests pada public.users
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS bio TEXT;
ALTER TABLE public.users ADD COLUMN IF NOT EXISTS interests TEXT[] NOT NULL DEFAULT '{}';

-- 2. Tabel Portfolio User
CREATE TABLE IF NOT EXISTS public.user_portfolios (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT NOT NULL DEFAULT '',
    image_urls JSONB NOT NULL DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT timezone('utc'::text, now())
);

CREATE INDEX IF NOT EXISTS idx_user_portfolios_user_created
    ON public.user_portfolios (user_id, created_at DESC);

-- 3. Tabel Like Portfolio (1 user hanya bisa like 1 kali per postingan)
CREATE TABLE IF NOT EXISTS public.user_portfolio_likes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    portfolio_id UUID NOT NULL REFERENCES public.user_portfolios(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT uq_user_portfolio_likes UNIQUE (portfolio_id, user_id)
);

CREATE INDEX IF NOT EXISTS idx_user_portfolio_likes_portfolio
    ON public.user_portfolio_likes (portfolio_id);

CREATE INDEX IF NOT EXISTS idx_user_portfolio_likes_user
    ON public.user_portfolio_likes (user_id);

-- 4. Row Level Security (RLS)
ALTER TABLE public.user_portfolios ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_portfolio_likes ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Public Read User Portfolios" ON public.user_portfolios;
DROP POLICY IF EXISTS "Owner Insert User Portfolios" ON public.user_portfolios;
DROP POLICY IF EXISTS "Owner Update User Portfolios" ON public.user_portfolios;
DROP POLICY IF EXISTS "Owner Delete User Portfolios" ON public.user_portfolios;

CREATE POLICY "Public Read User Portfolios" ON public.user_portfolios
    FOR SELECT USING (true);

CREATE POLICY "Owner Insert User Portfolios" ON public.user_portfolios
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.users u
            WHERE u.id = user_portfolios.user_id AND u.auth_id = auth.uid()
        )
    );

CREATE POLICY "Owner Update User Portfolios" ON public.user_portfolios
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM public.users u
            WHERE u.id = user_portfolios.user_id AND u.auth_id = auth.uid()
        )
    )
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.users u
            WHERE u.id = user_portfolios.user_id AND u.auth_id = auth.uid()
        )
    );

CREATE POLICY "Owner Delete User Portfolios" ON public.user_portfolios
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM public.users u
            WHERE u.id = user_portfolios.user_id AND u.auth_id = auth.uid()
        )
    );

DROP POLICY IF EXISTS "Public Read Portfolio Likes" ON public.user_portfolio_likes;
DROP POLICY IF EXISTS "Owner Insert Portfolio Likes" ON public.user_portfolio_likes;
DROP POLICY IF EXISTS "Owner Delete Portfolio Likes" ON public.user_portfolio_likes;

CREATE POLICY "Public Read Portfolio Likes" ON public.user_portfolio_likes
    FOR SELECT USING (true);

CREATE POLICY "Owner Insert Portfolio Likes" ON public.user_portfolio_likes
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.users u
            WHERE u.id = user_portfolio_likes.user_id AND u.auth_id = auth.uid()
        )
    );

CREATE POLICY "Owner Delete Portfolio Likes" ON public.user_portfolio_likes
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM public.users u
            WHERE u.id = user_portfolio_likes.user_id AND u.auth_id = auth.uid()
        )
    );

-- 5. Storage Bucket untuk Foto Profil & Gambar Portfolio
INSERT INTO storage.buckets (id, name, public)
VALUES ('profile-assets', 'profile-assets', true)
ON CONFLICT (id) DO UPDATE SET public = true;

DROP POLICY IF EXISTS "Public Read Profile Assets" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated Upload Profile Assets" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated Update Profile Assets" ON storage.objects;
DROP POLICY IF EXISTS "Authenticated Delete Profile Assets" ON storage.objects;

CREATE POLICY "Public Read Profile Assets" ON storage.objects
    FOR SELECT USING (bucket_id = 'profile-assets');

CREATE POLICY "Authenticated Upload Profile Assets" ON storage.objects
    FOR INSERT WITH CHECK (bucket_id = 'profile-assets' AND auth.role() = 'authenticated');

CREATE POLICY "Authenticated Update Profile Assets" ON storage.objects
    FOR UPDATE USING (bucket_id = 'profile-assets' AND auth.role() = 'authenticated');

CREATE POLICY "Authenticated Delete Profile Assets" ON storage.objects
    FOR DELETE USING (bucket_id = 'profile-assets' AND auth.role() = 'authenticated');
