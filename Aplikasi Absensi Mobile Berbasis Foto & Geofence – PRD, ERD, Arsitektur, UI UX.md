# Aplikasi Absensi Mobile Berbasis Foto & Geofence

Dec 1, 2026 · @rizqi

## 1. Ringkasan & Aturan Bisnis

Aplikasi ini memungkinkan pekerja mencatat kehadiran lewat foto selfie yang diambil langsung (realtime) dari kamera, hanya jika posisi GPS-nya berada dalam radius tertentu dari kantor, dan status absennya ditentukan otomatis oleh jam server (WIB).

**Tujuan produk**

- Menghilangkan absen titip dan manipulasi lokasi dengan verifikasi wajah live + geofence.
- Menghitung keterlambatan dan lembur secara otomatis dan akurat sampai satuan menit.
- Memberi HR/admin data kehadiran yang siap dipakai untuk rekap dan penggajian.

**Aturan jam kerja** (semua waktu mengacu ke jam server, zona WIB / Asia/Jakarta)

| Kejadian | Jam absen | Status | Perhitungan |
| --- | --- | --- | --- |
| Absen masuk | 07:00 – 08:00 | Tepat waktu | Tercatat sebagai absen masuk |
| Absen masuk | Setelah 08:00 | Telat | Menit telat = jam absen − 08:00 |
| Absen keluar | 16:00 – 17:00 | Pulang normal | Tercatat sebagai absen keluar |
| Absen keluar | Setelah 17:00 | Lembur | Menit lembur = jam absen keluar − 17:00 (per menit) |

**Aturan lokasi (geofence)**

- Setiap kantor/lokasi kerja punya titik koordinat dan radius (meter) yang diatur admin; absen hanya diterima bila jarak pekerja ke titik kantor ≤ radius.
- Jarak dihitung dengan rumus Haversine di server, bukan hanya di perangkat.
- Absen ditolak bila terdeteksi lokasi palsu (mock location) atau akurasi GPS terlalu rendah.

**Aturan foto (scan wajah realtime)**

- Foto hanya boleh dari kamera depan secara langsung, tanpa unggah dari galeri.
- Sistem menjalankan liveness check (memastikan wajah hidup, bukan foto/layar) lalu mencocokkan wajah dengan data wajah yang didaftarkan pekerja.

**Asumsi yang saya ambil** (bagian yang tidak Anda sebutkan; mudah diubah lewat konfigurasi)

- Absen masuk sebelum 07:00 belum dibuka; absen keluar sebelum 16:00 ditolak kecuali ada izin pulang cepat yang disetujui.
- Absen masuk setelah 08:00 tetap diterima sebagai telat sampai batas akhir yang bisa diatur (default 12:00); lewat itu dianggap tidak hadir sampai ada koreksi dari admin.
- Lembur dimulai tepat 17:00:00 dan berakhir saat pekerja absen keluar (atau otomatis ditutup sistem pada batas harian yang diatur).
- Radius default 100 meter per lokasi (nilai awal saja; Anda bisa tentukan sendiri).

## 2. PRD (Product Requirements Document)

MVP-nya adalah aplikasi mobile untuk pekerja (absen, riwayat, lembur) ditambah panel web sederhana untuk admin/HR (kelola lokasi, pekerja, koreksi, dan laporan).

### 2.1 Latar belakang & masalah

- Absen manual atau fingerprint mudah dititipkan dan sulit direkap.
- Keterlambatan dan lembur dihitung manual sehingga rawan selisih dan sengketa.
- Perusahaan butuh bukti kehadiran yang terikat pada lokasi, waktu, dan wajah pekerja.

### 2.2 Persona

| Persona | Kebutuhan utama | Perangkat |
| --- | --- | --- |
| Pekerja | Absen cepat (di bawah 10 detik), tahu status telat/tepat waktu, melihat riwayat dan jam lembur sendiri | Android/iOS |
| Admin/HR | Mengatur lokasi, radius, jam kerja; memantau kehadiran; mengoreksi data; ekspor laporan | Web dashboard |
| Atasan (opsional) | Melihat kehadiran dan lembur tim | Web / mobile |

