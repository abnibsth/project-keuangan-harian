# Cara Nonaktifkan Email Confirmation di Supabase

## Masalah
Jika setelah daftar tidak bisa login, kemungkinan besar karena **Email Confirmation** masih aktif di Supabase. User perlu konfirmasi email dulu sebelum bisa login.

## Solusi: Nonaktifkan Email Confirmation (untuk Development)

1. Buka Supabase Dashboard:
   - https://app.supabase.com/project/ndboxgdrcpvxxaxhvvxz

2. Klik menu **Authentication** di sidebar kiri

3. Klik **Settings** (atau **Providers**)

4. Scroll ke bagian **Email Auth**

5. **Nonaktifkan** opsi:
   - ✅ "Enable email confirmations" → **HAPUS centang**

6. Klik **Save**

## Setelah Nonaktifkan

- User bisa langsung login setelah daftar (tanpa perlu konfirmasi email)
- Cocok untuk development/testing
- Untuk production, sebaiknya aktifkan kembali email confirmation

## Alternatif: Biarkan Aktif tapi Handle dengan Baik

Jika tetap ingin email confirmation aktif:
- User akan menerima email konfirmasi setelah daftar
- Klik link di email untuk konfirmasi
- Setelah konfirmasi, baru bisa login
- Aplikasi sekarang sudah menampilkan pesan yang jelas jika email belum dikonfirmasi

