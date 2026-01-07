# Setup Supabase untuk Aplikasi Keuangan

## Langkah-langkah Setup

### 1. Jalankan SQL Migration

1. Buka Supabase Dashboard: https://app.supabase.com/project/ndboxgdrcpvxxaxhvvxz
2. Klik menu **SQL Editor** di sidebar kiri
3. Klik **New Query**
4. Copy semua isi dari file `supabase_migration.sql`
5. Paste ke SQL Editor
6. Klik **Run** atau tekan `Ctrl+Enter`

### 2. Verifikasi Tabel

Setelah migration selesai, cek apakah tabel sudah dibuat:

1. Klik menu **Table Editor** di sidebar
2. Pastikan ada 2 tabel:
   - `transactions` - untuk menyimpan data pemasukan/pengeluaran
   - `savings` - untuk menyimpan data tabungan

### 3. Verifikasi Row Level Security (RLS)

1. Klik menu **Authentication** → **Policies**
2. Pastikan policies sudah dibuat untuk:
   - `transactions` (4 policies: SELECT, INSERT, UPDATE, DELETE)
   - `savings` (4 policies: SELECT, INSERT, UPDATE, DELETE)

## Struktur Tabel

### Tabel `transactions`
- `id` (TEXT) - Primary Key
- `user_id` (UUID) - Foreign Key ke auth.users
- `title` (TEXT) - Judul transaksi
- `amount` (DECIMAL) - Jumlah uang
- `date` (TIMESTAMP) - Tanggal transaksi
- `category` (TEXT) - Kategori (Makanan, Transportasi, dll)
- `type` (TEXT) - Tipe: 'income' atau 'expense'
- `note` (TEXT) - Catatan tambahan (optional)
- `created_at` (TIMESTAMP) - Waktu dibuat
- `updated_at` (TIMESTAMP) - Waktu diupdate

### Tabel `savings`
- `id` (TEXT) - Primary Key
- `user_id` (UUID) - Foreign Key ke auth.users
- `name` (TEXT) - Nama tabungan
- `target_amount` (DECIMAL) - Target jumlah tabungan
- `current_amount` (DECIMAL) - Jumlah saat ini
- `purpose` (TEXT) - Tujuan tabungan
- `created_at` (TIMESTAMP) - Waktu dibuat
- `updated_at` (TIMESTAMP) - Waktu diupdate

## Keamanan

- **Row Level Security (RLS)** sudah diaktifkan
- User hanya bisa melihat dan mengelola data mereka sendiri
- Semua operasi (SELECT, INSERT, UPDATE, DELETE) sudah dilindungi dengan policy

## Testing

Setelah setup selesai, test aplikasi:
1. Daftar akun baru
2. Login
3. Tambah transaksi
4. Tambah tabungan
5. Cek di Supabase Table Editor apakah data sudah tersimpan

