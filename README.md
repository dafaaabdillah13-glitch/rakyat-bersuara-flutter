# Rakyat Bersuara — Flutter + SQLite Lokal (Versi 5)

Versi ini memperbarui pengelolaan laporan warga dan menyederhanakan tampilan agar terasa seperti aplikasi layanan publik: navigasi jelas, warna biru tua dan hijau sebagai aksen, permukaan putih, kartu sederhana, dan jarak antarkomponen yang konsisten. Desain terinspirasi pola aplikasi layanan publik seperti JAKI, tetapi menggunakan susunan dan identitas visual Rakyat Bersuara sendiri.

## Perubahan versi 5

- Warga dapat **mengubah** judul, kategori, lokasi, deskripsi, serta foto bukti dari daftar **Laporan saya**.
- Warga dapat **menghapus** laporan miliknya. Sebelum dihapus, aplikasi meminta konfirmasi. Riwayat status, notifikasi terkait, dan foto bukti yang tersimpan di perangkat juga dibersihkan.
- Hak ubah/hapus hanya tersedia untuk laporan milik akun warga yang sedang login; admin tidak dapat mengubah atau menghapus laporan melalui menu warga.
- Label foto bukti sekarang tertulis **Foto bukti** (tanpa kata "opsional"). Pengguna tetap dapat mengirim laporan tanpa melampirkan foto.
- Halaman login, registrasi, beranda warga, profil, informasi sekitar, dan dashboard admin menggunakan gaya visual yang lebih konsisten dan sederhana.
- Tema formulir, tombol, status laporan, dan navigasi dirapikan agar konsisten.

## Fitur aplikasi

- Registrasi akun warga dan login warga/admin.
- Dashboard warga dengan ringkasan laporan, daftar laporan, informasi sekitar, profil, dan notifikasi.
- Pembuatan, pengubahan, dan penghapusan laporan warga.
- Foto bukti dapat dipilih dari galeri atau diambil menggunakan kamera, lalu disimpan ke folder privat aplikasi.
- Dashboard admin dengan ringkasan laporan berdasarkan status dan pengelolaan status.
- Riwayat status dan tanggal/waktu setiap perubahan.
- Notifikasi lokal Android ketika status laporan diubah.
- Splash screen, launcher icon, dan identitas visual Rakyat Bersuara.

## Catatan penyimpanan dan notifikasi

Aplikasi ini menggunakan **SQLite lokal pada HP**, bukan backend PHP/server. Setiap HP memiliki database sendiri. Notifikasi menggunakan `flutter_local_notifications` dan hanya tampil pada perangkat yang menjalankan perubahan status. Perubahan yang dilakukan pada HP admin tidak otomatis tersinkron ke HP warga yang berbeda. Sinkronisasi lintas perangkat memerlukan backend/API dan push notification seperti Firebase Cloud Messaging.

Informasi pada menu Sekitar masih berupa konten contoh yang tersimpan di kode aplikasi, bukan data real-time dari API pemerintah.

## Akun admin bawaan

| Peran | Email | Password awal |
|---|---|---|
| Admin | `admin@rakyatbersuara.id` | `admin123` |

Warga membuat akun sendiri melalui menu pendaftaran. Password proyek ini masih disimpan secara sederhana di SQLite lokal; untuk aplikasi produksi perlu autentikasi server dan hashing password yang kuat.

## Lokasi database dan foto pada Android

Database SQLite:

```text
/data/user/0/com.example.flutter_pb_pa/databases/rakyat_bersuara.db
```

Foto bukti:

```text
/data/user/0/com.example.flutter_pb_pa/app_flutter/evidence/
```

Keduanya berada di penyimpanan privat aplikasi.

## 1. Pindahkan ZIP ke `C:\src` melalui terminal Windows

Unduh file `flutter_pb_pa(5).zip` dari percakapan ini. Biasanya file masuk ke folder Downloads. Buka PowerShell atau terminal VS Code, lalu jalankan:

```powershell
New-Item -ItemType Directory -Force -Path 'C:\src' | Out-Null
Move-Item -LiteralPath "$env:USERPROFILE\Downloads\flutter_pb_pa(5).zip" -Destination 'C:\src\flutter_pb_pa(5).zip' -Force
Expand-Archive -LiteralPath 'C:\src\flutter_pb_pa(5).zip' -DestinationPath 'C:\src' -Force
Set-Location 'C:\src\flutter_pb_pa_5'
```

Nama arsip ZIP menggunakan `flutter_pb_pa(5).zip`. Nama folder proyek setelah diekstrak adalah `flutter_pb_pa_5` agar path project lebih sederhana untuk Gradle dan terminal.

Jika file ZIP tersimpan di folder selain Downloads, ubah bagian sumber pada perintah `Move-Item` sesuai lokasi file tersebut.

## 2. Buka project di VS Code dan siapkan Android

