# MindTrack — Pelacak Pola Konsentrasi dan Kebiasaan Produktivitas

MindTrack adalah aplikasi mobile berbasis **Flutter** dan **Node.js Express** yang dirancang untuk membantu mahasiswa dan profesional mencatat sesi konsentrasi, memantau pola produktivitas harian, serta membangun kebiasaan positif secara konsisten.

Proyek ini dibangun sebagai **Tugas Akhir Praktikum Pemrograman Perangkat Bergerak (PPB)**.

---

## 1. Fitur Utama Aplikasi

1. **Dashboard / Home**:
   - Sapaan dinamis kepada pengguna.
   - Ringkasan total durasi fokus dan jumlah sesi hari ini.
   - Progress bar pencapaian kebiasaan harian.
   - Akses cepat untuk memulai sesi fokus dan melihat statistik.
   - Daftar 3 aktivitas sesi fokus terakhir.
2. **Focus Timer**:
   - Pemilihan target durasi fokus (15, 25, 30, 45, 60 menit) dan penamaan aktivitas.
   - Perhitungan waktu akurat berbasis selisih timestamp sistem (`start_time`), tidak terganggu saat aplikasi beralih ke background atau layar terkunci.
   - Kontrol Mulai, Jeda, Lanjut, Reset, dan Selesaikan.
   - Dialog penilaian konsentrasi subjektif (skala 1–5 bintang) dan catatan refleksi pasca-sesi.
   - Data otomatis tersimpan ke database melalui RESTful API.
3. **Focus Sessions (List & Detail)**:
   - Daftar riwayat sesi fokus dengan status, tanggal, durasi, dan rating konsentrasi.
   - Halaman detail lengkap sesi fokus berdasarkan UUID.
   - Fitur hapus sesi fokus dari database.
4. **Habit Tracker (List & Detail)**:
   - Manajemen CRUD kebiasaan (Create, Read, Update, Delete).
   - *Quick checklist toggle* untuk mencatat penyelesaian kebiasaan hari ini secara instan (*optimistic UI*).
   - Halaman detail kebiasaan per ID yang menampilkan deskripsi, target harian, dan riwayat log tanggal penyelesaian.
5. **Productivity Statistics**:
   - Visualisasi analitik data aktual dari database (bukan angka statis).
   - Total durasi fokus kumulatif, rata-rata durasi per sesi, total sesi selesai, dan rata-rata skor konsentrasi.
   - **Grafik Batang (FL Chart)** performa fokus 7 hari terakhir (Senin s.d. Minggu).
   - Distribusi tingkat konsentrasi (1 s.d. 5) dan rasio penyelesaian kebiasaan.
6. **Profile / About & Network Config**:
   - Informasi profil pengguna (Nama, Email, Bio) yang dapat diperbarui via API.
   - Informasi aplikasi MindTrack dan Tugas Akhir Praktikum PPB.
   - **Dialog Konfigurasi Base URL Server**: Memudahkan pergantian alamat API antara Android Emulator (`http://10.0.2.2:5000`) dan perangkat fisik via Wi-Fi (`http://192.168.x.x:5000`).
7. **Curved Floating Navigation Bar**:
   - Navigation bar mengambang bergaya *curved dock capsule*.
   - Dilengkapi **Center Floating Action Button (FAB)** berwarna Coral Orange (`+`) yang melengkung menonjol di tengah untuk memulai sesi fokus kapan saja.
   - Menggunakan `IndexedStack` sehingga navigasi konsisten dan tidak kehilangan state halaman.

---

## 2. Arsitektur & Teknologi

### Frontend
- **Framework**: Flutter 3.x
- **Bahasa**: Dart 3.x
- **Desain**: Material Design 3
- **State Management**: Provider
- **HTTP Client**: `http` (RESTful API Client)
- **Charts**: `fl_chart`
- **Typography**: Google Fonts (*Plus Jakarta Sans*)
- **Date & Duration Formatting**: `intl` (Bahasa Indonesia `id_ID`)

