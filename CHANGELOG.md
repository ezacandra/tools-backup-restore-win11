# Changelog

## 2026-11-30 (lanjutan)
- Menambahkan tombol High Perf untuk mengaktifkan power plan High Performance lewat `powercfg -s 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c`.

## 2026-11-30 (lanjutan)
- Menambahkan panduan: cukup download dan jalankan `Tools Backup Restore.exe`, tanpa file pendamping.

## 2026-11-30 (lanjutan)
- Menghapus tombol navigasi kategori di sidebar karena semua item sudah terlihat.
- Memindahkan "Pilih semua" ke bagian atas sidebar agar tidak tertutup.

## 2026-11-30 (lanjutan)
- Mengubah area konten menjadi 2 kolom tanpa scrollbar.
- Memindahkan tombol Backup dan Restore ke header agar selalu terbaca.
- Melepas manifest administrator agar Snipping Tool dapat menangkap jendela.

## 2026-11-30 (lanjutan)
- Melepas manifest `requireAdministrator` agar Snipping Tool bisa menangkap jendela. Elevasi tetap diminta saat Backup atau Restore dijalankan.
- Merapikan sidebar dan judul, serta mencoba perbaikan bar bawah. Bar bawah masih terpotong pada scaling 125% karena keterbatasan WinForms.

Semua perubahan tercatat dalam format tanggal terbalik.

## 2026-11-30

- Menambahkan manifest `requireAdministrator` pada ketiga exe, UAC muncul otomatis saat klik ganda.
- Memperbaiki dropdown profil yang tidak langsung terbaca setelah backup. Refresh terjadi saat jendela mendapat fokus, dengan pilihan yang sedang aktif tetap dipertahankan.
- Memperbaiki exception `Items.IndexOf(null)` yang membuat GUI tidak tampil.
- Melakukan polish UI: judul ganda dihapus, jarak sidebar dirapikan, deskripsi dinaikkan ke 10 pt, hak cipta dipindah ke baris kedua, garis pemisah untuk **Pilih semua**, dan ruang bawah area scroll.
- Mengganti palet ke biru One UI compatible.
- Menanam logo ke dalam exe sebagai resource sehingga tidak bergantung pada `logo.png` di luar exe.
- Menambahkan teks hak cipta di bar bawah.

## 2026-11-29

- Menambahkan opsi identitas komputer dan user, 22 komponen total.
- Backup dan restore dipisah per komputer dan per user.
- Restore menerima parameter `-Profile` bila lebih dari satu backup ditemukan.
- Menambahkan tombol utilitas di side panel: Hapus SC, Pulihkan, Klasik, Modern, Ganti PC, disertai penjelasan.
- Menambahkan desain glass untuk tombol Backup dan Restore.
- Membuat logo SVG dan lockup.
- Membuat mock WPF dan One UI 9 sebagai referensi visual.

## 2026-11-28

- Backup Chrome dan Edge diubah menjadi ringan, hanya bookmark dan preferensi. Ukuran data turun dari 8,9 GB menjadi sekitar 453 MB.
- Menambahkan perlindungan error pada `powercfg` sehingga backup tidak berhenti saat skema power bermasalah.
- Menambahkan fitur SMB1, Wi-Fi, timezone, dan region.
- Menambahkan popup ringkasan dan prompt tekan tombol untuk menutup PowerShell.
- Menambahkan fitur ganti nama komputer dan opsi menu klasik.
- Membuat PRD HTML.

## Awal

- Script PowerShell dengan 22 komponen backup dan restore.
- Launcher GUI WinForms dengan dua tema dan checklist selektif.
- Launcher CLI untuk Backup dan Restore.
