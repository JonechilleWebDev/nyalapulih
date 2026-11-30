# AGENTS.md — NyalaPulih Backend

Panduan referensi lengkap untuk AI coding agent yang bekerja pada repository **NyalaPulih Backend** (PHP Native + MySQL/MariaDB REST API). Backend ini melayani aplikasi **Flutter Mobile**, **Flutter Web**, dan **Website NyalaPulih**.

---

## 1. Tech Stack & Cara Menjalankan

- **Bahasa & Runtime:** PHP Native (PHP 8.1+)
- **Database:** MySQL / MariaDB via **PDO** (`utf8mb4`, `ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION`, `ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC`)
- **Format Komunikasi:** JSON (`multipart/form-data` khusus untuk upload foto pada `tree-logs/create.php` dan upload PDF pada `reports/create.php`, serta binary PDF stream pada `reports/download.php`)
- **Konfigurasi DB (`config/database.php`):**
  - Host: `127.0.0.1:3308`
  - Database: `nyalapulih_db`
  - Username: `root`, Password: `""`
- **Menjalankan Development Server:**
  ```bash
  php -S 127.0.0.1:8000 -t api
  ```
  > **Catatan Routing:** Dengan `-t api`, document root adalah folder `api/`, sehingga URL endpoint tidak memakai awalan `/api` (contoh: `http://127.0.0.1:8000/auth/login.php`). Jika diakses melalui Laragon/Apache dari root repo, endpoint berada di `/api/...`.

---

## 2. Struktur Direktori

```text
nyalapulih/
├── api/
│   ├── cors.php                  # Header CORS & handler preflight OPTIONS
│   ├── auth/
│   │   ├── register.php          # POST - Registrasi akun relawan
│   │   ├── login.php             # POST - Login & generate Bearer token
│   │   └── logout.php            # POST - Hapus token sesi aktif
│   ├── user/
│   │   ├── profile.php           # GET / PUT - Lihat & ubah profil pengguna
│   │   └── change-password.php   # POST - Ganti password & cabut semua token
│   ├── home/
│   │   └── summary.php           # GET - Ringkasan dashboard & 5 aktivitas terbaru
│   ├── plant-locations/
│   │   ├── list.php              # GET - Daftar semua lokasi tanam
│   │   ├── detail.php            # GET - Detail lokasi (?id=)
│   │   ├── create.php            # POST (Login) - Tambah lokasi tanam
│   │   ├── update.php            # PUT (Login) - Ubah lokasi tanam
│   │   └── delete.php            # DELETE (Login) - Hapus lokasi (?id=)
│   ├── tree-groups/
│   │   ├── list.php              # GET - Daftar kelompok pohon
│   │   ├── detail.php            # GET - Detail kelompok pohon (?id=)
│   │   ├── create.php            # POST - Buat kelompok pohon baru
│   │   ├── update.php            # PUT (Login) - Ubah kelompok pohon
│   │   └── delete.php            # DELETE (Login) - Hapus kelompok pohon (?id=)
│   ├── trees/
│   │   ├── list.php              # GET - Daftar semua pohon
│   │   ├── detail.php            # GET - Detail pohon (?id=)
│   │   ├── create.php            # POST - Tambah pohon (status awal: pending)
│   │   ├── update.php            # PUT (Login) - Ubah data pohon
│   │   ├── delete.php            # DELETE (Login) - Hapus pohon (?id=)
│   │   └── verify.php            # PATCH (Login) - Verifikasi pohon (approved/rejected)
│   ├── tree-logs/
│   │   ├── list.php              # GET - Daftar riwayat pemantauan
│   │   ├── detail.php            # GET - Detail riwayat pemantauan (?id=)
│   │   ├── create.php            # POST (multipart) - Kirim log + upload foto (pending)
│   │   ├── update.php            # PUT (Login) - Ubah log yang masih pending
│   │   ├── delete.php            # DELETE (Login) - Hapus log + file foto (?id=)
│   │   └── verify.php            # PATCH (Login) - Verifikasi log (approved/rejected)
│   ├── reports/
│   │   ├── list.php              # GET - Daftar laporan PDF
│   │   ├── detail.php            # GET - Detail laporan (?id=)
│   │   ├── create.php            # POST (Login, multipart) - Buat laporan + upload PDF
│   │   ├── update.php            # PUT (Login) - Ubah judul laporan
│   │   ├── delete.php            # DELETE (Login) - Hapus laporan + file PDF (?id=)
│   │   └── download.php          # GET - Unduh file PDF laporan (?id=)
│   └── sync/
│       └── batch.php             # POST - Sinkronisasi antrean offline (mobile)
├── config/
│   └── database.php              # Class Database (koneksi PDO MySQL)
├── middleware/
│   ├── auth_middleware.php       # authenticateUser(PDO $db): array
│   ├── admin_middleware.php      # requireManagementAccess(array $user): void
│   ├── tree_group_counter.php    # recalculateTreeGroupCounters(PDO $db, int $idGroup): void
│   ├── tree_log_helpers.php      # Helper foto log & sinkronisasi status pohon
│   └── report_helpers.php        # Helper upload/hapus PDF & hitung statistik lokasi
├── uploads/
│   ├── tree-photos/              # Foto dari tree-logs/create.php
│   ├── logs/                     # Foto base64 dari sync/batch.php
│   └── reports/                  # File PDF laporan dari reports/create.php
├── database.sql                  # Skema tabel MySQL lengkap
└── README.md                     # Dokumentasi awal (hanya mencakup auth & profile)
```