### 2.3 User stories (prioritas MVP)

| ID | Sebagai | Saya ingin | Agar | Prioritas |
| --- | --- | --- | --- | --- |
| US-01 | Pekerja | mendaftarkan wajah saat aktivasi akun | absen bisa diverifikasi | Wajib |
| US-02 | Pekerja | absen masuk dengan scan wajah live di area kantor | kehadiran saya tercatat sah | Wajib |
| US-03 | Pekerja | melihat status tepat waktu atau telat beserta menit telatnya | saya tahu hasil absen | Wajib |
| US-04 | Pekerja | absen keluar pada 16:00–17:00 | jam pulang tercatat | Wajib |
| US-05 | Pekerja | lembur terhitung otomatis per menit bila absen keluar lewat 17:00 | jam lembur saya akurat | Wajib |
| US-06 | Pekerja | melihat riwayat harian dan rekap bulanan | saya bisa memeriksa data sendiri | Wajib |
| US-07 | Pekerja | mengajukan koreksi atau izin jika absen gagal | kasus khusus tetap tertangani | Penting |
| US-08 | Admin | mengatur lokasi kantor, radius, dan jam kerja | aturan sesuai kebijakan | Wajib |
| US-09 | Admin | melihat dan mengekspor laporan kehadiran, telat, lembur | rekap gaji lebih cepat | Wajib |
| US-10 | Admin | menyetujui/menolak koreksi dan menandai absen mencurigakan | data tetap tepercaya | Penting |

### 2.4 Kebutuhan fungsional

1. **Autentikasi:** login dengan ID pekerja dan PIN/password; satu akun terikat ke satu perangkat terdaftar (ganti perangkat butuh persetujuan admin).
2. **Pendaftaran wajah:** ambil beberapa foto wajah dari sudut berbeda, simpan sebagai template wajah (embedding), bukan hanya gambar mentah.
3. **Absen masuk/keluar:** buka kamera → cek GPS → cek jarak ke lokasi → liveness + pencocokan wajah → server menetapkan status berdasar jam server → tampilkan hasil.
4. **Penentuan status otomatis:** tepat waktu, telat (dengan menit telat), pulang normal, lembur (dengan menit lembur), sesuai aturan di bagian 1.
5. **Geofence:** validasi jarak Haversine di server; dukung lebih dari satu lokasi per perusahaan dan penugasan pekerja ke lokasi tertentu.
6. **Anti-kecurangan:** deteksi mock location, perangkat root/jailbreak, waktu perangkat tidak wajar, dan foto yang bukan dari kamera langsung.
7. **Riwayat & rekap:** daftar absen harian, total telat, total menit lembur per hari dan per bulan.
8. **Koreksi & izin:** pengajuan koreksi absen dengan alasan dan lampiran, alur persetujuan admin.
9. **Notifikasi:** pengingat jam absen masuk dan keluar, hasil absen, status koreksi.
10. **Panel admin:** CRUD pekerja, lokasi, jadwal; dashboard kehadiran harian; laporan ekspor (CSV/XLSX).
11. **Audit log:** setiap absen, koreksi, dan perubahan konfigurasi tercatat beserta pelakunya.

### 2.5 Alur absensi (ringkas)

1. Pekerja membuka aplikasi dan memilih Absen Masuk atau Absen Keluar sesuai jam yang tersedia.
2. Aplikasi meminta izin kamera dan lokasi, lalu mengambil koordinat GPS beserta akurasinya.
3. Aplikasi menampilkan jarak ke kantor; bila di luar radius, tombol scan dinonaktifkan dan pekerja diberi arahan.
4. Pekerja mengambil selfie live; aplikasi menjalankan tantangan liveness (misalnya berkedip atau menoleh).
5. Foto, koordinat, dan data perangkat dikirim ke server; server memeriksa jarak, jam, wajah, dan integritas perangkat.
6. Server menyimpan hasil dengan status (tepat waktu, telat, pulang normal, lembur) dan mengirim balik ke aplikasi.

### 2.6 Edge case yang harus ditangani

