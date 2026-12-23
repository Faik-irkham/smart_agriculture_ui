# Tani Pintar

Prototipe UI aplikasi pertanian presisi untuk petani dan pengelola lahan sawah, dibuat dengan Flutter. Aplikasi ini memantau kelembapan tanah, cuaca per jam, kesehatan tanaman (NDVI), dan jadwal kerja tiap petak.

Semua visual (pemandangan sawah terasering, drone, peta udara petak, grafik) digambar dengan `CustomPainter`. Tidak ada aset gambar dan tidak ada paket pihak ketiga.

> Data di aplikasi ini masih contoh (mock), belum tersambung ke sensor atau API cuaca.

## Layar

| Layar | Isi |
| --- | --- |
| **Pembuka** | Animasi drone memindai sawah, ringkasan nilai, tombol *Mulai pantau lahan* |
| **Lahan Saya** | Peta udara 9 petak. Ketuk petak untuk memilih. Mode *Foto udara* / *Kesehatan (NDVI)*. Panel bawah yang bisa ditarik berisi kelembapan tanah 24 jam dengan garis ambang, tombol *Siram sekarang* / *Tunda 2 jam*, dan cuaca per jam |
| **Jadwal** | Tanggal dan sapaan sesuai jam (tema senja setelah 17.00), pilihan hari dalam seminggu, daftar tugas yang bisa dicentang, sebaran tanaman per hektar, kartu *Menuju panen* |

## Menjalankan

Butuh Flutter dengan Dart SDK `^3.13.7`.

```bash
flutter pub get
flutter run            # pilih emulator atau perangkat
```

Cek kode dan jalankan tes:

```bash
flutter analyze
flutter test
```

## Struktur

```
lib/
├── main.dart                     # Entry point, tema, scroll tanpa efek stretch
├── theme.dart                    # Palet warna, ThemeData, format angka (koma desimal)
├── data/
│   └── mock.dart                 # Data contoh: petak, cuaca per jam, tugas, nama hari/bulan
├── painters/
│   ├── landscape_painter.dart    # Sawah terasering, gunung, pohon kelapa, drone pemindai
│   ├── field_map_painter.dart    # Peta udara petak, warna NDVI, sorotan petak terpilih
│   └── chart_painters.dart       # Grafik kelembapan dan grafik setengah lingkaran sebaran tanaman
├── screens/
│   ├── onboarding_screen.dart
│   ├── home_shell.dart           # Navigasi bawah berefek kaca (Lahan / Jadwal)
│   ├── fields_screen.dart
│   └── schedule_screen.dart
└── widgets/
    └── glass.dart                # Kartu kaca (blur), tombol bulat, pill status, judul bagian
```

## Mengubah data

Semua data ada di [`lib/data/mock.dart`](lib/data/mock.dart):

- **`plots`**: daftar petak (jenis tanaman, varietas, luas, umur HST, NDVI, kelembapan). Bentuk petak di peta memakai koordinat 0..1 di `shape`.
- **`hourly`**: prakiraan cuaca per jam.
- **`tasksFor(dayOffset)`**: tugas per hari (0 = hari ini).
- **`moistureThreshold`**: ambang kelembapan untuk status *Perlu disiram* (35%).

Total hektar, persentase sebaran tanaman, dan perkiraan hari menuju panen dihitung otomatis dari `plots`.

## Kredit

Konsep tata letak terinspirasi dari shot Dribbble [Digital Agriculture – Smart Farming App UI/UX Design](https://dribbble.com/shots/27819167-Digital-Agriculture-Smart-Farming-App-UI-UX-Design). Visual, aset, dan teks di proyek ini dibuat sendiri.
