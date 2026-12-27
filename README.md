# Debian Automated Server Setup (Preseed & Post-Install)

Proyek ini berisi kumpulan konfigurasi dan skrip otomatis untuk melakukan instalasi sistem operasi **Debian Linux** secara otomatis (*unattended installation*) hingga siap digunakan sebagai **Web Server (LAMP Stack)** yang dapat diakses secara *online* menggunakan Tailscale Funnel.

Dokumentasi ini dirancang agar mudah dipahami bahkan bagi Anda yang baru pertama kali belajar tentang administrasi server Linux.

---

## 📋 Apa Saja yang Ada di Proyek Ini?

Berdasarkan isi file yang Anda miliki, proyek ini mencakup **3 komponen utama**:

1. **`preseed.cfg` (Otomatisasi Instalasi Debian)**
   File ini berfungsi sebagai "jawaban otomatis" untuk semua pertanyaan yang biasanya muncul saat menginstal Debian (seperti bahasa, zona waktu, pembuatan akun, hingga pembagian partisi hard disk).
2. **Konfigurasi Repositori Debian (Format DEB822 `.sources`)**
   File sumber aplikasi resmi dari Debian yang sudah mencakup paket utama (`main`), dukungan driver/firmware perangkat keras (`non-free-firmware`), pembaruan keamanan (`security`), hingga paket *debug*.
3. **Skrip Otomasi Pasca-Instalasi (Bash Script)**
   Skrip yang dijalankan setelah Debian terinstal untuk menyulap server kosong menjadi Web Server lengkap dengan **Apache, MariaDB (MySQL), PHP, Python**, memori tambahan (**Swap**), serta akses jaringan publik (**Tailscale**).

---

## ⚙️ Detail Pengaturan di `preseed.cfg`

Saat proses instalasi berjalan, file `preseed.cfg` akan menerapkan pengaturan berikut secara otomatis:

| Pengaturan | Nilai Default | Penjelasan untuk Pemula |
| :--- | :--- | :--- |
| **Bahasa & Keyboard** | `en_US` / `us` | Bahasa sistem menggunakan Bahasa Inggris dengan tata letak keyboard standar US. |
| **Negara & Zona Waktu** | `ID` / `Asia/Jakarta` | Lokasi disetel ke Indonesia dengan zona waktu WIB (`Asia/Jakarta`). |
| **Jaringan** | Nonaktif (`false`) | Saat instalasi, konfigurasi jaringan otomatis dilewati (berguna untuk instalasi via CD/DVD offline agar tidak lama menunggu *timeout*). |
| **Akun Pengguna** | Username: `romziyayan`<br>Password: `123` | Akun pengguna standar yang otomatis dibuat. *(**Catatan Keamanan:** Segera ganti password ini setelah instalasi selesai!)* |
| **Partisi Disk** | `/dev/sda` (Metode `regular` / `atomic`) | Seluruh hard disk utama (`/dev/sda`) akan diformat dan digabung menjadi satu partisi utama secara otomatis tanpa konfirmasi. |
| **Paket Tambahan** | `openssh-server` | Menginstal SSH agar server bisa dikendalikan dari jarak jauh (*remote*). |
| **Bootloader** | GRUB | Terinstal otomatis di partisi *boot* utama. |

---

## 🚀 Apa yang Dilakukan oleh Skrip Pasca-Instalasi?

Bagian skrip Bash di proyek Anda bertugas menyiapkan server agar siap dipakai untuk *development* maupun *hosting* web sederhana. Berikut langkah-langkah yang dilakukan secara berurutan:

1. **Memperbarui Daftar Repositori (`stable.sources`)**
   - Mem-backup file repositori lama (`sources.list` dan `debian.sources`).
   - Memasang konfigurasi repositori modern (`.sources`) yang mencakup `stable`, `stable-updates`, `stable-backports`, `security`, dan `debug` lengkap dengan komponen `main`, `contrib`, `non-free`, dan `non-free-firmware`.
2. **Membuat Memori Swap (1 GB)**
   - Membuat file `/swap` sebesar **1025 MB** sebagai memori cadangan apabila RAM fisik server penuh.
   - Mengaktifkannya secara permanen melalui `/etc/fstab`.