### Backend
- **Platform**: Node.js & Express.js
- **Arsitektur**: Model-Controller-Router (MCR)
- **Database**: PostgreSQL (Hosted on Supabase)
- **Database Client**: `@supabase/supabase-js`
- **Environment Config**: `dotenv`
- **Middleware**: `cors`, `morgan`
- **Dual-Engine Support**: Otomatis beralih ke Supabase saat kredensial valid terisi, atau in-memory fallback saat demo tanpa koneksi.

---

## 3. Struktur Project

```
MindTrack/
├── backend/
│   ├── src/
│   │   ├── config/
│   │   │   └── supabaseClient.js       # Inisialisasi Supabase client & fallback
│   │   ├── models/
│   │   │   ├── focusSessionModel.js    # Query PostgreSQL tabel focus_sessions
│   │   │   ├── habitModel.js           # Query PostgreSQL tabel habits
│   │   │   ├── habitLogModel.js        # Query PostgreSQL tabel habit_logs
│   │   │   └── userModel.js            # Query profil pengguna
│   │   ├── controllers/
│   │   │   ├── focusSessionController.js
│   │   │   ├── habitController.js
│   │   │   ├── habitLogController.js
│   │   │   ├── statisticController.js
│   │   │   └── userController.js
│   │   ├── routes/
│   │   │   ├── focusSessionRoutes.js
│   │   │   ├── habitRoutes.js
│   │   │   ├── habitLogRoutes.js
│   │   │   ├── statisticRoutes.js
│   │   │   └── userRoutes.js
│   │   └── index.js                    # Express app & middleware entry point
│   ├── test/
│   │   └── api-test.js                 # Pengujian otomatis seluruh endpoint API
│   ├── MindTrack_API.postman_collection.json # Koleksi Postman siap import
│   ├── .env.example
│   ├── .env
│   ├── package.json
│   └── vercel.json
│
├── database/
│   └── schema.sql                      # SQL DDL lengkap: tabel, RLS, index, trigger, seed
│
├── frontend/
│   ├── lib/
│   │   ├── core/
│   │   │   ├── constants/              # AppColors & ApiConstants
│   │   │   ├── network/                # ApiClient & ApiException
│   │   │   ├── theme/                  # AppTheme Material 3
│   │   │   └── utils/                  # DateFormatter
│   │   ├── models/                     # FocusSession, Habit, HabitLog, StatisticSummary, UserProfile
│   │   ├── services/                   # FocusSessionService, HabitService, StatisticService, UserService
│   │   ├── providers/                  # FocusProvider, HabitProvider, StatisticProvider, ProfileProvider
│   │   ├── widgets/                    # CustomCard, ConcentrationBadge, EmptyStateView, LoadingIndicator
│   │   ├── features/
│   │   │   ├── home/                   # HomePage (Dashboard)
│   │   │   ├── focus/                  # FocusSessionsPage, FocusSessionDetailPage, FocusTimerPage
│   │   │   ├── habits/                 # HabitsPage, HabitDetailPage, HabitFormPage
│   │   │   ├── statistics/             # StatisticsPage (FL Chart)
│   │   │   └── profile/                # ProfilePage (User Info & API Settings)
│   │   ├── main_nav_scaffold.dart      # Floating Curved Dock Navbar & IndexedStack
│   │   └── main.dart                   # Root MultiProvider
│   ├── pubspec.yaml
│   └── test/
│       └── widget_test.dart
│
└── README.md
```

---

## 4. Konfigurasi Database Supabase

