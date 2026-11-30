# Tools backup - restore setting windows 11

Aplikasi desktop WinForms untuk memilih, menyimpan, dan memulihkan pengaturan Windows 11 secara selektif.

Ditujukan untuk operator dan pengguna lanjutan yang akan install ulang Windows 10 ke Windows 11, pindah PC, atau ingin rollback pengaturan tanpa kehilangan konfigurasi.

> Hasil backup bukan bagian dari repository ini. Folder `Backup-Settings/` sengaja diabaikan oleh Git.

## Yang dapat dibackup

22 komponen tersedia lewat checkbox: preset printer semua merk, konfigurasi printer, share SMB, Quick Access, SMB compatibility, kredensial jaringan, map drive, Chrome, Taskbar dan Start pin, Desktop dan theme, tampilan Explorer, Font, Environment variable, file hosts, Power plan, Scheduled task, Rule firewall, Edge, SMB1, profil Wi-Fi, timezone dan region, identitas komputer dan user.

## Struktur backup

```text
Backup-Settings/
  <NamaKomputer>/
    <NamaUser>/
      Printer/
      QuickAccess/
      Credentials/
      MappedDrives/
      Chrome/
      Edge/
      Identity/
      ...
```

Beberapa profil dari komputer dan user berbeda dapat hidup berdampingan. GUI membaca daftar profil otomatis saat jendela mendapat fokus.

## Alur wajib

1. **Sebelum instal ulang**, jalankan aplikasi ini dan klik **Backup**.
2. Simpan hasil backup di flash disk atau drive eksternal, bukan di partisi yang akan dihapus.
3. Lakukan instal ulang Windows 11.
4. **Setelah instal ulang selesai**, jalankan aplikasi lagi dari media aman, pilih profil `PC\User`, lalu klik **Restore**.
5. Verifikasi printer, sharing, dan pengaturan utama.

Backup setelah instal ulang tidak akan mengembalikan pengaturan lama.
## Utilitas tambahan

Tombol **High Perf** menjalankan powercfg -s 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c untuk mengaktifkan power plan High Performance. Tombol lain mengatur menu klik kanan dan nama komputer.

## Cara paling singkat

Cukup download `Tools Backup Restore.exe`, lalu jalankan dengan klik ganda. Tidak perlu mengunduh file lain. Script PowerShell dan logo sudah tertanam di dalam exe.

Aplikasi berjalan tanpa UAC. Saat menekan **Backup** atau **Restore**, PowerShell akan meminta hak administrator.

Hasil backup dibuat di folder `Backup-Settings` yang sejajar dengan exe. Karena itu, sebaiknya pindahkan exe ke folder khusus sebelum dipakai, lalu simpan folder `Backup-Settings` ke flash disk setelah backup selesai.
## Cara pakai

1. Jalankan `Tools Backup Restore.exe` atau `Tools Backup.exe`.
2. Aplikasi berjalan normal. Saat menekan Backup atau Restore, PowerShell akan meminta hak administrator.
3. Centang komponen yang diinginkan, atau centang **Pilih semua**.
4. Klik **Backup**. Setelah selesai, muncul popup ringkasan.
5. Tekan sembarang kunci di jendela PowerShell untuk menutupnya.

Untuk restore, buka `Tools Restore.exe` atau pilih profil di dropdown GUI, lalu klik **Restore**.

Perintah CLI:

```powershell
.\Tools Backup.exe -Mode Backup -Items Preset,Shares,QuickAccess
.\Tools Restore.exe -Mode Restore -Profile "PC\User" -Items Preset
```

Mode tambahan: `Rename`, `RemoveShortcut`, `AddShortcut`, `UseClassicMenu`, `UseModernMenu`.

## Peringatan

- Opsi SMB compatibility mematikan signing dan mengizinkan guest login. Pakai hanya di jaringan lokal tepercaya.
- Profil Wi-Fi diekspor dengan `key=clear`, sehingga password tersimpan sebagai teks. Jangan bagikan folder backup.
- SMB1 adalah protokol lama dan tidak aman di jaringan publik.
- Chrome dan Edge hanya menyalin bookmark dan preferensi. Password dan sesi login tetap perlu diisi ulang.
- Ganti nama komputer memerlukan restart.
- Aplikasi tidak menyimpan image sistem penuh dan bukan pengganti backup data.

## Arsitektur

- `Backup-Settings.ps1`: seluruh logika backup, restore, rename, dan tweak.
- `Tools Backup Restore.exe`: GUI WinForms dengan dua tema, side panel, dan logo tersemat.
- `Tools Backup.exe` dan `Tools Restore.exe`: launcher CLI.
- `PRD.html`: product requirements document.
- `logo.svg` dan `logo-lockup.svg`: sumber identitas visual vektor.

Exe dibangun dengan `csc.exe` dan .NET Framework 4.8 yang sudah tersedia di Windows 10/11. Tidak ada dependency pihak ketiga.

## Lisensi

Lihat [LICENSE.md](LICENSE.md). Hak cipta tetap pada Reza Candra Setiawan Putra K., S.H., M.Kn.
