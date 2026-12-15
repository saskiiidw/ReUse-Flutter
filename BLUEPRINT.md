# BLUEPRINT Migrasi ReUse — Kotlin (Room/SQLite) → Flutter (Supabase + Hive)

> Dokumen ini adalah cetak biru lengkap hasil analisis aplikasi Kotlin lama di `./pemob-proyek-uts-kotlin/`.
> Seluruh kode Dart/Flutter baru hanya ditulis di `./reuse/` (sesuai AGENTS.md).

---

## 0. Ringkasan Eksekutif

| Aspek | Aplikasi Lama (Kotlin) | Aplikasi Baru (Flutter) |
|---|---|---|
| Backend | Room/SQLite lokal (`reuse_database`) | **Supabase** (Postgres via REST API / SDK) |
| Cache & Session lokal | — | **Hive** |
| State management | ViewModel + StateFlow | **Provider** |
| Navigasi | Navigation Compose | **go_router** |
| UI | Jetpack Compose (Material 3) | Flutter Material 3 |
| Gambar | Coil + drawable / content URI | **cached_network_image** + asset |
| Auth | Tidak ada | **Tidak ada** (identitas per perangkat) |
| Keranjang | Tidak ada | **Tidak ada** (ikuti app lama) |
| Upload gambar ke server | Tidak ada | **Tidak ada** (`imageUrl` berupa URL/teks) |

**Keputusan desain yang telah dikonfirmasi pengguna:**

1. Backend: **Supabase** via `supabase_flutter`.
2. **Tanpa auth**: tidak ada login/register. Kepemilikan barang "My Items" ditentukan oleh `device_id` yang tersimpan di Hive.
3. **Tanpa keranjang**: Hive hanya untuk session (`device_id`) dan cache daftar barang offline.
4. **Gambar tanpa upload**: field `imageUrl` bertipe teks (URL https atau nama asset); Sell/Edit memakai TextField "URL Gambar", bukan photo picker.

---

## 1. Daftar Screen & Alur Navigasi

Sumber: `ui/navigation/NavGraph.kt`, `ui/screens/*`.

### 1.1 Tabel Screen

| # | Screen (Kotlin) | Route Flutter (go_router) | Bottom Nav | Deskripsi |
|---|---|---|---|---|
| 1 | `HomeScreen` | `/` | Ya (Home) | Katalog + pencarian + filter kategori |
| 2 | `SellScreen` | `/sell` | Ya (Sell) | Form publikasi barang baru |
| 3 | `MyItemsScreen` | `/my_items` | Ya (My Items) | Daftar barang milik perangkat ini |
| 4 | `ProductDetailScreen` | `/product/:id` | Tidak | Detail barang + CTA WhatsApp |
| 5 | `EditProductScreen` | `/edit/:id` | Tidak | Edit barang milik sendiri |

Tidak ada screen login/splash/profile di app lama — tidak dibuat di versi Flutter (sesuai keputusan tanpa auth).

### 1.2 Peta Navigasi Lengkap

```
┌──────────────────── MainAppNavigation (Scaffold + Bottom Nav) ────────────────────┐
│                                                                                    │
│  Bottom NavigationBar (ikon + label, hanya tampil di /, /sell, /my_items):         │
│  [ Home ]  [ Sell (+) ]  [ My Items ]                                              │
│                                                                                    │
│  / (HomeScreen) ──klik ProductCard────────────► /product/:id (Detail)              │
│     │                                              │                               │
│     │  state search/kategori via Provider          │ back = pop                    │
│     ▼                                                                              │
│  /sell (SellScreen) ──publish sukses──────────► /my_items                          │
│     ▲                                          (ganti tab, single-top)             │
│     │                                                                              │
│  /my_items (MyItemsScreen)                                                         │
│     ├─ klik card ─────────────────────────────► /product/:id                       │
│     ├─ tombol Edit ───────────────────────────► /edit/:id                          │
│     ├─ tombol "Jual Barang" (empty state) ────► /sell                              │
│     └─ ikon hapus ─► AlertDialog konfirmasi ──► hapus + Snackbar (tetap di halaman)│
│                                                                                    │
│  /product/:id ──back──────────────────────────► pop                                │
│  /edit/:id ──simpan sukses────────────────────► Snackbar + pop ke /my_items        │
└────────────────────────────────────────────────────────────────────────────────────┘
```