1. Buat project baru di [Supabase Console](https://supabase.com).
2. Masuk ke menu **SQL Editor**.
3. Buka file `database/schema.sql`, salin seluruh isi skrip SQL, tempel ke editor Supabase, lalu jalankan (**Run**).
4. Skrip akan membuat ekstensi UUID, tabel `users`, `focus_sessions`, `habits`, `habit_logs`, indeks performa, trigger update waktu, kebijakan RLS, serta data awal (*seed data*).

---

## 5. Cara Menjalankan Backend API

1. Buka terminal dan masuk ke folder `backend`:
   ```bash
   cd backend
   ```
2. Pasang dependensi:
   ```bash
   npm install
   ```
3. Konfigurasi environment variables di file `.env`:
   ```env
   PORT=5000
   NODE_ENV=development
   SUPABASE_URL=https://your-project-id.supabase.co
   SUPABASE_KEY=your-supabase-anon-or-service-role-key
   DEFAULT_USER_ID=00000000-0000-0000-0000-000000000001
   ```
   *(Jika belum mengisi kredensial Supabase, backend otomatis berjalan dalam mode demo in-memory storage)*.
4. Jalankan pengujian otomatis untuk memvalidasi endpoint:
   ```bash
   npm test
   ```
   *(Seluruh 15 pengujian harus berstatus PASS)*.
5. Jalankan server backend:
   ```bash
   npm start
   ```
   Server akan aktif di `http://localhost:5000`.

---

## 6. Cara Menjalankan Frontend Flutter

1. Buka terminal dan masuk ke folder `frontend`:
   ```bash
   cd frontend
   ```
2. Unduh dependensi:
   ```bash
   flutter pub get
   ```
3. Pastikan tidak ada issue analisis kode:
   ```bash
   flutter analyze
   ```
4. Jalankan aplikasi pada Android Emulator atau perangkat fisik:
   ```bash
   flutter run
   ```

### Catatan Konfigurasi Alamat API di HP / Emulator:
- **Android Emulator**: Menggunakan alamat bawaan `http://10.0.2.2:5000` (sudah default).
- **HP Android Fisik (via Wi-Fi yang sama)**:
  1. Periksa IP laptop Anda di terminal (`ipconfig` di Windows). Contoh: `192.168.1.15`.
  2. Buka menu **Profile** di aplikasi MindTrack, klik icon kabel/jaringan di pojok kanan atas (*Konfigurasi Server API*).
  3. Masukkan `http://192.168.1.15:5000` lalu klik **Terapkan**.

---

## 7. Daftar Endpoint RESTful API

| Modul | Method | Endpoint | Fungsi |
| :--- | :---: | :--- | :--- |
| **System** | `GET` | `/` | Informasi status server & dokumentasi endpoint |
| | `GET` | `/api/health` | Health check endpoint |
| **Sessions** | `GET` | `/api/sessions` | Mengambil seluruh riwayat sesi fokus (`?limit=N`) |
| | `GET` | `/api/sessions/:id` | Mengambil detail sesi fokus berdasarkan ID |
| | `POST` | `/api/sessions` | Membuat catatan sesi fokus baru |
| | `PUT` | `/api/sessions/:id` | Memperbarui catatan / data sesi fokus |
| | `DELETE` | `/api/sessions/:id` | Menghapus sesi fokus |
| **Habits** | `GET` | `/api/habits` | Mengambil daftar kebiasaan dan status hari ini |
| | `GET` | `/api/habits/:id` | Mengambil detail kebiasaan dan riwayat logs |
| | `POST` | `/api/habits` | Menambahkan kebiasaan baru |
| | `PUT` | `/api/habits/:id` | Memperbarui kebiasaan |
| | `DELETE` | `/api/habits/:id` | Menghapus kebiasaan |
| **Habit Logs**| `GET` | `/api/habit-logs` | Mengambil daftar riwayat kebiasaan |
| | `POST` | `/api/habit-logs` | Mencatat penyelesaian / *toggle* checklist harian |
| | `PUT` | `/api/habit-logs/:id` | Memperbarui catatan log kebiasaan |
| | `DELETE` | `/api/habit-logs/:id` | Menghapus log kebiasaan |
| **Statistics**| `GET` | `/api/statistics` | Mengolah kalkulasi data produktivitas aktual |
| **Profile** | `GET` | `/api/profile` | Mengambil profil pengguna |
| | `PUT` | `/api/profile` | Memperbarui nama dan bio pengguna |

---

## 8. Lisensi & Pengembang

Dikembangkan oleh Mahasiswa **Praktikum Pemrograman Perangkat Bergerak (PPB)** tahun 2026 sebagai Tugas Akhir Praktikum.
