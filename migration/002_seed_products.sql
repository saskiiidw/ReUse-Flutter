-- ============================================================
-- Migration 002: Seed 10 produk awal
-- Sumber: AppDatabase.kt populateDatabase() (deskripsi verbatim)
-- device_id = 'seed-data' (tampil di katalog semua perangkat,
-- tidak muncul di My Items perangkat lain).
-- created_at mundur agar urutan identik dengan ORDER BY id DESC
-- (paling baru di atas = Nike Air Jordan).
-- ============================================================

insert into public.products
    (device_id, name, category, price, condition, description, location, image_url, seller_name, whatsapp, status, created_at)
values
    ('seed-data', 'Nike Air Jordan High OG', 'Sepatu', 1250000, 'Sangat Baik',
     'Sepatu Nike Air Jordan High OG kondisi sangat terawat, pemakaian wajar, box masih ada.',
     'Surabaya', 'product_nike_air_high', 'Agastya', '082326698593', 'AVAILABLE', now() - interval '10 minutes'),

    ('seed-data', 'Converse Chuck Taylor All Star', 'Sepatu', 350000, 'Baik',
     'Converse Chuck 70s hitam, size 42, sole masih tebal dan nyaman dipake harian.',
     'Purwokerto', 'product_converse', 'Diaz', '081226648848', 'AVAILABLE', now() - interval '20 minutes'),

    ('seed-data', 'Celana Jeans Levi''s 501 Original', 'Fashion', 280000, 'Seperti Baru',
     'Jeans Levi''s 501 size 32, warna navy gelap, baru dipakai 2x dijual karena salah ukuran.',
     'Purwokerto', 'product_levi_s', 'Ratu', '082272105386', 'AVAILABLE', now() - interval '30 minutes'),

    ('seed-data', 'Hoodie Oversize Vintage', 'Fashion', 120000, 'Baik',
     'Hoodie bahan fleece tebal warna washed grey, style streetwear boxy fit.',
     'Bandung', 'product_hoodie', 'Naila', '08214395372', 'AVAILABLE', now() - interval '40 minutes'),

    ('seed-data', 'VGA Aorus RTX 5090 Extreme', 'Elektronik', 25000000, 'Sangat Baik',
     'VGA Monster Aorus Extreme RTX 5090, kelengkapan fullset dus, garansi resmi aktif.',
     'Semarang', 'product_aorus_5090', 'Naira', '081392854887', 'AVAILABLE', now() - interval '50 minutes'),

    ('seed-data', 'Headphone Wireless Studio', 'Elektronik', 250000, 'Sangat Baik',
     'Headphone Bluetooth bass mantap, batre tahan 20 jam, mulus seperti baru.',
     'Jakarta', 'product_headphone', 'Nayla', '085788066564', 'AVAILABLE', now() - interval '60 minutes'),

    ('seed-data', 'Tas Ransel Adidas Preloved', 'Tas', 180000, 'Baik',
     'Backpack Adidas kapasitas 25L, muat laptop 15 inch, jahitan masih sangat kuat.',
     'Purwokerto', 'product_adidas_backpack', 'Agastya', '082326698593', 'AVAILABLE', now() - interval '70 minutes'),

    ('seed-data', 'Mechanical Keyboard RGB Custom', 'Gaming', 420000, 'Sangat Baik',
     'Mechanical keyboard 75% hot-swappable yellow switch, suara thocky, RGB bright.',
     'Yogyakarta', 'product_mechanical_keyboard', 'Saski', '085702281043', 'AVAILABLE', now() - interval '80 minutes'),

    ('seed-data', 'PlayStation 5 Digital Edition', 'Gaming', 5400000, 'Sangat Baik',
     'PS5 Slim Digital edition, dapet 1 DualSense controller, kabel lengkap, mulus 98%.',
     'Malang', 'product_playstation', 'Javir', '087832569328', 'AVAILABLE', now() - interval '90 minutes'),

    ('seed-data', 'Mouse Gaming Razer DeathAdder', 'Gaming', 310000, 'Baik',
     'Mouse gaming ergonomic Razer, sensor presisi 20K DPI, klik masih empuk.',
     'Solo', 'product_raze_mouse', 'Aulia', '083896200880', 'AVAILABLE', now() - interval '100 minutes');