---

## 3. Penjelasan Class, Middleware & Helper

### `config/database.php`
- **`class Database`**:
  - Properti private: `$host = "127.0.0.1:3308"`, `$dbname = "nyalapulih_db"`, `$username = "root"`, `$password = ""`.
  - `public function connect(): PDO`: Membuka koneksi PDO MySQL dengan `charset=utf8mb4`, `ATTR_ERRMODE = PDO::ERRMODE_EXCEPTION`, dan `ATTR_DEFAULT_FETCH_MODE = PDO::FETCH_ASSOC`. Jika gagal, mengembalikan HTTP `500` JSON (`{"success": false, "message": "Database connection failed"}`) dan langsung `exit`.

### `api/cors.php`
- Mengatur header CORS (`Access-Control-Allow-Origin: *`, `Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS`, `Access-Control-Allow-Headers: Content-Type, Authorization, Accept`, `Content-Type: application/json; charset=UTF-8`).
- Menangani preflight `OPTIONS` dengan HTTP `204` dan `exit`.
- Di-`require_once` oleh seluruh endpoint di `api/*/`. (`reports/download.php` menimpa `Content-Type` dengan `application/pdf` saat mengirim file PDF).

### `middleware/auth_middleware.php`
- **`authenticateUser(PDO $db): array`**:
  - Membaca header `Authorization: Bearer <token>` dari `$_SERVER["HTTP_AUTHORIZATION"]` atau `getallheaders()`.
  - Menghitung `hash("sha256", $token)` dan mencocokkan ke tabel `auth_tokens` (join `users`) dengan syarat `expires_at > NOW()`.
  - Jika tidak ada/invalid/kedaluwarsa, mengembalikan HTTP `401` JSON dan `exit`.
  - Mengembalikan associative array user: `id_user`, `name`, `email`, `role`, `organization`.

### `middleware/admin_middleware.php`
- **`requireManagementAccess(array $user): void`**:
  - Mengizinkan role `admin` dan `relawan` untuk operasi pengelolaan.
  - Role lain ditolak dengan HTTP `403` JSON.

### `middleware/tree_group_counter.php`
- **`recalculateTreeGroupCounters(PDO $db, int $idGroup): void`**:
  - Menghitung ulang kolom `total_planted` (jumlah pohon dengan `verification_status = 'approved'`) dan `alive_count` (jumlah pohon `approved` dengan `current_status != 'mati'`) pada tabel `tree_groups`.