1. Buka VS Code.
2. Pilih **File → Open Folder**.
3. Pilih folder `C:\src\flutter_pb_pa_5`.
4. Pastikan file `pubspec.yaml` terlihat langsung pada panel Explorer.
5. Buka terminal VS Code melalui **Terminal → New Terminal**.
6. Jalankan konfigurasi Android berikut satu kali:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\setup_android.ps1
```

Script akan membuat folder Android jika belum ada, menyalin manifest, icon, splash screen, dan konfigurasi notifikasi, lalu menjalankan `flutter pub get`.

## 3. Tampilkan aplikasi di HP Android

1. Di HP, buka **Pengaturan → Tentang ponsel → Informasi perangkat lunak**.
2. Ketuk **Nomor versi / Build number** beberapa kali sampai Developer options aktif.
3. Kembali ke Pengaturan → **Opsi pengembang**, aktifkan **USB debugging**.
4. Hubungkan HP ke komputer memakai kabel USB yang mendukung transfer data.
5. Buka kunci layar HP dan pilih mode USB **Transfer File** bila diminta.
6. Ketika muncul notifikasi **Allow USB debugging?**, pilih **Allow**. Centang opsi selalu izinkan untuk komputer sendiri.
7. Di terminal VS Code jalankan:

```powershell
adb devices
flutter devices
```

Pastikan HP muncul dengan status `device`. Bila tertulis `unauthorized`, lihat layar HP dan setujui permintaan USB debugging. Bila daftar kosong, coba kabel data lain, port USB lain, buka kunci HP, lalu jalankan:

```powershell
adb kill-server
adb start-server
adb devices -l
```

Pada beberapa perangkat Samsung, fitur **Auto Blocker** dapat membatasi USB debugging. Bila debugging terblokir, nonaktifkan sementara selama pengembangan dan aktifkan kembali setelah selesai.

8. Ambil ID perangkat dari hasil `adb devices`, lalu jalankan:

```powershell
flutter pub get
flutter run -d ID_PERANGKAT
```

Ganti `ID_PERANGKAT` dengan ID yang tampil di terminal, bukan dengan teks tersebut secara harfiah. Alternatifnya, pilih nama HP pada pemilih perangkat di kanan bawah VS Code, lalu tekan **F5** atau jalankan **Run → Start Debugging**.

Aplikasi akan dipasang dan dibuka di HP. Izinkan notifikasi jika Android meminta izin.

## 4. Tampilkan layar HP di komputer berdampingan dengan VS Code

Untuk menampilkan layar HP pada jendela komputer, gunakan **scrcpy**. Flutter menjalankan dan melakukan debug aplikasi; scrcpy hanya mencerminkan layar HP.

1. Instal scrcpy melalui PowerShell (bila belum terpasang):

```powershell
winget install --exact Genymobile.scrcpy
```

2. Tutup dan buka ulang VS Code agar PATH terbaru terbaca.
3. Periksa scrcpy:

```powershell
scrcpy --version
```

4. Pastikan HP tetap tersambung:

```powershell
adb devices
```

5. Buka terminal VS Code kedua (biarkan terminal `flutter run` tetap berjalan), lalu jalankan:

```powershell
scrcpy -s ID_PERANGKAT
```

Jendela scrcpy akan menampilkan layar HP. Atur posisinya di samping VS Code untuk melihat aplikasi dan kode secara bersamaan.

Bila menggunakan extension **Scrcpy for VS Code**, kamu juga dapat menekan `Ctrl+Shift+P` lalu memilih **Scrcpy: Start Device Mirroring**. Jika perintah `scrcpy` belum dikenali setelah instalasi, tutup semua jendela VS Code/PowerShell lalu buka lagi. Periksa lokasi instalasi dengan `where.exe scrcpy`.

## 5. Cara menguji fitur edit dan hapus laporan

1. Jalankan aplikasi dan login menggunakan akun warga.
2. Buat laporan dari tombol **Buat Laporan**. Foto bukti dapat dilampirkan dari galeri/kamera.
3. Pada bagian **Laporan saya**, tekan **Ubah** untuk membuka formulir berisi data laporan yang sudah tersimpan.
4. Ubah informasi atau foto bukti, lalu tekan **Simpan Perubahan**. Periksa bahwa isi laporan berubah pada daftar.
5. Tekan **Hapus** untuk menghapus laporan. Aplikasi akan meminta konfirmasi sebelum menghapus data.
6. Pastikan laporan sudah tidak muncul lagi di daftar warga.

Penghapusan dilakukan pada database lokal di HP tersebut. Karena proyek belum memakai server sinkronisasi, data dari HP yang berbeda tidak saling terhubung.

## Dependencies utama

- `sqflite`: database SQLite lokal pada Android.
- `image_picker`: memilih foto galeri atau kamera.
- `path_provider`: menyimpan foto pada direktori privat aplikasi.
- `flutter_local_notifications`: menampilkan notifikasi lokal Android.
