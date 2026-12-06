# Wireframe NontonYuk

Folder ini menyimpan referensi visual dan ringkasan alur utama aplikasi NontonYuk.
Gambar di bawah adalah wireframe/prototipe visual, bukan spesifikasi ukuran piksel
atau pengganti implementasi aplikasi.

![Referensi wireframe layar NontonYuk](./nontonyuk-screen-wireframe.png)
Link figma : https://www.figma.com/design/6tT9YP3d9dPCH27B8YpAZZ/Untitled?node-id=0-1&p=f&t=o3RgHeWGWPUOFyOk-0

## Layar

| Layar | Route | Tujuan dan elemen utama |
| --- | --- | --- |
| Masuk | `/login` | Form email dan kata sandi, tombol masuk, serta tautan ke pendaftaran. |
| Daftar | `/register` | Form nama, email, kata sandi, dan konfirmasi kata sandi untuk membuat akun. |
| Beranda | `/home` | Katalog serial, pencarian, filter genre, pilihan favorit, dan navigasi bawah. |
| Detail serial | `/detail` | Poster, informasi dan sinopsis serial, daftar episode, catatan pribadi, serta aksi simpan ke watchlist. |
| Watchlist | `/saved` | Daftar serial tersimpan, catatan, dan aksi untuk menghapus serial dari daftar. |
| Profil | `/profile` | Informasi akun, status sinkronisasi, pengaturan tema, dan aksi keluar. |

## Alur utama

1. Pengguna membuka beranda dan mencari serial atau memilih genre.
2. Pengguna membuka kartu serial untuk melihat detail.
3. Pengguna yang sudah masuk dapat menyimpan serial ke watchlist dan menambahkan catatan.
4. Jika pengguna belum masuk, aplikasi meminta pengguna masuk terlebih dahulu, lalu
   mengembalikan pengguna ke aksi simpan yang diminta.
5. Watchlist dan profil dapat dibuka melalui navigasi bawah.
6. Pengguna baru dapat berpindah dari layar masuk ke layar daftar, lalu masuk setelah akun dibuat.

## Catatan desain

- Pertahankan navigasi bawah yang konsisten pada beranda, watchlist, dan profil.
- Bedakan aksi utama (masuk, daftar, simpan) dari aksi sekunder dengan hierarki visual yang jelas.
- Pastikan form, kartu serial, dan catatan tetap terbaca pada ukuran layar ponsel yang berbeda.
- Gunakan status kosong, loading, offline, dan pesan kesalahan sebagai bagian dari rancangan layar,
  bukan hanya kondisi sukses.

## Berkas

- `nontonyuk-screen-wireframe.png` — gambar referensi layar yang dibagikan untuk proyek.
