import 'dart:math';

import 'package:flutter/material.dart';

import '../theme.dart';

enum Crop {
  padi('Padi', AppColors.padi, Icons.grass, 110),
  jagung('Jagung', AppColors.jagung, Icons.eco, 100),
  cabai('Cabai', AppColors.cabai, Icons.local_fire_department, 120);

  const Crop(this.label, this.color, this.icon, this.cycleDays);
  final String label;
  final Color color;
  final IconData icon;

  /// Lama siklus tanam sampai panen (hari).
  final int cycleDays;
}

class Plot {
  const Plot({
    required this.id,
    required this.crop,
    required this.variety,
    required this.hectares,
    required this.age,
    required this.health,
    required this.moisture,
    required this.shape,
  });

  final String id;
  final Crop crop;
  final String variety;
  final double hectares;

  /// Umur tanaman dalam HST (hari setelah tanam).
  final int age;

  /// Indeks kesehatan (NDVI ternormalisasi) 0..1.
  final double health;

  /// Kelembapan tanah saat ini (%).
  final double moisture;

  /// Titik sudut petak, dinormalisasi 0..1 terhadap area peta.
  final List<Offset> shape;

  /// Riwayat kelembapan 24 jam terakhir, deterministik per petak.
  List<double> get moistureHistory {
    final rnd = Random(id.codeUnits.fold<int>(7, (a, b) => a * 31 + b));
    final start = moisture + 10 + rnd.nextDouble() * 6;
    return List.generate(24, (i) {
      final t = i / 23;
      final trend = start + (moisture - start) * t;
      final noise = i == 23 ? 0.0 : (rnd.nextDouble() - 0.5) * 2.4;
      return trend + noise;
    });
  }
}

const moistureThreshold = 35.0;

const plots = <Plot>[
  Plot(
    id: 'A1', crop: Crop.padi, variety: 'Ciherang', hectares: 1.6, age: 52,
    health: 0.82, moisture: 41,
    shape: [Offset(0.04, 0.16), Offset(0.36, 0.12), Offset(0.40, 0.34), Offset(0.06, 0.38)],
  ),
  Plot(
    id: 'A2', crop: Crop.jagung, variety: 'Bisi-18', hectares: 2.1, age: 38,
    health: 0.64, moisture: 33,
    shape: [Offset(0.44, 0.11), Offset(0.70, 0.08), Offset(0.74, 0.29), Offset(0.48, 0.33)],
  ),
  Plot(
    id: 'A3', crop: Crop.cabai, variety: 'Rawit Dewata', hectares: 0.9, age: 61,
    health: 0.71, moisture: 37,
    shape: [Offset(0.78, 0.07), Offset(0.98, 0.05), Offset(1.0, 0.26), Offset(0.82, 0.28)],
  ),
  Plot(
    id: 'B1', crop: Crop.padi, variety: 'Ciherang', hectares: 1.8, age: 46,
    health: 0.88, moisture: 44,
    shape: [Offset(0.06, 0.42), Offset(0.41, 0.38), Offset(0.45, 0.62), Offset(0.08, 0.66)],
  ),
  Plot(
    id: 'B2', crop: Crop.padi, variety: 'IR64', hectares: 1.4, age: 46,
    health: 0.47, moisture: 28.7,
    shape: [Offset(0.49, 0.37), Offset(0.75, 0.33), Offset(0.79, 0.56), Offset(0.53, 0.61)],
  ),
  Plot(
    id: 'B3', crop: Crop.cabai, variety: 'Keriting Lado', hectares: 0.8, age: 30,
    health: 0.58, moisture: 31,
    shape: [Offset(0.83, 0.32), Offset(1.0, 0.30), Offset(1.0, 0.53), Offset(0.87, 0.55)],
  ),
  Plot(
    id: 'C1', crop: Crop.jagung, variety: 'Pioneer P32', hectares: 2.4, age: 70,
    health: 0.79, moisture: 39,
    shape: [Offset(0.08, 0.72), Offset(0.46, 0.68), Offset(0.48, 0.94), Offset(0.10, 0.98)],
  ),
  Plot(
    id: 'C2', crop: Crop.padi, variety: 'Inpari 32', hectares: 1.9, age: 22,
    health: 0.91, moisture: 47,
    shape: [Offset(0.52, 0.67), Offset(0.81, 0.62), Offset(0.84, 0.88), Offset(0.54, 0.92)],
  ),
  Plot(
    id: 'C3', crop: Crop.cabai, variety: 'Rawit Dewata', hectares: 1.0, age: 55,
    health: 0.35, moisture: 24,
    shape: [Offset(0.88, 0.61), Offset(1.0, 0.59), Offset(1.0, 0.84), Offset(0.91, 0.87)],
  ),
];

class HourlyWeather {
  const HourlyWeather(this.hour, this.temp, this.icon, this.rain);
  final int hour;
  final int temp;
  final IconData icon;
  final int rain;
}

const hourly = <HourlyWeather>[
  HourlyWeather(6, 24, Icons.cloud_outlined, 10),
  HourlyWeather(8, 26, Icons.wb_cloudy_outlined, 10),
  HourlyWeather(10, 29, Icons.wb_sunny_outlined, 5),
  HourlyWeather(12, 31, Icons.wb_sunny_outlined, 5),
  HourlyWeather(14, 32, Icons.wb_sunny_outlined, 20),
  HourlyWeather(16, 29, Icons.thunderstorm_outlined, 70),
  HourlyWeather(18, 26, Icons.water_drop_outlined, 55),
];

class FarmTask {
  FarmTask(this.time, this.title, this.plotId, this.icon, {this.done = false});
  final String time;
  final String title;
  final String plotId;
  final IconData icon;
  bool done;
}

List<FarmTask> tasksFor(int dayOffset) {
  if (dayOffset == 0) {
    return [
      FarmTask('05:45', 'Cek debit pompa air', 'A1', Icons.water, done: true),
      FarmTask('07:30', 'Pupuk susulan urea 50 kg', 'B2', Icons.science_outlined, done: true),
      FarmTask('09:00', 'Drone semprot hama wereng', 'B1', Icons.flight_outlined),
      FarmTask('13:00', 'Ambil sampel daun', 'C3', Icons.biotech_outlined),
      FarmTask('15:30', 'Panen cabai tahap 2', 'A3', Icons.shopping_basket_outlined),
    ];
  }
  final pool = [
    FarmTask('06:00', 'Bersihkan saluran irigasi', 'C1', Icons.water),
    FarmTask('08:00', 'Penyiangan gulma', 'A2', Icons.grass),
    FarmTask('10:30', 'Kalibrasi sensor tanah', 'B3', Icons.sensors),
    FarmTask('14:00', 'Pemetaan drone mingguan', 'Semua', Icons.flight_outlined),
    FarmTask('16:00', 'Pupuk NPK 30 kg', 'C2', Icons.science_outlined),
  ];
  final n = 2 + (dayOffset.abs() % 3);
  final start = dayOffset.abs() % pool.length;
  return List.generate(n, (i) => pool[(start + i) % pool.length])
    ..sort((a, b) => a.time.compareTo(b.time));
}

const _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _months = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String dayName(DateTime d) => _days[d.weekday - 1];
String dayShort(DateTime d) => _days[d.weekday - 1].substring(0, 3);
String monthName(DateTime d) => _months[d.month - 1];

String greeting(DateTime d) {
  final h = d.hour;
  if (h < 11) return 'Selamat pagi';
  if (h < 15) return 'Selamat siang';
  if (h < 18) return 'Selamat sore';
  return 'Selamat malam';
}
