import 'package:flutter/material.dart';

import '../data/mock.dart';
import '../painters/chart_painters.dart';
import '../painters/field_map_painter.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class FieldsScreen extends StatefulWidget {
  const FieldsScreen({super.key});

  @override
  State<FieldsScreen> createState() => _FieldsScreenState();
}

class _FieldsScreenState extends State<FieldsScreen> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  String _selected = 'B2';
  bool _ndvi = false;
  final Set<String> _watering = {};

  Plot get _plot => plots.firstWhere((p) => p.id == _selected);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _tapMap(Offset local, Size size, double inset) {
    for (final p in plots) {
      if (FieldMapPainter.plotPath(p, size, inset).contains(local)) {
        setState(() => _selected = p.id);
        return;
      }
    }
  }

  void _water() {
    final id = _selected;
    setState(() => _watering.add(id));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Pompa Petak $id menyala selama 15 menit'),
          action: SnackBarAction(
            label: 'Batalkan',
            textColor: AppColors.lime,
            onPressed: () => setState(() => _watering.remove(id)),
          ),
        ),
      );
  }

  void _snooze() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Pengingat siram Petak $_selected ditunda 2 jam')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final mapH = size.height * 0.60;
    final mapSize = Size(size.width, mapH);
    final inset = pad.top + 112;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: mapH,
          child: GestureDetector(
            onTapUp: (d) => _tapMap(d.localPosition, mapSize, inset),
            child: CustomPaint(
              size: mapSize,
              painter: FieldMapPainter(
                plots: plots,
                selectedId: _selected,
                ndvi: _ndvi,
                pulse: _pulse,
                topInset: inset,
              ),
            ),
          ),
        ),
        // Bayangan atas agar judul terbaca
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: pad.top + 150,
          child: const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xCC0D1F17), Color(0x000D1F17)],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: pad.top + 10,
          left: 20,
          right: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lahan Saya',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -0.5),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Desa Sukamaju · 9 petak · 13,9 ha',
                          style: TextStyle(fontSize: 13, color: AppColors.textDim),
                        ),
                      ],
                    ),
                  ),
                  GlassIconButton(
                    icon: Icons.notifications_none,
                    badge: true,
                    tooltip: 'Notifikasi',
                    onTap: () {},
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _ModeToggle(
                ndvi: _ndvi,
                onChanged: (v) => setState(() => _ndvi = v),
              ),
            ],
          ),
        ),
        if (_ndvi)
          Positioned(
            right: 20,
            top: pad.top + 132,
            child: const _NdviLegend(),
          ),
        DraggableScrollableSheet(
          initialChildSize: 0.42,
          minChildSize: 0.3,
          maxChildSize: 0.92,
          snap: true,
          snapSizes: const [0.42],
          builder: (context, controller) => _Sheet(
            controller: controller,
            plot: _plot,
            watering: _watering.contains(_selected),
            onWater: _water,
            onSnooze: _snooze,
          ),
        ),
      ],
    );
  }
}

class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.ndvi, required this.onChanged});
  final bool ndvi;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget seg(String label, bool value) {
      final on = ndvi == value;
      return GestureDetector(
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: on ? AppColors.text : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: on ? AppColors.night : AppColors.text,
            ),
          ),
        ),
      );
    }

    return Glass(
      radius: 24,
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [seg('Foto udara', false), seg('Kesehatan (NDVI)', true)],
      ),
    );
  }
}