### 1.3 Perilaku Navigasi yang Harus Direplikasi

| Perilaku Kotlin | Implementasi Flutter |
|---|---|
| Bottom nav: `popUpTo(start) + saveState + restoreState + launchSingleTop` | `StatefulShellRoute.indexedStack` (tiap branch punya Navigator sendiri, state tersimpan) |
| Bottom bar disembunyikan di detail & edit | `/product/:id` dan `/edit/:id` sebagai route top-level di luar shell |
| Snackbar global (SnackbarHost di Scaffold root, dikirim ViewModel) | `ScaffoldMessenger` global, dipicu `ProductProvider` |
| `onPublishSuccess` → pindah ke My Items + reset form | `context.go('/my_items')` setelah insert sukses |
| Detail & Edit menerima `productId: Int` via `navArgument` | Path parameter `:id` di go_router |
| Back = `popBackStack()` | `context.pop()` |

### 1.4 Komponen UI Reusable (sumber: `ui/components/`)

| Komponen Kotlin | Padanan Flutter | Isi |
|---|---|---|
| `LogoHeader` | `screens/widgets/logo_header.dart` | Logo gradient biru + "ReUse" + tagline "Temukan barang yang kamu cari" |
| `CategoryChips` | `screens/widgets/category_chips.dart` | LazyRow FilterChip → ListView horizontal ChoiceChip |
| `ProductCard` | `screens/widgets/product_card.dart` | Card gambar rasio 1:1 + badge "TERJUAL" + nama (1 baris) + harga + "kondisi · lokasi" |
| `formatRupiah` | `utils/formatter.dart` | `intl.NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)` |
| `rememberImageModel` | `utils/image_resolver.dart` | Resolver URL/asset/fallback (lihat §3.8) |
| `CONDITIONS` | `utils/constants.dart` | `["Baik", "Sangat Baik", "Seperti Baru"]` |
| `CATEGORIES` | `utils/constants.dart` | 8 nilai, lihat §3.2 |

---

## 2. Skema Database Lama & Pemetaan ke Supabase

### 2.1 Skema SQLite/Room Lama

Database: **`reuse_database`** (Room, version 1, `fallbackToDestructiveMigration`).

Satu-satunya tabel — `products` (sumber: `data/model/Product.kt`):

```sql
CREATE TABLE products (
    id          INTEGER PRIMARY KEY AUTOINCREMENT, -- Room @PrimaryKey(autoGenerate = true)
    name        TEXT    NOT NULL,
    category    TEXT    NOT NULL,
    price       INTEGER NOT NULL,   -- Long (Rupiah, tanpa desimal)
    condition   TEXT    NOT NULL,
    description TEXT    NOT NULL,
    location    TEXT    NOT NULL,
    imageUrl    TEXT    NOT NULL,   -- "content://...", "android.resource://.../drawable/xxx", atau nama drawable
    sellerName  TEXT    NOT NULL,
    whatsapp    TEXT    NOT NULL,
    status      TEXT    NOT NULL DEFAULT 'AVAILABLE'  -- 'AVAILABLE' | 'SOLD'
);
```

**Relasi antar tabel: TIDAK ADA.** Skema lama denormalisasi total:

