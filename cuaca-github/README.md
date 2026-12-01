# Laporan Cuaca Direksi Keet Bumi Karsa

Web laporan cuaca (Cerah / Gerimis / Hujan) untuk Direksi Keet Bumi Karsa, Jl. Daendels, Desa Geparang,
Kec. Purwodadi, Kab. Purworejo. Data dari BMKG (kode wilayah 33.06.03.2012), diambil otomatis setiap jam
oleh GitHub Actions dan disimpan per tanggal di folder `data/`.

## Isi folder

| File | Fungsi |
|---|---|
| `index.html` | Halaman web |
| `ambil-cuaca.ps1` | Skrip pengambil data BMKG |
| `.github/workflows/update-cuaca.yml` | Jadwal otomatis setiap jam |
| `data/YYYY-MM-DD.json` | Arsip cuaca per tanggal |
| `data/latest.json`, `data/index.json` | Prakiraan terbaru dan daftar tanggal |

## Cara memasang (sekali saja, sekitar 10 menit)

1. **Akun GitHub.** Buka https://github.com dan daftar atau masuk.
2. **Buat repository baru.** Klik tombol **+** di kanan atas, pilih **New repository**.
   - Repository name: `cuaca-bumi-karsa`
   - Pilih **Public**
   - Jangan centang "Add a README"
   - Klik **Create repository**
3. **Upload file.** Di halaman repo yang masih kosong, klik tautan **uploading an existing file**.
   Buka folder `cuaca-github` di komputer, pilih **semua isinya** (termasuk folder `.github`, `data`,
   dan file `.nojekyll`), lalu seret ke halaman GitHub. Klik **Commit changes**.
   - Periksa bahwa file `.github/workflows/update-cuaca.yml` ikut terupload. Kalau tidak ada, klik
     **Add file > Create new file**, ketik nama `.github/workflows/update-cuaca.yml`, tempel isi file
     tersebut, lalu **Commit changes**.
4. **Izinkan workflow menyimpan data.** Buka **Settings > Actions > General**, bagian
   **Workflow permissions**, pilih **Read and write permissions**, klik **Save**.
5. **Aktifkan web.** Buka **Settings > Pages**. Pada **Source** pilih **Deploy from a branch**,
   Branch **main** dan folder **/ (root)**, klik **Save**. Tunggu 1 sampai 2 menit, lalu alamat web muncul
   di bagian atas halaman itu, bentuknya: `https://NAMA-AKUN.github.io/cuaca-bumi-karsa/`
6. **Jalankan pertama kali.** Buka tab **Actions**, pilih **Update cuaca BMKG**, klik **Run workflow**.
   Tunggu sampai muncul tanda centang hijau. Setelah itu workflow berjalan sendiri setiap jam.

## Kalau ada masalah

- **Tanda silang merah di Actions:** klik run tersebut untuk melihat pesannya. Jika errornya dari BMKG
  (koneksi ditolak atau timeout), kemungkinan BMKG membatasi akses dari server luar negeri.
- **Workflow berhenti:** GitHub bisa menonaktifkan jadwal otomatis pada repo yang lama tidak aktif.
  Buka tab **Actions** dan klik **Enable workflow** bila muncul.
- Jadwal GitHub kadang terlambat beberapa menit sampai sekitar setengah jam. Itu normal.
