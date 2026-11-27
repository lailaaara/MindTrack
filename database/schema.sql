-- ========================================================
-- MindTrack Database Schema for Supabase PostgreSQL
-- Aplikasi Pelacak Pola Konsentrasi dan Kebiasaan Produktivitas
-- Tugas Akhir Praktikum Pemrograman Perangkat Bergerak (PPB)
-- ========================================================

-- 1. Enable UUID Extension
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 2. Drop existing tables if re-running migration
DROP TABLE IF EXISTS habit_logs CASCADE;
DROP TABLE IF EXISTS habits CASCADE;
DROP TABLE IF EXISTS focus_sessions CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- 3. Table: users
-- Menyimpan informasi profil pengguna
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    avatar_url TEXT,
    bio TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 4. Table: focus_sessions
-- Menyimpan riwayat sesi konsentrasi pengguna
CREATE TABLE focus_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    activity_name VARCHAR(150) NOT NULL,
    start_time TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    end_time TIMESTAMPTZ,
    duration_minutes INTEGER NOT NULL DEFAULT 0,
    target_duration_minutes INTEGER DEFAULT 25,
    concentration_level INTEGER NOT NULL CHECK (concentration_level BETWEEN 1 AND 5),
    notes TEXT,
    status VARCHAR(20) NOT NULL DEFAULT 'completed' CHECK (status IN ('completed', 'interrupted', 'in_progress')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 5. Table: habits
-- Menyimpan daftar kebiasaan produktif yang dibangun pengguna
CREATE TABLE habits (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(150) NOT NULL,
    description TEXT,
    target_count INTEGER NOT NULL DEFAULT 1,
    frequency VARCHAR(20) NOT NULL DEFAULT 'daily' CHECK (frequency IN ('daily', 'weekly')),
    category VARCHAR(50) DEFAULT 'General',
    color VARCHAR(20) DEFAULT '#0A2540',
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now())
);

-- 6. Table: habit_logs
-- Menyimpan riwayat pencatatan penyelesaian kebiasaan per hari
CREATE TABLE habit_logs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    habit_id UUID NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    log_date DATE NOT NULL DEFAULT CURRENT_DATE,
    completed_count INTEGER NOT NULL DEFAULT 1,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('utc'::text, now()),
    CONSTRAINT unique_habit_per_day UNIQUE (habit_id, log_date)
);

-- 7. Indexes untuk meningkatkan performa query
CREATE INDEX idx_focus_sessions_user_id ON focus_sessions(user_id);
CREATE INDEX idx_focus_sessions_start_time ON focus_sessions(start_time DESC);
CREATE INDEX idx_habits_user_id ON habits(user_id);
CREATE INDEX idx_habit_logs_user_date ON habit_logs(user_id, log_date);
CREATE INDEX idx_habit_logs_habit_id ON habit_logs(habit_id);

-- 8. Row Level Security (RLS) Enablement
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE focus_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE habits ENABLE ROW LEVEL SECURITY;
ALTER TABLE habit_logs ENABLE ROW LEVEL SECURITY;

-- Policy akses data
CREATE POLICY "Allow all access to users" ON users FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to focus_sessions" ON focus_sessions FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to habits" ON habits FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to habit_logs" ON habit_logs FOR ALL USING (true) WITH CHECK (true);

-- 9. Trigger untuk memperbarui kolom updated_at secara otomatis
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = timezone('utc'::text, now());
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_modtime
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_focus_sessions_modtime
    BEFORE UPDATE ON focus_sessions
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_habits_modtime
    BEFORE UPDATE ON habits
    FOR EACH ROW EXECUTE FUNCTION update_modified_column();

-- ========================================================
-- SEED DATA (Default User & Contoh Data Awal untuk Praktikum)
-- ========================================================

-- Insert Default Demo User
INSERT INTO users (id, name, email, avatar_url, bio)
VALUES (
    '00000000-0000-0000-0000-000000000001',
    'Mahasiswa PPB',
    'mahasiswa@mindtrack.app',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=250&q=80',
    'Pelajar fokus & pembelajar aktif yang sedang membangun kebiasaan produktif.'
) ON CONFLICT (id) DO NOTHING;