- Data penjual (`sellerName`, `whatsapp`) di-embed per baris produk — tidak ada tabel `sellers`, tidak ada foreign key.
- Status produk (enum `AVAILABLE`/`SOLD`) disimpan sebagai TEXT.
- Kategori disimpan sebagai TEXT bebas, divalidasi hanya oleh konstanta UI `CATEGORIES`.
- Seed data: 10 produk hardcoded di `AppDatabase.populateDatabase()` (dipanggil saat `COUNT(*) == 0`), lihat §2.4.

### 2.2 Query DAO yang Dipakai Aplikasi (dari `ProductDao.kt`)

| Query DAO | Fungsi | Padanan Supabase |
|---|---|---|
| `SELECT * FROM products ORDER BY id DESC` | Daftar semua (Home) | `.from('products').select().order('created_at', ascending: false)` |
| `SELECT * WHERE status = :status ORDER BY id DESC` | Filter My Items | `.eq('device_id', id).eq('status', status).order('created_at', ascending: false)` |
| `SELECT * WHERE id = :id` | Detail & Edit | `.eq('id', id).single()` |
| `SELECT COUNT(*)` | Cek seed | Tidak diperlukan (seed via SQL migration) |
| `INSERT ... ON CONFLICT REPLACE` | Publish | `.insert(...).select()` (ambil row hasil insert) |
| `UPDATE` | Edit produk | `.update(...).eq('id', id)` |
| `DELETE WHERE id = :id` | Hapus | `.delete().eq('id', id)` |
| `UPDATE status WHERE id = :id` | Toggle terjual | `.update({'status': ...}).eq('id', id)` |

### 2.3 Pemetaan Tabel → Supabase

Tabel baru: `public.products` — file `migration/001_create_products.sql` (dijalankan manual di Supabase SQL Editor):

```sql
create extension if not exists "pgcrypto";

create table public.products (
    id          uuid primary key default gen_random_uuid(),
    device_id   text        not null,          -- pemilik baris (pengganti "data lokal = milikku")
    name        text        not null,
    category    text        not null,
    price       bigint      not null check (price > 0),
    condition   text        not null,
    description text        not null,
    location    text        not null,
    image_url   text        not null default '',
    seller_name text        not null,
    whatsapp    text        not null,
    status      text        not null default 'AVAILABLE'
                check (status in ('AVAILABLE', 'SOLD')),
    created_at  timestamptz not null default now()
);

-- Meniru ORDER BY id DESC pada app lama (terbaru di atas)
create index idx_products_created_at on public.products (created_at desc);
create index idx_products_device_id  on public.products (device_id);
create index idx_products_status     on public.products (status);

alter table public.products enable row level security;

-- Katalog publik: semua perangkat boleh membaca semua produk (seperti app lama)
create policy "Public read access" on public.products
    for select using (true);
```

**Catatan RLS (keputusan default):** karena tanpa auth, write (insert/update/delete) dibiarkan terbuka untuk lingkup UTS — UI hanya menampilkan tombol edit/hapus/toggle untuk barang dengan `device_id` milik perangkat sendiri. Jika ingin diperketat, opsi lanjutan: client mengirim header `x-device-id` di tiap request dan policy `with check (device_id = current_setting('request.headers', true)::json->>'x-device-id')`.

Perubahan penamaan kolom: `imageUrl` → `image_url`, `sellerName` → `seller_name` (konvensi Postgres); model Dart memetakan keduanya.

### 2.4 Data Seed (10 produk hardcoded di `AppDatabase.kt`)

Dipindahkan ke `migration/002_seed_products.sql`. `device_id` seed = `'seed-data'` (tampil di katalog Home semua perangkat, tidak muncul di My Items perangkat lain). `created_at` diberi mundur (paling baru = Nike) agar urutan tampil identik dengan `ORDER BY id DESC` app lama.