- **Tepat di batas jam:** 08:00:00 masih tepat waktu, 08:00:01 sudah telat; 17:00:00 bukan lembur, lembur dihitung setelah itu. Penentuan memakai jam server, bukan jam perangkat.
- **Sinyal buruk saat absen:** permintaan diberi ID unik (idempotency) agar tidak tercatat ganda; absen offline tidak diterima di MVP karena jam harus dari server.
- **Wajah tidak cocok:** beri maksimal 3 percobaan, lalu absen ditandai untuk tinjauan admin.
- **Lupa absen keluar:** sistem menutup hari otomatis pada batas yang diatur dan menandainya perlu koreksi.
- **Lembur lintas hari:** lembur dihitung ke tanggal kerja yang sama dengan absen masuk.
- **Hari libur dan akhir pekan:** daftar hari libur dikelola admin; aturan lembur di hari libur dikonfirmasi terpisah.

### 2.7 Kebutuhan non-fungsional

- **Kinerja:** proses absen selesai dalam 5 detik pada koneksi 4G normal.
- **Keamanan:** TLS pada semua trafik, token berumur pendek, foto dan template wajah terenkripsi saat disimpan.
- **Privasi:** data wajah adalah data pribadi; perlu persetujuan eksplisit pekerja dan kepatuhan UU Pelindungan Data Pribadi (UU PDP) serta kebijakan retensi data.
- **Ketersediaan:** target 99,5% pada jam absen (07:00–08:00 dan 16:00–17:00 adalah jam puncak).
- **Skalabilitas:** lonjakan serentak saat jam puncak; absen diproses lewat antrean untuk tugas berat (pencocokan wajah).
- **Kompatibilitas:** Android 8+ dan iOS 14+.

### 2.8 Metrik sukses

| Metrik | Target awal |
| --- | --- |
| Waktu rata-rata proses absen | di bawah 10 detik dari tombol sampai hasil |
| Tingkat absen berhasil percobaan pertama | di atas 90% |
| Kasus absen titip atau lokasi palsu yang lolos | mendekati 0 (diukur lewat audit sampel) |
| Selisih hitungan lembur/telat dibanding koreksi manual | di bawah 1% |

### 2.9 Cakupan MVP dan di luar cakupan

- **MVP:** semua user story berprioritas Wajib dan Penting di atas.
- **Fase berikutnya:** shift berganda, integrasi penggajian, persetujuan lembur sebelum dikerjakan, absen di luar kantor dengan penugasan, dashboard analitik.

### 2.10 Pertanyaan terbuka

- Berapa radius yang diinginkan per lokasi dan apakah ada lebih dari satu kantor?
- Apakah lembur perlu persetujuan atasan sebelum dihitung, atau otomatis?
- Bagaimana perlakuan absen masuk sebelum 07:00 dan pulang sebelum 16:00?
- Apakah ada batas maksimal lembur per hari dan tarif berbeda untuk hari libur?

## 3. ERD (Entity Relationship Diagram)

Model data berpusat pada tabel attendances: satu baris per pekerja per hari, dengan setiap scan (masuk atau keluar) tersimpan terpisah di attendance\_events sebagai bukti.

&#91;embedded content: ERD · 8 entitas, 7 relasi 1-ke-banyak\]

Pekerja (employees) terhubung ke lokasi kerjanya, punya template wajah dan perangkat terdaftar; hasil harian ada di attendances, bukti scan di attendance\_events, dan pengajuan koreksi di correction\_requests.

### 3.1 Kamus data

