# Design system

Ringkasan arah visual aplikasi. Token ini dipakai oleh GUI WinForms dan mock HTML.

## Direction

- Produk: alat backup restore selektif untuk operator Windows 11
- Karakter: tenang, presisi, padat
- Dunia: meja kerja operator, instrumen, panel kontrol
- Satu momen: aksen biru hanya pada aksi utama dan fokus
- Signature: penghitung jumlah komponen yang dipilih

## Warna

| Peran | Terang | Gelap |
|---|---|---|
| Base | `#FAFAFA` | `#080808` |
| Surface | `#FFFFFF` | `#141414` |
| Border | `#DCDCDC` | `#2C2C2C` |
| Teks utama | `#1C1C1C` | `#FAFAFA` |
| Teks sekunder | `#666666` | `#A8A8A8` |
| Aksen | `#0381FE` | `#3E91FF` |

Aksen tidak dipakai sebagai latar seluruh aplikasi. Satu warna, bukan gradien, bukan glow.

## Tipografi

- Antarmuka: Segoe UI
- Meta dan penghitung: Consolas 10 pt
- Deskripsi utilitas: Segoe UI 10 pt
- Judul dalam jendela: Segoe UI 12 pt
- Tidak ada italic, tidak ada uppercase tracking, tidak ada teks berlevel 700 ke atas

## Spacing

Grid 4 px. Sidebar 240 px. Jarak antar kelompok 24 px. Jarak dalam kelompok 8 sampai 12 px. Bar bawah dua baris, aksi di baris pertama dan hak cipta di baris kedua.

## Komponen

- Tombol aksi utama dan sekunder memakai `GlassButton`, radius 10 px, highlight putih transparan, state hover dan press lewat perubahan warna.
- Group box memakai sudut standar WinForms, bukan radius penuh, agar tetap ringan dan kompatibel.
- Checkbox native dengan state indeterminate untuk **Pilih semua**.
- Dropdown profil dibaca dari folder `Backup-Settings\<PC>\<User>` yang memiliki subfolder `Printer`.
- Logo mark dan lockup berada dalam format SVG. PNG 32 px tertanam di exe sebagai resource.

## Motion

Tanpa animasi berulang. Perubahan status langsung terlihat. Satu popup ringkasan saat proses selesai. Tidak ada animasi width, height, top, atau left.

## Aksesibilitas

Fokus keyboard memakai focus rectangle native. Semua tombol memiliki label teks. Teks peringatan tidak hanya mengandalkan warna. Kontras teks utama memenuhi 4.5:1 pada kedua tema.
