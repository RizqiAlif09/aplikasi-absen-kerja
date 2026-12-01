# Dasbor Admin SDM & Kehadiran

Aplikasi mandiri berbasis Vite, React, dan TypeScript. Seluruh kode dasbor berada di `admin/` dan menggunakan API backend tanpa data contoh.

## Menjalankan secara lokal

```sh
npm install
copy .env.example .env
npm run dev
```

Atur `VITE_API_URL` ke URL dasar API (nilai bawaan: `http://localhost:3001/api`). Server API harus mengizinkan origin dasbor melalui CORS.

Masuk menggunakan kode karyawan dan PIN yang disediakan backend. Kredensial tidak disimpan dalam aplikasi. Token akses hanya disimpan di memori dan akan hilang saat halaman dimuat ulang atau pengguna keluar.

## Kontrak API

Dasbor mengirim `Authorization: Bearer <accessToken>` pada semua permintaan `/admin/*`.

- `POST /auth/login` menerima `{ employeeCode, pin }`.
- `POST /admin/employees` mengirim `{ name, employeeCode, pin, role, jobTitle, locationId }`.
- `POST /admin/locations` mengirim `{ name, address, latitude, longitude, radiusM }`; koordinat dan radius dikirim sebagai angka.
- Endpoint dasbor, jadwal, koreksi, laporan, dan ekspor CSV mengikuti kontrak API MVP.