| Tabel | Kolom penting | Fungsi |
| --- | --- | --- |
| locations | id, name, address, latitude, longitude, radius\_m | Titik kantor dan radius geofence (meter) |
| work\_schedules | id, location\_id, checkin\_open, checkin\_late\_after, checkout\_open, overtime\_after, checkin\_cutoff | Aturan jam: 07:00, 08:00, 16:00, 17:00, batas akhir absen masuk (default 12:00) |
| employees | id, employee\_code, name, pin\_hash, role, location\_id, is\_active | Akun pekerja dan admin; role = worker, admin, atau supervisor |
| face\_templates | id, employee\_id, embedding, enrolled\_at | Template wajah terenkripsi hasil pendaftaran, bukan foto mentah |
| devices | id, employee\_id, device\_uid, platform, is\_approved, registered\_at | Satu akun terikat ke perangkat yang disetujui |
| attendances | id, employee\_id, work\_date, check\_in\_at, in\_status, late\_minutes, check\_out\_at, out\_status, overtime\_minutes | Ringkasan harian; in\_status = on\_time atau late, out\_status = normal atau overtime |
| attendance\_events | id, attendance\_id, event\_type, server\_time, photo\_path, latitude, longitude, accuracy\_m, distance\_m, face\_score, liveness\_score, mock\_flag, device\_id, idempotency\_key, result | Bukti setiap scan, termasuk yang ditolak |
| correction\_requests | id, attendance\_id, reason, attachment\_path, status, reviewed\_by, reviewed\_at | Pengajuan koreksi dan keputusan admin |
| holidays | id, holiday\_date, name | Hari libur (berdiri sendiri, tanpa relasi ke tabel lain) |
| audit\_logs | id, actor\_id, action, entity, entity\_id, created\_at | Jejak perubahan data dan konfigurasi (berdiri sendiri) |

### 3.2 Nilai status dan hasil scan

- **in\_status:** on\_time (absen 07:00–08:00) atau late (setelah 08:00).
- **out\_status:** normal (16:00–17:00) atau overtime (setelah 17:00).
- **result (attendance\_events):** accepted, rejected\_outside\_radius, rejected\_face\_mismatch, rejected\_liveness, rejected\_mock\_location, rejected\_time\_window.

### 3.3 Constraint, indeks, dan aturan hitung

- Unik (employee\_id, work\_date) di attendances: tepat satu baris harian per pekerja.
- Unik idempotency\_key di attendance\_events: permintaan yang terkirim ulang tidak tercatat ganda.
- Indeks pada attendances (work\_date) dan (employee\_id, work\_date) untuk laporan bulanan.
- late\_minutes = menit antara 08:00 dan check\_in\_at bila lewat 08:00, selain itu 0. overtime\_minutes = menit antara 17:00 dan check\_out\_at bila lewat 17:00, selain itu 0. Keduanya dihitung di server dan disimpan.
- Waktu disimpan dalam UTC (timestamptz) dan ditampilkan dalam WIB; foto disimpan di object storage, database hanya menyimpan path-nya.

## 4. Arsitektur Sistem

Aplikasi mobile hanya mengumpulkan foto, GPS, dan data perangkat; jam, jarak, wajah, dan status absen diputuskan di server supaya tidak bisa dimanipulasi dari ponsel.

&#91;embedded content: Arsitektur · 2 klien, gateway, 3 layanan, 3 penyimpanan data\]

Attendance Service adalah inti aturan bisnis; Face Service memverifikasi wajah dan liveness; lapisan data menyimpan hasil, foto, dan antrean.

### 4.1 Pilihan teknologi (rekomendasi)

| Lapisan | Pilihan | Alasan |
| --- | --- | --- |
| Aplikasi mobile | Flutter (satu basis kode Android dan iOS), plugin kamera dan geolocator | Pengembangan lebih cepat dan konsisten di dua platform |
| Backend | NestJS (TypeScript), REST API | Terstruktur, mudah diuji, cocok untuk layanan modular |
| Pengenalan wajah | Layanan cloud dengan fitur liveness (misalnya AWS Rekognition atau Azure Face) atau model sendiri seperti InsightFace | Pilih berdasarkan biaya, akurasi, dan kebijakan data pribadi |
| Database | PostgreSQL (PostGIS opsional untuk query jarak) | Relasional, kuat untuk laporan dan transaksi |
| Cache dan antrean | Redis dengan antrean job | Idempotency, cache, dan tugas tinjauan |
| Penyimpanan foto | Object storage kompatibel S3, bucket privat | Murah, terenkripsi, akses lewat URL berumur pendek |
| Notifikasi | Firebase Cloud Messaging (Android dan iOS) | Pengingat jam absen dan status koreksi |
| Panel admin | React / Next.js | Dashboard dan laporan berbasis web |

### 4.2 Alur satu request absen

