# Security notes

Aplikasi ini berjalan dengan hak administrator. Perlakukan folder backup seperti kredensial.

## Yang sensitif

- `Credentials/` berisi kredensial Windows dan file Vault. File `.crd` harus dibuat manual lewat `credwiz.exe`.
- `WiFi/` diekspor dengan `key=clear`, jadi password jaringan terbaca sebagai teks.
- `Identity/` berisi SID, nama komputer, nama user, dan path profil.
- `Printer/printers.printerExport` dapat berisi konfigurasi printer jaringan dan ACL.

## Rekomendasi

- Simpan backup di lokasi lokal yang terkontrol, bukan folder publik atau cloud bersama.
- Jangan commit folder `Backup-Settings/`. File `.gitignore` sudah menyiapkan ini.
- Hapus backup lama setelah tidak diperlukan.
- Aktifkan opsi SMB compatibility hanya di jaringan kantor tepercaya.
- Hindari SMB1 kecuali perangkat lama benar-benar memerlukannya.
- Tutup PowerShell setelah proses selesai.

## Pelaporan

Untuk masalah keamanan, hubungi pemilik repository melalui GitHub account `ezacandra`. Jangan membuka issue publik untuk detail kredensial atau data sensitif.
