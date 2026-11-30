# PRD, Tools backup - restore setting windows 11

Status: Approved. Versi 2.0, 30 November 2026. Owner: Reza Candra Setiawan Putra K., S.H., M.Kn.

## Tujuan

Aplikasi ini menyimpan dan memulihkan profil komputer dan user Windows 11, termasuk profil printer, agar pengguna tidak perlu melakukan pengaturan manual lagi setelah instal ulang.

## Masalah

Instal ulang menghapus pengaturan per user dan per mesin. Data memang bisa disalin, tetapi preferensi kecil hilang: profil printer, ukuran kertas, kualitas cetak, sharing folder, kredensial, map drive, wallpaper, dan lain-lain. Mengulang semuanya memakan waktu lama dan sering terlewat.

## Alur wajib

1. **Sebelum instal ulang**, cukup download `Tools Backup Restore.exe` dan jalankan. Pilih komponen, lalu klik **Backup**. Script dan logo sudah tertanam, tidak perlu file lain.
2. Simpan hasil backup di flash disk atau drive eksternal. Jangan simpan di partisi yang akan dihapus.
3. Lakukan instal ulang Windows 11 sampai selesai.
4. **Setelah instal ulang selesai**, jalankan aplikasi lagi dari lokasi aman, pilih profil `PC\User`, lalu klik **Restore**.
5. Verifikasi printer, sharing, dan pengaturan utama. Instal driver yang sama bila perlu.

Urutan ini wajib. Backup setelah instal ulang tidak akan mengembalikan pengaturan lama.

## Goals

- Mengembalikan profil printer dan preferensi cetak tanpa setting manual
- Mengembalikan pengaturan PC dan user ke kondisi sebelum instal ulang
- Menyimpan beberapa profil PC dan user dalam satu media
- Membuat backup dan restore selektif, cepat, dan bisa diawasi
- Menjaga hasil backup tetap kecil tanpa cache browser

## Non goals

- Bukan image sistem penuh dan bukan backup dokumen
- Tidak menjamin sesi login Google atau password browser tetap terbaca
- Tidak mengganti driver yang tidak tersedia di PC baru
- Tidak menyimpan hasil backup ke repository publik

## Komponen

22 komponen dikelompokkan menjadi empat bagian:

- **Printer dan sharing**: preset semua merk, PrintBRM, share SMB, SMB compatibility
- **Jaringan**: kredensial, map drive, Wi-Fi, SMB1, firewall
- **Desktop dan sistem**: Quick Access, Taskbar dan Start pin, desktop dan theme, Explorer, font, environment, hosts, power plan, scheduled task, timezone dan region, identitas
- **Aplikasi**: Chrome dan Edge, hanya bookmark serta preferensi

## Struktor hasil backup

```text
Backup-Settings/
  <NamaPC>/
    <NamaUser>/
      Printer/
      QuickAccess/
      Credentials/
      Identity/
      ...
```

## Kriteria penerimaan

- Backup dibuat sebelum instal ulang dan menghasilkan folder `PC\User`
- Hasil backup bisa dipindah ke flash disk dan dibuka di PC lain
- Restore setelah instal ulang mengembalikan preset printer
- 22 item tampil dalam dua kolom tanpa scrollbar
- Tombol Backup dan Restore terbaca jelas
- Dokumentasi menjelaskan urutan backup, simpan, instal ulang, lalu restore

## Risiko

- Backup disimpan di partisi yang dihapus, dicegah lewat instruksi media eksternal
- Driver printer berbeda, dicegah dengan instal driver yang sama sebelum restore
- Password Wi-Fi plaintext dan opsi SMB berisiko, diberi peringatan di GUI
- Blur pada scaling 125%, diatasi dengan skala 100% atau migrasi UI

## Status pengembangan

Fase 1 sampai 3 selesai: backup restore 22 komponen, GUI dua kolom, logo, dokumentasi, dan repository publik. Fase 4 berupa usulan migrasi ke WPF atau Tauri untuk kejernihan teks.

© 2026 Reza Candra Setiawan Putra K., S.H., M.Kn.