1. Aplikasi mengirim foto, koordinat, akurasi GPS, ID perangkat, idempotency key, dan token ke API Gateway.
2. Gateway memeriksa token, ukuran, dan batas request.
3. Attendance Service membaca jam server (WIB) dan memeriksa apakah masih dalam jendela absen masuk (07:00 ke atas) atau keluar (16:00 ke atas).
4. Attendance Service menghitung jarak Haversine ke lokasi pekerja dan menolak bila lebih jauh dari radius atau terdeteksi mock location.
5. Foto dikirim ke Face Service untuk liveness dan pencocokan dengan template; skor dikembalikan.
6. Bila semua lolos, sistem menulis attendance\_events (accepted) dan memperbarui attendances: status, menit telat, dan menit lembur.
7. Aplikasi menerima hasil; kasus yang diragukan masuk antrean tinjauan admin.

### 4.3 Anti-kecurangan

- Jam selalu dari server; jam perangkat hanya dipakai sebagai petunjuk anomali.
- Android memakai Play Integrity API dan iOS memakai App Attest untuk memastikan aplikasi asli dan perangkat tidak dimodifikasi.
- Deteksi mock location, root/jailbreak, dan akurasi GPS buruk; absen ditolak atau ditandai.
- Satu akun terikat ke satu perangkat; ganti perangkat perlu persetujuan admin.
- Foto harus berasal dari kamera langsung, dengan liveness aktif (berkedip/menoleh) dan pemeriksaan di server.

### 4.4 Keamanan dan privasi data

- TLS untuk semua trafik; token akses berumur pendek dengan refresh token.
- Template wajah dan foto dienkripsi saat disimpan; kunci disimpan di layanan manajemen kunci (KMS).
- Peran akses terpisah untuk pekerja, supervisor, dan admin; semua perubahan tercatat di audit\_logs.
- Pekerja menyetujui penggunaan data biometrik saat pendaftaran wajah; tentukan kebijakan retensi foto (misalnya 90 hari) dan penghapusan data saat pekerja keluar, sesuai UU PDP.

### 4.5 Deployment dan skala

- Tiga lingkungan: development, staging, production, dengan CI/CD dan container (Docker).
- Autoscaling pada jam puncak 07:00–08:00 dan 16:00–17:00; ukuran antrean dan latensi Face Service dipantau.
- Backup database harian dan pemulihan ke titik waktu tertentu; hosting di region Indonesia bila kebijakan perusahaan mensyaratkan data tetap di dalam negeri.
- Monitoring dan alert: tingkat absen gagal, latensi API, dan lonjakan penolakan wajah atau lokasi.

## 5. UI/UX

Pekerja menyelesaikan absen dalam satu alur pendek: radius dicek otomatis, wajah discan, status langsung tampil; layar lain hanya untuk riwayat, lembur, dan koreksi.

### 5.1 Peta layar aplikasi pekerja

| Layar | Tujuan | Elemen utama |
| --- | --- | --- |
| Login | Masuk dengan ID pekerja dan PIN | Kolom ID, PIN, tombol Masuk, bantuan lupa PIN |
| Aktivasi dan daftar wajah | Pertama kali: setujui penggunaan data wajah dan daftarkan wajah | Persetujuan data biometrik, panduan foto dari beberapa sudut, hasil pendaftaran |
| Beranda | Titik awal absen harian | Jam server, jendela waktu, indikator radius, tombol absen utama |
| Scan absen | Ambil foto live dan verifikasi | Kamera depan, bingkai wajah, instruksi liveness, status GPS |
| Hasil absen | Menampilkan status | Tepat waktu / telat (menit) / pulang normal / lembur (menit), jarak, jam |
| Riwayat | Memeriksa absen sebelumnya | Rekap telat dan lembur, daftar harian, filter bulan |
| Detail absen dan koreksi | Melihat bukti dan mengajukan koreksi | Foto, lokasi, status, form alasan dan lampiran |
| Lembur | Total dan rincian lembur | Total menit, aturan, daftar per hari |
| Profil | Pengaturan akun | Perangkat terdaftar, ubah PIN, kebijakan privasi, keluar |

### 5.2 Alur utama: Beranda, scan wajah, hasil