### `middleware/tree_log_helpers.php`
- **`saveTreeLogPhoto(array $file): string`**:
  - Validasi upload foto wajib (`UPLOAD_ERR_OK`), ukuran maksimal **5 MB**, dan MIME type asli via `finfo` (`image/jpeg`, `image/png`, `image/webp`).
  - Menyimpan file ke `uploads/tree-photos/<32-hex>.<ext>` dan mengembalikan path relatif `uploads/tree-photos/...`. Melempar `RuntimeException` jika gagal.
- **`deleteTreeLogPhoto(string $path): void`**:
  - Menghapus file foto di `uploads/tree-photos/` jika path diawali `uploads/tree-photos/`.
- **`syncTreeAfterLogChange(PDO $db, int $idTree): void`**:
  - Mengambil `health_status` dari `tree_logs` terbaru yang berstatus `verification_status = 'approved'` (`ORDER BY captured_at DESC, id_t_logs DESC LIMIT 1`), default `'sehat'` jika belum ada log approved.
  - Memperbarui `trees.current_status`, lalu menghitung ulang `tree_groups.total_planted` dan `alive_count` untuk grup terkait (hanya pohon `approved`).

### `middleware/report_helpers.php`
- **`saveReportPdf(array $file): string`**:
  - Validasi upload PDF wajib (`UPLOAD_ERR_OK`), ukuran maksimal **10 MB**, MIME `application/pdf` via `finfo`, serta pengecekan magic bytes `%PDF-`.
  - Menyimpan ke `uploads/reports/<32-hex>.pdf` dan mengembalikan path relatif `uploads/reports/...`.
- **`deleteReportFile(string $path): void`**:
  - Menghapus file PDF di `uploads/reports/` jika path diawali `uploads/reports/`.
- **`calculateLocationReportStats(PDO $db, int $idLocation): array`**:
  - Menghitung `total_trees` (pohon `approved` di lokasi tersebut) dan `survival_rate` (`round(($alive / $total) * 100, 2)` untuk `current_status != 'mati'`).

### `api/sync/batch.php` (Helper Internal)
- **`saveOfflinePhoto(?string $base64Data): string`**:
  - Mendekode string base64 (mendukung prefix `data:image/(png|jpeg|jpg|webp);base64,`) dan menyimpan ke `uploads/logs/log_<Ymd_His>_<8-hex>.<ext>`.
  - Jika kosong atau gagal decode, mengembalikan fallback `"uploads/logs/default_offline.jpg"`.

---

## 4. Skema Database (`database.sql`)

| Tabel | Primary Key | Kolom Penting & Relasi |
|---|---|---|
| `users` | `id_user` | `name`, `email` (UNIQUE), `password` (bcrypt), `role` (`ENUM('relawan', 'admin')` default `'relawan'`), `organization`, `created_at` |
| `auth_tokens` | `id` | `user_id` (FK -> `users.id_user` ON DELETE CASCADE), `token_hash` (`CHAR(64)` UNIQUE), `expires_at`, `created_at` |
| `plant_locations` | `id_p_location` | `name`, generated `normalized_name` (unique on `LOWER(TRIM(name))`), `region`, `description`, `center_lat`, `center_lng`, `created_at` |
| `tree_groups` | `id_t_groups` | `id_p_location` (FK), `created_by` (FK -> `users`), `group_name`, `species`, `total_planted`, `alive_count`, `center_lat`, `center_lng`, `planted_at`, `created_at` |
| `trees` | `id_tree` | `tree_code` (UNIQUE), `id_p_location` (FK), `id_t_groups` (FK), `planted_by` (FK -> `users`), `species`, `latitude`, `longitude`, `planted_at`, `current_status` (`ENUM('sehat', 'butuh_perawatan', 'mati')`), `verification_status` (`ENUM('pending', 'approved', 'rejected')`) |
| `tree_logs` | `id_t_logs` | `id_tree` (FK), `id_t_groups` (FK), `updated_by` (FK -> `users`), `photo_path`, `height_cm`, `health_status` (`ENUM('sehat', 'butuh_perawatan', 'mati')`), `notes`, `captured_lat`, `captured_lng`, `captured_at`, `verification_status` (`ENUM('pending', 'approved', 'rejected')`), `verified_by` (FK -> `users`, nullable) |
| `reports` | `id_report` | `id_p_location` (FK), `generated_by` (FK -> `users`), `report_title`, `total_trees`, `survival_rate`, `file_path`, `created_at` |

