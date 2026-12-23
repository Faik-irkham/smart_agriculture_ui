import 'package:flutter/material.dart';

import '../data/mock.dart';
import '../painters/chart_painters.dart';
import '../painters/landscape_painter.dart';
import '../theme.dart';
import '../widgets/glass.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> with SingleTickerProviderStateMixin {
  late final _gauge = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..forward();
  final DateTime _today = DateTime.now();
  int _offset = 0;
  final Map<int, List<FarmTask>> _tasks = {};

  List<FarmTask> get _dayTasks => _tasks.putIfAbsent(_offset, () => tasksFor(_offset));
  DateTime get _day => _today.add(Duration(days: _offset));

  @override
  void dispose() {
    _gauge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _header(pad)),
        SliverToBoxAdapter(
          child: _WeekStrip(
            today: _today,
            offset: _offset,
            onSelect: (o) => setState(() => _offset = o),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverList.list(
            children: [
              _TaskList(
                tasks: _dayTasks,
                isToday: _offset == 0,
                onToggle: (t) => setState(() => t.done = !t.done),
              ),
              const SizedBox(height: 12),
              _DistributionCard(progress: _gauge),
              const SizedBox(height: 20),
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Text('Menuju panen', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        const SliverToBoxAdapter(child: _HarvestRow()),
        SliverToBoxAdapter(child: SizedBox(height: pad.bottom + 110)),
      ],
    );
  }

  Widget _header(EdgeInsets pad) {
    final d = _day;
    final evening = _today.hour >= 17 || _today.hour < 6;
    return SizedBox(
      height: 300 + pad.top,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: LandscapePainter(
                palette: evening ? LandscapePalette.dawn : LandscapePalette.day,
                sunX: 0.78,
                horizon: 0.52,
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 170,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000D1F17), AppColors.night],
                ),
              ),
            ),
          ),
          Positioned(
            top: pad.top + 10,
            left: 20,
            right: 20,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    greeting(_today),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: evening ? AppColors.text : AppColors.night,
                    ),
                  ),
                ),
                GlassIconButton(
                  icon: Icons.calendar_month_outlined,
                  tooltip: 'Kalender',
                  onTap: () => setState(() => _offset = 0),
                ),
              ],
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 18,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${d.day}',
                  style: const TextStyle(fontSize: 76, fontWeight: FontWeight.w200, height: 0.9, letterSpacing: -3),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dayName(d), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      Text(
                        '${monthName(d)} ${d.year}',
                        style: const TextStyle(fontSize: 14, color: AppColors.textDim),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const Glass(
                  radius: 18,
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Icon(Icons.wb_sunny_outlined, size: 18, color: AppColors.sun),
                      SizedBox(width: 6),
                      Text('31°', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ],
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

class _WeekStrip extends StatelessWidget {
  const _WeekStrip({required this.today, required this.offset, required this.onSelect});
  final DateTime today;
  final int offset;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final mondayOffset = -(today.weekday - 1);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          for (var i = 0; i < 7; i++)
            Expanded(child: _day(mondayOffset + i)),
        ],
      ),
    );
  }

  Widget _day(int o) {
    final d = today.add(Duration(days: o));
    final selected = o == offset;
    final isToday = o == 0;
    return GestureDetector(
      onTap: () => onSelect(o),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.lime : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            Text(
              dayShort(d),
              style: TextStyle(
                fontSize: 11,
                color: selected ? AppColors.night : AppColors.textFaint,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${d.day}',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.night : AppColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isToday ? (selected ? AppColors.night : AppColors.lime) : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskList extends StatelessWidget {
  const _TaskList({required this.tasks, required this.isToday, required this.onToggle});
  final List<FarmTask> tasks;
  final bool isToday;
  final ValueChanged<FarmTask> onToggle;

  @override
  Widget build(BuildContext context) {
    final done = tasks.where((t) => t.done).length;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(
            Icons.checklist,
            isToday ? 'Tugas hari ini' : 'Tugas',
            trailing: Text(
              '$done dari ${tasks.length} selesai',
              style: const TextStyle(fontSize: 12, color: AppColors.textDim),
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: tasks.isEmpty ? 0 : done / tasks.length,
              minHeight: 5,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              color: AppColors.lime,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < tasks.length; i++)
            _TaskTile(
              task: tasks[i],
              last: i == tasks.length - 1,
              onTap: () => onToggle(tasks[i]),
            ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.last, required this.onTap});
  final FarmTask task;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = task.done;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 46,
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Text(
                  task.time,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: done ? AppColors.textFaint : AppColors.textDim,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 28,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: done ? AppColors.lime : Colors.transparent,
                      border: Border.all(color: done ? AppColors.lime : AppColors.textFaint, width: 1.6),
                    ),
                    child: done ? const Icon(Icons.check, size: 13, color: AppColors.night) : null,
                  ),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 1.5,
                        margin: const EdgeInsets.only(top: 4),
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: done ? AppColors.textFaint : AppColors.text,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: AppColors.textFaint,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(task.icon, size: 13, color: AppColors.textFaint),
                        const SizedBox(width: 4),
                        Text(
                          task.plotId == 'Semua' ? 'Semua petak' : 'Petak ${task.plotId}',
                          style: const TextStyle(fontSize: 12, color: AppColors.textFaint),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DistributionCard extends StatelessWidget {
  const _DistributionCard({required this.progress});
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final total = plots.fold<double>(0, (a, p) => a + p.hectares);
    final byCrop = {
      for (final c in Crop.values)
        c: plots.where((p) => p.crop == c).fold<double>(0, (a, p) => a + p.hectares),
    };

    return _Card(
      child: Column(
        children: [
          const SectionTitle(Icons.donut_large_outlined, 'Sebaran tanaman'),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: CropGaugePainter(
                      progress: progress,
                      segments: [
                        for (final c in Crop.values) GaugeSegment(byCrop[c]! / total, c.color),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        idNum(total),
                        style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w300, height: 1),
                      ),
                      const SizedBox(height: 2),
                      const Text('hektar ditanami', style: TextStyle(fontSize: 12, color: AppColors.textDim)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final c in Crop.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: c.color, borderRadius: BorderRadius.circular(3)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(c.label, style: const TextStyle(fontSize: 14))),
                  SizedBox(
                    width: 64,
                    child: Text(
                      '${idNum(byCrop[c]! / total * 100)}%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 14, color: AppColors.textDim),
                    ),
                  ),
                  SizedBox(
                    width: 64,
                    child: Text(
                      '${idNum(byCrop[c]!)} ha',
                      textAlign: TextAlign.right,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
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

class _HarvestRow extends StatelessWidget {
  const _HarvestRow();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 172,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: Crop.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (_, i) {
          final c = Crop.values[i];
          final mine = plots.where((p) => p.crop == c).toList();
          final avgAge = mine.fold<int>(0, (a, p) => a + p.age) / mine.length;
          final progress = (avgAge / c.cycleDays).clamp(0.0, 1.0);
          final daysLeft = (c.cycleDays - avgAge).round();
          return Container(
            width: 168,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [c.color.withValues(alpha: 0.28), c.color.withValues(alpha: 0.06)],
              ),
              border: Border.all(color: c.color.withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(c.icon, color: c.color, size: 22),
                    const SizedBox(width: 8),
                    Text(c.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${mine.length} petak',
                  style: const TextStyle(fontSize: 12, color: AppColors.textDim),
                ),
                const Spacer(),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '±$daysLeft',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300),
                      ),
                      const TextSpan(
                        text: ' hari',
                        style: TextStyle(fontSize: 13, color: AppColors.textDim),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: Colors.white.withValues(alpha: 0.1),
                    color: c.color,
                  ),
                ),
              ],
            ),
          );
        },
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