| name | category | price (Rp) | condition | location | seller | whatsapp | imageUrl lama (drawable) |
|---|---|---|---|---|---|---|---|
| Nike Air Jordan High OG | Sepatu | 1.250.000 | Sangat Baik | Surabaya | Agastya | 082326698593 | product_nike_air_high |
| Converse Chuck Taylor All Star | Sepatu | 350.000 | Baik | Purwokerto | Diaz | 081226648848 | product_converse |
| Celana Jeans Levi's 501 Original | Fashion | 280.000 | Seperti Baru | Purwokerto | Ratu | 082272105386 | product_levi_s |
| Hoodie Oversize Vintage | Fashion | 120.000 | Baik | Bandung | Naila | 08214395372 | product_hoodie |
| VGA Aorus RTX 5090 Extreme | Elektronik | 25.000.000 | Sangat Baik | Semarang | Naira | 081392854887 | product_aorus_5090 |
| Headphone Wireless Studio | Elektronik | 250.000 | Sangat Baik | Jakarta | Nayla | 085788066564 | product_headphone |
| Tas Ransel Adidas Preloved | Tas | 180.000 | Baik | Purwokerto | Agastya | 082326698593 | product_adidas_backpack |
| Mechanical Keyboard RGB Custom | Gaming | 420.000 | Sangat Baik | Yogyakarta | Saski | 085702281043 | product_mechanical_keyboard |
| PlayStation 5 Digital Edition | Gaming | 5.400.000 | Sangat Baik | Malang | Javir | 087832569328 | product_playstation |
| Mouse Gaming Razer DeathAdder | Gaming | 310.000 | Baik | Solo | Aulia | 083896200880 | product_raze_mouse |

Deskripsi lengkap tiap produk diambil verbatim dari `AppDatabase.kt` baris 47–167 saat menyusun SQL seed.

`imageUrl` lama berupa nama drawable → di-copy ke `reuse/assets/images/<nama>.jpg` dan di-load via resolver asset (§3.8).

### 2.5 Hive Boxes (menggantikan peran SQLite)

| Box Hive | Isi | Menggantikan |
|---|---|---|
| `session` | `device_id` (uuid v4 dibuat sekali saat first-run), `seller_name` (default "Saya") | Peran "data lokal = milikku" pada SQLite lama |
| `product_cache` | JSON string daftar produk (`products_json`) + `cached_at` | `AppDatabase` sebagai sumber baca offline Home |

Keduanya cukup `Box<String>` (key-value sederhana) — **tanpa TypeAdapter custom**, menghindari generate adapter.

---

## 3. Daftar Fitur & Logika Bisnis (Port 1:1 dari Kotlin)

Sumber: `ProductViewModel.kt`, `HomeScreen.kt`, `SellScreen.kt`, `MyItemsScreen.kt`, `EditProductScreen.kt`, `ProductDetailScreen.kt`, komponen.

### 3.1 Pencarian & Filter (Home)

- **Search**: `searchQuery` — pencocokan case-insensitive pada `name`, `location`, dan `description`.
- Judul section dinamis: "Barang Terbaru" (query kosong) → "Hasil Pencarian" (query terisi).
- Trailing icon clear (X) saat query tidak kosong.
- **Filter kategori**: `selectedCategory` default `"Semua"`; pencocokan `equals(category, ignoreCase: true)`.
- Kombinasi: produk lolos jika **(match search) AND (match kategori)**. Home menampilkan semua status (AVAILABLE dan SOLD tetap tampil, dibedakan badge "TERJUAL").
- Empty state: ikon SearchOff + "Tidak ada barang ditemukan" + "Coba gunakan kata kunci atau kategori lain."

### 3.2 Kategori (8 konstanta UI, `CategoryChips.kt`)

`Semua` · `Fashion` · `Sepatu` · `Elektronik` · `Tas` · `Buku` · `Gaming` · `Lainnya`

Kategori bukan tabel database — konstanta aplikasi (`CATEGORIES`). Dropdown di Sell/Edit memakai daftar ini **tanpa** "Semua" (default terpilih = item pertama: "Fashion").

### 3.3 Kondisi Barang (3 konstanta, `SellScreen.kt`)