> **Catatan:** `README.md` menyebut role `volunteer`, namun implementasi aktual di `database.sql` dan `register.php` menggunakan `'relawan'` dan `'admin'`.

---

## 5. Daftar Lengkap API Endpoint

Semua endpoint (kecuali `reports/download.php` saat sukses) mengembalikan JSON dengan format standar:
```json
{
  "success": true,
  "message": "...",
  "data": {}
}
```
Endpoint terproteksi wajib mengirim header `Authorization: Bearer <token>`.

### A. Autentikasi (`/auth`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `POST` | `/auth/register.php` | Publik | JSON: `name`, `email`, `password` (min 8 char), `organization` (opsional). Role otomatis `'relawan'`. Return `201`. |
| `POST` | `/auth/login.php` | Publik | JSON: `email`, `password`. Menghasilkan token random 64 hex (`bin2hex(random_bytes(32))`), menyimpan SHA-256 hash di `auth_tokens` berlaku **1 bulan**. Return `token`, `expires_at`, `data` user. |
| `POST` | `/auth/logout.php` | Bearer Token | Menghapus token aktif dari `auth_tokens`. Return `401` jika token tidak ditemukan. |

### B. Pengguna (`/user`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `GET` | `/user/profile.php` | Login | Mengambil profil user yang sedang login (`id_user, name, email, role, organization, created_at`). |
| `PUT` | `/user/profile.php` | Login | JSON: `name` (max 120), `email` (unik, max 120), `organization` (opsional, max 120). |
| `POST` | `/user/change-password.php` | Login | JSON: `current_password`, `new_password` (8–72 char), `confirm_password`. Dalam transaksi DB: update password & **menghapus semua token** user di `auth_tokens` agar login ulang. |

### C. Dashboard (`/home`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `GET` | `/home/summary.php` | Login | Mengembalikan `active_location`, `total_trees`, `total_groups`, `healthy_count`, `needs_care_count`, `dead_count` (mengecualikan pohon `rejected`), dan `recent_activities` (5 aktivitas terbaru gabungan `tree_logs` & `trees`, menyertakan `id_tree`). |

### D. Lokasi Penanaman (`/plant-locations`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `GET` | `/plant-locations/list.php` | Login | Semua lokasi diurutkan `created_at DESC`. |
| `GET` | `/plant-locations/detail.php?id={id}` | Login | Detail satu lokasi berdasarkan `id_p_location`. |
| `POST` | `/plant-locations/create.php` | Login (admin/relawan) | JSON: `name`, `region` (opsional), `description` (opsional), `center_lat`, `center_lng`. |
| `PUT` | `/plant-locations/update.php` | Login (admin/relawan) | JSON: `id_p_location`, `name`, `region`, `description`, `center_lat`, `center_lng`. |
| `DELETE` | `/plant-locations/delete.php?id={id}` | Login (admin/relawan) | Hapus lokasi. Return `409` jika masih direferensikan oleh tabel lain (`23000`). |

