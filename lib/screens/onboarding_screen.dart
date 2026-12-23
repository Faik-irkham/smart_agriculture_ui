import 'package:flutter/material.dart';

import '../painters/landscape_painter.dart';
import '../theme.dart';
import '../widgets/glass.dart';
import 'home_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  late final _fly = AnimationController(vsync: this, duration: const Duration(seconds: 9))..repeat();
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();

  @override
  void dispose() {
    _fly.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _start() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => const HomeShell(),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final pad = MediaQuery.paddingOf(context);
    final sceneH = size.height * 0.68;

    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: sceneH,
            child: CustomPaint(
              painter: LandscapePainter(
                palette: LandscapePalette.dawn,
                showDrone: true,
                progress: _fly,
                horizon: 0.46,
              ),
            ),
          ),
          // Peralihan ke latar gelap
          Positioned(
            top: sceneH * 0.55,
            left: 0,
            right: 0,
            height: sceneH * 0.45 + 2,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x000D1F17), AppColors.night],
                ),
              ),
            ),
          ),

          // Merek
          Positioned(
            top: pad.top + 14,
            left: 24,
            right: 24,
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: const Icon(Icons.spa, size: 18, color: AppColors.night),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Tani Pintar',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _start,
                  child: const Text('Lewati', style: TextStyle(color: AppColors.text)),
                ),
              ],
            ),
          ),

          // Kartu data yang "ditangkap" drone
          Positioned(
            left: 20,
            top: sceneH * 0.60,
            child: _LiveChip(pulse: _pulse),
          ),
          Positioned(
            right: 20,
            top: sceneH * 0.47,
            child: const Glass(
              radius: 18,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('NDVI', style: TextStyle(fontSize: 11, color: AppColors.textDim)),
                  SizedBox(height: 2),
                  Text('0,74', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),

          // Teks dan tombol
          Positioned(
            left: 24,
            right: 24,
            bottom: pad.bottom + 28,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'PERTANIAN PRESISI',
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2.4,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lime,
                  ),
                ),
                const SizedBox(height: 12),
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: 'Panen lebih pasti,\n', style: TextStyle(fontWeight: FontWeight.w300)),
                      TextSpan(text: 'dipandu data.', style: TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  style: TextStyle(fontSize: 38, height: 1.12, letterSpacing: -0.8),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Kelembapan tanah, cuaca per jam, dan jadwal kerja tiap petak sawah, '
                  'semuanya di satu layar.',
                  style: TextStyle(fontSize: 15, height: 1.45, color: AppColors.textDim),
                ),
                const SizedBox(height: 28),
                _StartButton(onTap: _start),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveChip extends StatelessWidget {
  const _LiveChip({required this.pulse});
  final Animation<double> pulse;

  @override
  Widget build(BuildContext context) {
    return Glass(
      radius: 30,
      padding: const EdgeInsets.fromLTRB(10, 8, 16, 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: AnimatedBuilder(
              animation: pulse,
              builder: (_, _) => Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 8 + 14 * pulse.value,
                    height: 8 + 14 * pulse.value,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.lime.withValues(alpha: 0.5 * (1 - pulse.value)),
                    ),
                  ),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.lime),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Memindai Petak B2',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}

class _StartButton extends StatelessWidget {
  const _StartButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.lime,
      borderRadius: BorderRadius.circular(40),
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(26, 8, 8, 8),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Mulai pantau lahan',
                  style: TextStyle(
                    color: AppColors.night,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(color: AppColors.night, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_forward, color: AppColors.lime),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