`Baik` · `Sangat Baik` · `Seperti Baru` — FilterChip di Sell & Edit, default `"Baik"`.

### 3.4 Publikasi Barang (SellScreen → `publishProduct`)

Form + validasi (real-time saat mengetik + re-check saat submit):

| Field | Widget | Validasi | Pesan error |
|---|---|---|---|
| Nama Barang | TextField | tidak boleh kosong | "Nama barang wajib diisi" |
| Kategori | Dropdown readonly | — (selalu terisi default) | — |
| Harga (Rp) | TextField angka | parse Long gagal atau ≤ 0 | "Harga harus lebih dari 0" |
| Kondisi | 3 FilterChip | — (default "Baik") | — |
| Deskripsi | TextField multiline | tidak boleh kosong | "Deskripsi wajib diisi" |
| Lokasi | TextField | tidak boleh kosong | "Lokasi wajib diisi" |
| Nomor WhatsApp | TextField phone | kosong atau panjang < 8 | "Nomor WhatsApp tidak valid" |
| URL Gambar | TextField opsional + preview | kosong → fallback asset converse | — |

Logika `publishProduct`:

- `price` = parsing string → Long (0 jika gagal; ditolak validasi).
- `sellerName` default **"Saya"** (hardcoded di Kotlin); di Flutter diambil dari Hive session (default tetap "Saya").
- Status awal = `AVAILABLE`.
- Sukses → insert → snackbar "✓ Barang berhasil dipublikasikan" → navigasi My Items + reset form.

### 3.5 Edit Barang (EditProductScreen → `updateProduct`)

- Prefill semua field dari produk; URL gambar dapat diganti.
- Validasi identik dengan Sell.
- Simpan → `copyWith` (id, status, device_id, created_at tidak berubah) → snackbar "✓ Barang berhasil diperbarui" → pop back ke My Items.

### 3.6 My Items

- Sumber data: produk dengan `device_id == device_id perangkat` AND `status == filter` (default `AVAILABLE`), urut `created_at desc`.
- Filter chips: "Tersedia" (AVAILABLE) / "Terjual" (SOLD).
- Item card: gambar 90px, nama (1 baris ellipsis), harga, tombol **Edit** (OutlinedButton), tombol **"Tandai Terjual"/"Tandai Tersedia"** (FilledTonalButton), ikon **Delete** (merah).
- Empty state: ikon Inventory2 + "Belum ada barang" + "Barang yang kamu publikasikan akan muncul di sini." + tombol "Jual Barang" → `/sell`.
- **Delete**: AlertDialog "Hapus barang?" — "Barang ini akan dihapus dari My Items." — tombol "Hapus" (merah) / "Batal" → snackbar "✓ Barang berhasil dihapus".

### 3.7 Toggle Status (Terjual ⇄ Tersedia)

- AVAILABLE → SOLD: snackbar "✓ Barang ditandai sebagai terjual".
- SOLD → AVAILABLE: snackbar "✓ Barang tersedia kembali".
- Efek lintas UI: badge "TERJUAL" pada ProductCard & Detail; tombol WhatsApp di Detail **disabled** saat SOLD ("Barang sudah terjual" + ikon CheckCircle).

### 3.8 Resolver Gambar (`rememberImageModel` → `image_resolver.dart`)

Aturan urut (replikasi persis):

1. `imageUrl` kosong → asset fallback `assets/images/product_converse.jpg`.
2. Mulai dengan `http://` / `https://` → `cached_network_image` (errorBuilder → fallback asset converse).
3. Selain itu → dianggap nama asset → `assets/images/<nama>.jpg`.

Sell/Edit memakai **TextField "URL Gambar (opsional)"** + preview — konsisten dengan keputusan "gambar berupa URL/teks" dan menghapus kebutuhan `image_picker`.

### 3.9 Chat WhatsApp (ProductDetail)