### E. Kelompok Pohon (`/tree-groups`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `GET` | `/tree-groups/list.php` | Login | Daftar kelompok pohon beserta `location_name` dan `creator_name`. |
| `GET` | `/tree-groups/detail.php?id={id}` | Login | Detail kelompok pohon beserta `location_name` dan `creator_name`. |
| `POST` | `/tree-groups/create.php` | Login | JSON: `location_name`, `group_name`, `species`, `center_lat`, `center_lng`, `planted_at` (`Y-m-d H:i:s`). Lokasi dibuat atau digunakan kembali berdasarkan nama yang dinormalisasi dalam transaksi yang sama dengan grup. Client lama tetap dapat mengirim `id_p_location`. `total_planted` & `alive_count` mulai dari `0`. |
| `PUT` | `/tree-groups/update.php` | Login (admin/relawan) | JSON: `id_t_groups`, `id_p_location`, `group_name`, `species`, `center_lat`, `center_lng`, `planted_at`. |
| `DELETE` | `/tree-groups/delete.php?id={id}` | Login (admin/relawan) | Hapus kelompok. Return `409` jika masih memiliki pohon/log terkait. |

### F. Pohon (`/trees`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `GET` | `/trees/list.php` | Login | Daftar pohon beserta `location_name`, `group_name`, `planter_name`. Mendukung filter opsional `?status=`, `?id_t_groups=`, `?id_p_location=`. |
| `GET` | `/trees/detail.php?id={id}` | Login | Detail pohon berdasarkan `id_tree`. |
| `POST` | `/trees/create.php` | Login | JSON: `id_t_groups`, `tree_code` (unik, max 50), `latitude`, `longitude`, `planted_at` (`Y-m-d H:i:s`). `id_p_location` & `species` otomatis diambil dari `tree_groups`. Status awal: `current_status = 'sehat'`, `verification_status = 'pending'`. |
| `PUT` | `/trees/update.php` | Login (admin/relawan) | JSON: `id_tree`, `id_t_groups`, `tree_code`, `latitude`, `longitude`, `planted_at`. Memperbarui counter grup lama & baru. |
| `DELETE` | `/trees/delete.php?id={id}` | Login (admin/relawan) | Hapus pohon & hitung ulang counter grup. Return `409` jika masih punya `tree_logs`. |
| `PATCH` | `/trees/verify.php` | Login (admin/relawan) | JSON: `id_tree`, `verification_status` (`approved` \| `rejected`). Hanya memproses pohon yang masih `pending` (jika sudah diverifikasi, return `409`). Menghitung ulang counter grup. |

### G. Riwayat Pemantauan Pohon (`/tree-logs`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `GET` | `/tree-logs/list.php` | Login | Daftar log beserta `tree_code`, `group_name`, `updater_name`, `verifier_name`. Mendukung filter opsional `?id_tree=`. |
| `GET` | `/tree-logs/detail.php?id={id}` | Login | Detail satu log berdasarkan `id_t_logs`. |
| `POST` | `/tree-logs/create.php` | Login | `multipart/form-data`: `id_tree`, `health_status` (`sehat`\|`butuh_perawatan`\|`mati`), `captured_lat`, `captured_lng`, `captured_at` (`Y-m-d H:i:s`), `height_cm` (opsional, integer >= 0), `notes` (opsional), `photo` (file JPG/PNG/WEBP max 5 MB). Status awal `pending`. |
| `PUT` | `/tree-logs/update.php` | Login (admin/relawan) | JSON: `id_t_logs`, `height_cm`, `health_status`, `notes`, `captured_lat`, `captured_lng`, `captured_at`. Hanya bisa mengubah log yang masih `pending`. |
| `DELETE` | `/tree-logs/delete.php?id={id}` | Login (admin/relawan) | Hapus log dalam transaksi DB, panggil `syncTreeAfterLogChange()`, lalu hapus file foto fisik. |
| `PATCH` | `/tree-logs/verify.php` | Login (admin/relawan) | JSON: `id_t_logs`, `verification_status` (`approved` \| `rejected`). Menggunakan `SELECT ... FOR UPDATE` dalam transaksi DB, mencatat `verified_by`, dan memanggil `syncTreeAfterLogChange()`. |