3. **Menjadwalkan Restart Otomatis (Cron Job)**
   - Menambahkan jadwal di *crontab* untuk me-restart server secara otomatis setiap **tanggal 1 pukul 23:59** guna menjaga performa server tetap segar.
4. **Menginstal Paket Web Server & Utilitas**
   - **Web Server:** `apache2`, `apache2-doc` (lengkap dengan modul `rewrite`, `headers`, `expires`, dan `deflate`).
   - **Database:** `mariadb-server`, `mariadb-client`, `sqlite3`.
   - **Bahasa Pemrograman:** `php` (beserta modul Apache, MySQL, SQLite, cURL) dan ekosistem `python3` (`pip`, `venv`, `dev`, `pipx`).
   - **Alat Monitoring & Terminal:** `htop`, `btop`, `fastfetch`, `screen`, `tmux`, `git`, `curl`, `wget`, `unzip`, `traceroute`.
5. **Membuat Halaman Uji Coba PHP**
   - Membuat file `/var/www/html/info.php` untuk mengecek apakah PHP dan Apache sudah berjalan dengan baik.
6. **Pengaturan Bahasa & Waktu Lokal**
   - Memastikan zona waktu berada di `Asia/Jakarta`.
   - Mengaktifkan *locale* Bahasa Inggris (`en_US.UTF-8`) dan Bahasa Indonesia (`id_ID.UTF-8`).
7. **Membuka Akses Publik dengan Tailscale**
   - Menjalankan perintah `tailscale funnel --bg 80` agar web server (port 80) bisa diakses dari internet secara aman melalui jaringan Tailscale.
8. **Reboot**
   - Memuat ulang konfigurasi sistem dan me-restart server agar semua perubahan aktif sempurna.

---

## 🛠️ Cara Penggunaan (Panduan Singkat)

### 1. Menggunakan `preseed.cfg`
Saat melakukan instalasi Debian dari awal (melalui USB/CD Installer):
- Pilih menu **Automated install** atau tekan `Tab` / `E` pada menu boot installer.
- Tambahkan parameter untuk memuat file `preseed.cfg` dari server lokal atau URL GitHub *raw* Anda, misalnya:
  ```text
  auto=true priority=critical preseed/url=https://raw.githubusercontent.com/<username>/<repo>/main/preseed.cfg
  ```

### 2. Menjalankan Skrip Pasca-Instalasi
Setelah Debian selesai terinstal dan Anda sudah login (pastikan server sudah terhubung ke internet dan **Tailscale sudah terinstal serta login**):
1. Pisahkan bagian skrip Bash (mulai dari `#!/bin/bash` hingga `sudo reboot`) menjadi file baru, misalnya `setup.sh`.
2. Beri izin eksekusi pada skrip:
   ```bash
   chmod +x setup.sh
   ```
3. Jalankan skrip:
   ```bash
   ./setup.sh
   ```
4. Tunggu hingga proses instalasi selesai dan server akan melakukan *reboot* otomatis.

---

## ⚠️ Peringatan Keamanan Penting

Sebelum menggunakan proyek ini di lingkungan produksi (*production*) atau mengunggahnya ke repositori publik GitHub, perhatikan hal-hal berikut:

1. **Ganti Password Default:** Di dalam `preseed.cfg`, password pengguna disetel ke `123`. Sangat disarankan untuk menggantinya dengan password yang kuat atau menggunakan *hash* terenkripsi (`mkpasswd -m sha-512`).
2. **Hapus `info.php` Setelah Selesai:** File `/var/www/html/info.php` menampilkan informasi detail tentang server Anda. Hapus file ini (`sudo rm /var/www/html/info.php`) setelah Anda selesai memastikan PHP berjalan normal.
3. **Pastikan Tailscale Sudah Terinstal:** Skrip pasca-instalasi langsung memanggil perintah `sudo tailscale funnel --bg 80`. Pastikan Anda sudah menginstal Tailscale dan melakukan login (`sudo tailscale up`) sebelumnya agar perintah tersebut tidak gagal.

---

## 📝 Lisensi

Proyek ini bebas digunakan dan dimodifikasi untuk keperluan pembelajaran maupun otomasi server pribadi.