- Hanya tampil saat `status == AVAILABLE`; saat SOLD → tombol disabled "Barang sudah terjual".
- Konversi nomor: `08xx...` → `62xx...` (`startsWith("0")` → `"62" + substring(1)`).
- URL: `https://api.whatsapp.com/send?phone=<nomor>&text=<pesan>`.
- Template pesan: `"Halo, saya tertarik dengan barang <nama> (<formatRupiah>) di ReUse. Apakah masih ada?"`.
- Flutter: package `url_launcher` (`launchUrl(..., mode: LaunchMode.externalApplication)`).

### 3.10 Format Harga (`formatRupiah`)

`intl`: `NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0)` — contoh output: `Rp 1.250.000`.

### 3.11 Theme (Material 3, sumber `ui/theme/`)

- Port penuh `Color.kt`: Primary `#1976D2`; gradient brand `#1565C0 → #1976D2 → #42A5F5` (LogoHeader); surface light `#F8F9FF`; surfaceVariant `#E0E2EC`; outline `#74777F`; skema dark lengkap juga di-port.
- Dynamic color Android **dinonaktifkan** (selalu pakai scheme manual light/dark, mengikuti `Theme.kt`).
- Corner radius dominan 12/8/4; spacing 8/12/16; font default (Roboto).

### 3.12 Snackbar Messages (string persis)

- "✓ Barang berhasil dipublikasikan"
- "✓ Barang berhasil diperbarui"
- "✓ Barang ditandai sebagai terjual"
- "✓ Barang tersedia kembali"
- "✓ Barang berhasil dihapus"

### 3.13 Seed & Data Awal

App lama seed 10 produk saat DB kosong. App baru: seed via SQL migration (sekali di Supabase); Flutter **tidak** melakukan seed.

---

## 4. Arsitektur Target `reuse/lib/`

```
reuse/lib/
├── main.dart                       # init Hive + Supabase, MultiProvider, MaterialApp.router
├── models/
│   └── product.dart                # Product + enum ProductStatus + fromMap/toMap (JSON)
├── services/
│   ├── supabase_service.dart       # CRUD Supabase (list / get / insert / update / delete / toggle)
│   ├── hive_service.dart           # init box session & product_cache, device_id, cache
│   └── wa_service.dart             # build URL WhatsApp + url_launcher
├── providers/
│   └── product_provider.dart       # state, derived lists, snackbar queue
├── screens/
│   ├── home_screen.dart
│   ├── sell_screen.dart
│   ├── my_items_screen.dart
│   ├── product_detail_screen.dart
│   ├── edit_product_screen.dart
│   └── widgets/
│       ├── logo_header.dart
│       ├── category_chips.dart
│       └── product_card.dart
├── navigation/
│   └── app_router.dart             # go_router: StatefulShellRoute + /product/:id + /edit/:id
├── theme/
│   └── app_theme.dart              # ThemeData light/dark (port Color.kt)
└── utils/
    ├── constants.dart              # CATEGORIES, CONDITIONS, fallback image
    ├── formatter.dart              # formatRupiah
    └── image_resolver.dart         # resolver URL/asset/fallback
```

Folder wajib AGENTS.md (`models/`, `services/`, `providers/`, `screens/`) semuanya ada.

### 4.1 Dependensi pubspec.yaml

```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^2.0.0        # client Supabase
  hive: ^2.2.3
  hive_flutter: ^1.1.0            # butuh path_provider (transitif)
  provider: ^6.1.0
  go_router: ^14.0.0
  cached_network_image: ^3.3.0
  intl: ^0.19.0                   # formatRupiah
  url_launcher: ^6.2.0            # WhatsApp
  uuid: ^4.4.0                    # generate device_id
```

**Tidak dipakai:** `sqflite` (dihapus total), `image_picker` (keputusan URL teks). Padanan Coil = `cached_network_image`.

### 4.2 Alur Init (`main.dart`)