&#91;embedded content: Wireframe pekerja · Beranda, Scan Absen, Hasil Absen\]

Tombol absen pada Beranda hanya aktif bila jendela waktu terbuka dan pekerja berada dalam radius; setelah scan, hasil langsung menyebut status dan menitnya.

### 5.3 Riwayat, lembur, dan kondisi di luar radius

&#91;embedded content: Wireframe pekerja · Riwayat, Lembur, di luar radius\]

Riwayat menandai telat dan lembur dalam menit; layar lembur menjelaskan aturan 17:00 dan perhitungan per menit; di luar radius, scan dinonaktifkan dan pekerja diarahkan mengajukan koreksi.

### 5.4 State dan pesan error

| Kondisi | Tampilan | Tindakan pekerja |
| --- | --- | --- |
| Di luar radius | Peta, jarak, dan batas radius; tombol scan nonaktif | Mendekat ke kantor atau ajukan koreksi lokasi |
| Mock location / perangkat tidak aman | Pesan bahwa lokasi tidak valid; absen ditolak | Matikan lokasi palsu, hubungi admin |
| Belum waktunya absen | Tombol nonaktif disertai jam dibukanya (07:00 atau 16:00) | Menunggu jendela waktu |
| Wajah tidak cocok | Pesan tidak cocok, sisa percobaan (maksimal 3) | Perbaiki cahaya dan posisi, coba lagi |
| Liveness gagal | Petunjuk ulang (misalnya kedipkan mata) | Ulangi tantangan |
| Sinyal buruk atau timeout | Pesan sinyal lemah; request aman diulang (idempotent) | Coba lagi, absen tidak tercatat ganda |
| Izin kamera atau lokasi ditolak | Penjelasan kenapa izin diperlukan dan tombol ke Pengaturan | Mengaktifkan izin |
| Perangkat belum terdaftar | Pesan bahwa akun terikat perangkat lain | Minta persetujuan admin |
| Sudah absen | Menampilkan jam absen yang tercatat | Tidak ada, hanya informasi |

### 5.5 Kode warna status

| Status | Warna | Catatan |
| --- | --- | --- |
| Tepat waktu, pulang normal | Hijau | Selalu disertai ikon centang dan teks |
| Telat | Merah | Menampilkan menit telat |
| Lembur | Biru | Menampilkan menit lembur |
| Ditolak | Merah | Disertai alasan yang jelas |
| Menunggu tinjauan | Kuning | Wajah ragu-ragu atau koreksi belum diputuskan |

### 5.6 Prinsip desain dan aksesibilitas

- Satu aksi utama per layar; tombol utama berukuran besar (minimal 48 dp) dan mudah dijangkau ibu jari.
- Status tidak hanya dibedakan dengan warna, tetapi juga ikon dan teks.
- Waktu selalu dalam WIB dan berasal dari server; pekerja melihat jam yang sama dengan yang dipakai sistem.
- Instruksi kamera singkat dan bertahap (posisi wajah, lalu liveness), dengan peringatan bila cahaya redup.
- Bahasa Indonesia sederhana, pesan error menyebut penyebab dan langkah berikutnya.
- Mendukung mode gelap, ukuran teks sistem, dan pembaca layar pada elemen utama.
- Notifikasi pengingat sebelum jendela absen tutup (menjelang 08:00 dan 17:00).

### 5.7 Layar panel admin (web)

| Layar | Fungsi |
| --- | --- |
| Dashboard hari ini | Jumlah hadir, telat, belum absen, lembur; daftar absen yang perlu ditinjau |
| Pekerja | Tambah/ubah pekerja, penugasan lokasi, reset perangkat dan data wajah |
| Lokasi dan radius | Peta dengan titik kantor dan lingkaran radius yang bisa digeser |
| Jadwal dan aturan | Jam 07:00, 08:00, 16:00, 17:00, batas akhir absen masuk, hari libur |
| Laporan | Rekap kehadiran, telat, dan lembur per menit; ekspor CSV/XLSX |
| Koreksi dan tinjauan | Setujui atau tolak koreksi; lihat foto, lokasi, dan skor wajah |
| Audit log | Riwayat perubahan konfigurasi dan keputusan admin |