-- Insert Seed Habits
INSERT INTO habits (id, user_id, title, description, target_count, frequency, category, color)
VALUES
    ('11111111-1111-1111-1111-111111111101', '00000000-0000-0000-0000-000000000001', 'Belajar Pemrograman Dart & Flutter', 'Mengerjakan modul praktikum PPB dan eksplorasi widget', 1, 'daily', 'Belajar', '#0A2540'),
    ('11111111-1111-1111-1111-111111111102', '00000000-0000-0000-0000-000000000001', 'Membaca Buku 20 Halaman', 'Membaca buku non-fiksi atau pengembangan diri', 1, 'daily', 'Edukasi', '#0E7490'),
    ('11111111-1111-1111-1111-111111111103', '00000000-0000-0000-0000-000000000001', 'Olahraga Pagi / Jogging', 'Latihan fisik ringan agar tubuh tetap bugar', 1, 'daily', 'Kesehatan', '#059669'),
    ('11111111-1111-1111-1111-111111111104', '00000000-0000-0000-0000-000000000001', 'Mengerjakan Tugas Kuliah', 'Menyelesaikan laporan dan review materi mingguan', 1, 'daily', 'Akademik', '#7C3AED')
ON CONFLICT (id) DO NOTHING;

-- Insert Seed Focus Sessions
INSERT INTO focus_sessions (id, user_id, activity_name, start_time, end_time, duration_minutes, target_duration_minutes, concentration_level, notes, status)
VALUES
    ('22222222-2222-2222-2222-222222222201', '00000000-0000-0000-0000-000000000001', 'Slicing UI Home MindTrack', timezone('utc'::text, now() - INTERVAL '2 hours'), timezone('utc'::text, now() - INTERVAL '1 hours' - INTERVAL '15 minutes'), 45, 45, 5, 'Fokus sangat baik, widget selesai diimplementasikan tanpa kendala.', 'completed'),
    ('22222222-2222-2222-2222-222222222202', '00000000-0000-0000-0000-000000000001', 'Membaca Dokumentasi Express & Supabase', timezone('utc'::text, now() - INTERVAL '1 day' + INTERVAL '2 hours'), timezone('utc'::text, now() - INTERVAL '1 day' + INTERVAL '2 hours' + INTERVAL '30 minutes'), 30, 30, 4, 'Memahami konsep query Supabase JS dan pembuatan endpoint REST API.', 'completed'),
    ('22222222-2222-2222-2222-222222222203', '00000000-0000-0000-0000-000000000001', 'Studi Mandiri Algoritma & Struktur Data', timezone('utc'::text, now() - INTERVAL '2 days'), timezone('utc'::text, now() - INTERVAL '2 days' + INTERVAL '50 minutes'), 50, 60, 4, 'Mempelajari tree traversal dan hashing.', 'completed'),
    ('22222222-2222-2222-2222-222222222204', '00000000-0000-0000-0000-000000000001', 'Menulis Laporan Praktikum PPB', timezone('utc'::text, now() - INTERVAL '3 days'), timezone('utc'::text, now() - INTERVAL '3 days' + INTERVAL '25 minutes'), 25, 25, 3, 'Sedikit terdistraksi notifikasi smartphone, namun sesi selesai.', 'completed')
ON CONFLICT (id) DO NOTHING;

-- Insert Seed Habit Logs
INSERT INTO habit_logs (habit_id, user_id, log_date, completed_count, notes)
VALUES
    ('11111111-1111-1111-1111-111111111101', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, 1, 'Selesai setup project awal'),
    ('11111111-1111-1111-1111-111111111102', '00000000-0000-0000-0000-000000000001', CURRENT_DATE, 1, 'Bab 3 selesai dibaca'),
    ('11111111-1111-1111-1111-111111111101', '00000000-0000-0000-0000-000000000001', CURRENT_DATE - 1, 1, 'Belajar state management'),
    ('11111111-1111-1111-1111-111111111103', '00000000-0000-0000-0000-000000000001', CURRENT_DATE - 1, 1, 'Lari 3 km di lapangan')
ON CONFLICT (habit_id, log_date) DO NOTHING;