1. `WidgetsFlutterBinding.ensureInitialized()`.
2. `await Hive.initFlutter()` → open box `session` & `product_cache`.
3. Jika `device_id` belum ada → generate uuid v4 → simpan.
4. `Supabase.initialize(url, anonKey)` (URL & key via `--dart-define`, didokumentasikan di README reuse).
5. `MultiProvider` → `ProductProvider(SupabaseService, HiveService)`.
6. `MaterialApp.router` + theme light/dark + go_router + global `ScaffoldMessenger`.

### 4.3 ProductProvider (padanan ProductViewModel)

State: `allProducts`, `searchQuery`, `selectedCategory = 'Semua'`, `myItemsFilter = AVAILABLE`, `isLoading`, `fromCache`, `snackbarMessage`.

- `loadProducts()`: fetch Supabase → update state → tulis cache Hive. Fetch gagal + cache ada → pakai cache (flag `fromCache`) — mode offline.
- Derived getter: `filteredHomeProducts` (search + kategori), `myItemsProducts` (device_id milikku AND status filter).
- Mutasi: `publishProduct`, `updateProduct`, `deleteProduct`, `toggleStatus` — service call → reload → set snackbar → `clearSnackbar()` setelah tampil.

---

## 5. Rencana Eksekusi (Checklist Bertahap)

Setiap tahap diakhiri `flutter analyze` (0 error) di `./reuse` sebelum lanjut — sesuai AGENTS.md.

**Fase 0 — Fondasi**
- [ ] Salin 10 gambar drawable lama → `reuse/assets/images/*.jpg`, daftarkan di pubspec `assets:`.
- [ ] Tambah dependensi (§4.1), buat struktur folder (§4).
- [ ] Siapkan `migration/001_create_products.sql` + `migration/002_seed_products.sql` (dijalankan manual user di Supabase SQL Editor).

**Fase 1 — Model & Services**
- [ ] `models/product.dart` (fromMap/toMap JSON, enum status).
- [ ] `services/hive_service.dart` (session + cache).
- [ ] `services/supabase_service.dart` (semua query §2.2).
- [ ] `services/wa_service.dart` + `utils/` (constants, formatter, image_resolver). → `flutter analyze`

**Fase 2 — Provider**
- [ ] `providers/product_provider.dart` (state + derived + cache fallback offline). → `flutter analyze`

**Fase 3 — Theme & Router**
- [ ] `theme/app_theme.dart` (port Color.kt penuh light/dark + gradient).
- [ ] `navigation/app_router.dart` (StatefulShellRoute + snackbar global). → `flutter analyze`

**Fase 4 — Komponen & Screen**
- [ ] widgets: logo_header, category_chips, product_card.
- [ ] home_screen, sell_screen, my_items_screen, product_detail_screen, edit_product_screen (semua logika §3).
- [ ] `main.dart` wiring. → `flutter analyze`

**Fase 5 — Verifikasi**
- [ ] `flutter analyze` final: 0 error.
- [ ] Uji manual: publish → muncul di My Items; toggle terjual/tersedia; edit; hapus; search & filter kategori; launch WhatsApp; offline → cache tampil.

---

## 6. Risiko & Catatan

1. **RLS tanpa auth** — write terbuka berarti siapa pun bisa mengubah data via API. Diterima untuk lingkup UTS; opsi header `x-device-id` tersedia bila ingin diperketat (§2.3).
2. **`device_id` Hive hilang saat uninstall** → barang lama tidak muncul lagi di My Items perangkat tersebut (tetap ada di katalog). Konsisten dengan keputusan "tanpa auth".
3. **URL gambar eksternal mati** → `cached_network_image` errorBuilder → fallback asset converse (ditangani di resolver §3.8).
4. **Urutan produk** — app lama `ORDER BY id DESC`; app baru `created_at DESC` dengan seed timestamp mundur agar tampilan urut identik.
5. **Kolom `price` bigint** — Rupiah tanpa desimal, aman di Postgres.