### H. Laporan (`/reports`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `GET` | `/reports/list.php` | Login | Daftar laporan beserta `location_name`, `generator_name`. |
| `GET` | `/reports/detail.php?id={id}` | Login | Detail laporan berdasarkan `id_report`. |
| `POST` | `/reports/create.php` | Login (admin/relawan) | `multipart/form-data`: `id_p_location`, `report_title` (max 180), `report_file` (PDF max 10 MB). Otomatis menghitung `total_trees` & `survival_rate` lokasi dari pohon `approved`. |
| `PUT` | `/reports/update.php` | Login (admin/relawan) | JSON: `id_report`, `report_title`. |
| `DELETE` | `/reports/delete.php?id={id}` | Login (admin/relawan) | Hapus record laporan & file PDF fisik. |
| `GET` | `/reports/download.php?id={id}` | Login | Mengirim stream binary PDF (`Content-Type: application/pdf`, `Content-Disposition: attachment; filename="laporan-{id}.pdf"`). |

### I. Sinkronisasi Offline (`/sync`)
| Method | Endpoint | Akses | Request & Perilaku |
|---|---|---|---|
| `POST` | `/sync/batch.php` | Login | JSON: `{"items": [ ... ]}`. Diproses dalam satu transaksi DB. Mendukung 3 tipe item (`type`):<br>1. `create_tree_group`: membuat grup baru dari `location_name` atau `id_p_location` (format antrean lama); lokasi dibuat/digunakan kembali secara atomik. Jika ada `temp_group_id`, dipetakan ke ID asli untuk item berikutnya dalam batch.<br>2. `create_tree`: mendukung `temp_group_id` atau `id_t_groups`, idempoten terhadap `tree_code` (skip insert jika sudah ada), memetakan `temp_tree_id`.<br>3. `create_tree_log`: mendukung `temp_tree_id` atau `id_tree`, foto via `photo_path` atau `photo_base64` (disimpan ke `uploads/logs/`).<br>Di akhir batch, memanggil `recalculateTreeGroupCounters()` untuk semua grup terdampak. |

---

## 6. Konvensi & Catatan Penting untuk AI

1. **Validasi Input & Keamanan:**
   - Selalu gunakan PDO prepared statements (`:param`).
   - Validasi format tanggal dengan `DateTime::createFromFormat("!Y-m-d H:i:s", $val)` dan pastikan `$date->format("Y-m-d H:i:s") === $val`.
   - Validasi koordinat: `latitude` dalam `[-90, 90]`, `longitude` dalam `[-180, 180]` dengan `is_numeric` dan `is_finite`.
   - Validasi ID query param (`?id=`) dengan `ctype_digit((string) $id) && (int) $id > 0`.
2. **Error Handling:**
   - `400`: Format JSON invalid atau parameter ID tidak valid.
   - `401`: Token tidak ada / tidak valid / kedaluwarsa, atau kredensial salah.
   - `403`: Role tidak diizinkan saat mengakses operasi pengelolaan.
   - `404`: Resource tidak ditemukan.
   - `405`: HTTP method tidak sesuai.
   - `409`: Konflik data (duplikat email/`tree_code`, FK constraint `23000`, atau verifikasi ganda).
   - `422`: Validasi field gagal.
   - `500`: Error database/server (detail error dicatat via `error_log()`, jangan bocorkan detail SQL ke client).
3. **Perbedaan Perilaku Sinkronisasi Status Pohon:**
   - Pada `tree-logs/create.php`, `trees.current_status` **tidak** langsung diubah sampai admin melakukan `tree-logs/verify.php` (`syncTreeAfterLogChange`).
   - Pada `sync/batch.php`, item `create_tree_log` langsung memperbarui `trees.current_status` meskipun status verifikasi log-nya `'pending'`. Perhatikan perilaku ini jika memodifikasi logika verifikasi atau sinkronisasi.
4. **CORS:**
   - Jika menambah endpoint baru atau menghubungkan endpoint existing ke Flutter Web, pastikan `require_once __DIR__ . "/../../api/cors.php";` disertakan sebelum output JSON.
