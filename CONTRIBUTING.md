# Contributing

Kontribusi diterima lewat pull request.

## Sebelum mulai

- Baca `README.md`, `DESIGN.md`, dan `PRD.html`.
- Jangan pernah menyertakan folder `Backup-Settings/` atau file hasil backup lain.
- Jangan menyertakan kredensial, password Wi-Fi, atau data identitas nyata dalam contoh.

## Perubahan kode

- Logika utama ada di `Backup-Settings.ps1`.
- GUI dibangun dari source C# yang disimpan script build lokal, lalu dikompilasi dengan `csc.exe`.
- Jaga exe tetap portabel dengan .NET Framework 4.8 dan tanpa dependency pihak ketiga.
- Jangan menambahkan manifest `requireAdministrator` pada exe, agar Snipping Tool tetap bisa menangkap jendela.
- Update `CHANGELOG.md` untuk setiap perubahan yang terlihat pengguna.

## Pengujian minimal

- Jalankan script parse PowerShell.
- Jalankan backup dengan subset item pada folder sementara.
- Pastikan struktur `Backup-Settings\<PC>\<User>` terbentuk.
- Pastikan restore dengan `-Profile` membaca folder yang benar.
- Untuk perubahan GUI, periksa tema terang dan gelap.

## Commit

Gunakan pesan singkat berbasis imperative mood, misalnya `Tambah opsi timezone` atau `Perbaiki refresh profil`.