class _NdviLegend extends StatelessWidget {
  const _NdviLegend();

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 16,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 120,
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: LinearGradient(
                colors: [
                  FieldMapPainter.ndviColor(0),
                  FieldMapPainter.ndviColor(0.5),
                  FieldMapPainter.ndviColor(1),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          const SizedBox(
            width: 120,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Stres', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
                Text('Sehat', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({
    required this.controller,
    required this.plot,
    required this.watering,
    required this.onWater,
    required this.onSnooze,
  });

  final ScrollController controller;
  final Plot plot;
  final bool watering;
  final VoidCallback onWater;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Glass(
      radius: 32,
      blur: 26,
      tint: AppColors.night,
      opacity: 0.78,
      padding: EdgeInsets.zero,
      child: ListView(
        controller: controller,
        padding: EdgeInsets.fromLTRB(16, 10, 16, bottom + 100),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _PlotHeader(plot: plot),
          const SizedBox(height: 14),
          _MoistureCard(
            plot: plot,
            watering: watering,
            onWater: onWater,
            onSnooze: onSnooze,
          ),
          const SizedBox(height: 12),
          const _WeatherCard(),
        ],
      ),
    );
  }
}

class _PlotHeader extends StatelessWidget {
  const _PlotHeader({required this.plot});
  final Plot plot;

  @override
  Widget build(BuildContext context) {
    final progress = (plot.age / plot.crop.cycleDays).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: plot.crop.color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(plot.crop.icon, color: plot.crop.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Petak ${plot.id} · ${plot.crop.label} ${plot.variety}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${idNum(plot.hectares)} ha · ${plot.age} HST · NDVI ${idNum(plot.health, 2)}',
                  style: const TextStyle(fontSize: 13, color: AppColors.textDim),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 3.5,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  color: AppColors.lime,
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoistureCard extends StatelessWidget {
  const _MoistureCard({
    required this.plot,
    required this.watering,
    required this.onWater,
    required this.onSnooze,
  });

  final Plot plot;
  final bool watering;
  final VoidCallback onWater;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    final m = plot.moisture;
    final (label, color) = watering
        ? ('Sedang disiram', AppColors.water)
        : m < 30
        ? ('Kritis', AppColors.clay)
        : m < moistureThreshold
        ? ('Perlu disiram', AppColors.sun)
        : ('Cukup', AppColors.lime);

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            Icons.water_drop_outlined,
            'Kelembapan tanah',
            trailing: StatusPill(label: label, color: color),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${idNum(m)}%',
                style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w300, height: 1, letterSpacing: -1),
              ),
              const SizedBox(width: 10),
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'kedalaman 20 cm\nturun ${idNum(plot.moistureHistory.first - m)}% dalam 24 jam',
                  style: const TextStyle(fontSize: 12, color: AppColors.textDim, height: 1.35),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: watering ? null : onWater,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.lime,
                    foregroundColor: AppColors.night,
                    disabledBackgroundColor: AppColors.water.withValues(alpha: 0.25),
                    disabledForegroundColor: AppColors.water,
                    minimumSize: const Size.fromHeight(50),
                    textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  icon: Icon(watering ? Icons.water : Icons.water_drop),
                  label: Text(watering ? 'Pompa menyala' : 'Siram sekarang'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onSnooze,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.text,
                    side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
                    minimumSize: const Size.fromHeight(50),
                    textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  icon: const Icon(Icons.snooze),
                  label: const Text('Tunda 2 jam'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 90,
            width: double.infinity,
            child: CustomPaint(
              painter: MoistureChartPainter(
                values: plot.moistureHistory,
                threshold: moistureThreshold,
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('24 jam lalu', style: TextStyle(fontSize: 11, color: AppColors.textFaint)),
              Text('12 jam', style: TextStyle(fontSize: 11, color: AppColors.textFaint)),
              Text('Sekarang', style: TextStyle(fontSize: 11, color: AppColors.textFaint)),
            ],
          ),
        ],
      ),
    );
  }
}

class _WeatherCard extends StatelessWidget {
  const _WeatherCard();

  static Color _tempColor(int t) {
    final k = ((t - 22) / 12).clamp(0.0, 1.0);
    return k < 0.5
        ? Color.lerp(AppColors.lime, AppColors.sun, k / 0.5)!
        : Color.lerp(AppColors.sun, AppColors.clay, (k - 0.5) / 0.5)!;
  }

  @override
  Widget build(BuildContext context) {
    const nowIndex = 3;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            Icons.wb_sunny_outlined,
            'Cuaca hari ini',
            trailing: Text('Sukamaju', style: TextStyle(fontSize: 12, color: AppColors.textDim)),
          ),
          const SizedBox(height: 14),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '31°',
                style: TextStyle(fontSize: 52, fontWeight: FontWeight.w200, height: 1, letterSpacing: -2),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Cerah berawan', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                      SizedBox(height: 2),
                      Text('Hujan lebat mulai 16.00', style: TextStyle(fontSize: 12, color: AppColors.sun)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Row(
            children: [
              _Stat(Icons.water_outlined, '68%', 'Lembap udara'),
              _Stat(Icons.air, '12 km/j', 'Angin'),
              _Stat(Icons.umbrella_outlined, '70%', 'Peluang hujan'),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 138,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < hourly.length; i++)
                  Expanded(
                    child: _HourBar(
                      data: hourly[i],
                      color: _tempColor(hourly[i].temp),
                      now: i == nowIndex,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.value, this.label);
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textDim),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                Text(
                  label,
                  style: const TextStyle(fontSize: 11, color: AppColors.textFaint),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HourBar extends StatelessWidget {
  const _HourBar({required this.data, required this.color, required this.now});
  final HourlyWeather data;
  final Color color;
  final bool now;

  @override
  Widget build(BuildContext context) {
    final k = ((data.temp - 20) / 14).clamp(0.15, 1.0);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 3),
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: now ? Colors.white.withValues(alpha: 0.08) : null,
        borderRadius: BorderRadius.circular(14),
        border: now ? Border.all(color: AppColors.lime.withValues(alpha: 0.6)) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '${data.temp}°',
            style: TextStyle(fontSize: 12, fontWeight: now ? FontWeight.w700 : FontWeight.w500),
          ),
          const SizedBox(height: 4),
          Container(
            width: 8,
            height: 56 * k,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color, color.withValues(alpha: 0.25)],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Icon(data.icon, size: 15, color: AppColors.textDim),
          const SizedBox(height: 4),
          Text(
            now ? 'Kini' : data.hour.toString().padLeft(2, '0'),
            style: TextStyle(
              fontSize: 11,
              color: now ? AppColors.lime : AppColors.textFaint,
              fontWeight: now ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: child,
    );
  }
}
