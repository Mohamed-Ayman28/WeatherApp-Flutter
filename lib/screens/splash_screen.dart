import 'dart:math';
import 'package:flutter/material.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _gradientCtrl;
  late final AnimationController _logoCtrl;
  late final AnimationController _particleCtrl;
  late final AnimationController _textCtrl;
  late final AnimationController _exitCtrl;
  late final AnimationController _glowCtrl;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _exitOpacity;

  static const _gradientSets = [
    [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
    [Color(0xFF4FACFE), Color(0xFF00F2FE), Color(0xFF0099F7)],
    [Color(0xFF283048), Color(0xFF536976), Color(0xFF859398)],
    [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
  ];
  int _gradientIndex = 0;
  List<Color> get _currentGradient => _gradientSets[_gradientIndex];
  List<Color> get _nextGradient =>
      _gradientSets[(_gradientIndex + 1) % _gradientSets.length];

  final List<_Particle> _particles = [];
  final _rng = Random();

  @override
  void initState() {
    super.initState();
    _spawnParticles();

    _gradientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          setState(() => _gradientIndex =
              (_gradientIndex + 1) % _gradientSets.length);
          _gradientCtrl.forward(from: 0);
        }
      });
    _gradientCtrl.forward();

    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _logoScale = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut)
        .drive(Tween(begin: 0.0, end: 1.0));
    _logoOpacity = CurvedAnimation(parent: _logoCtrl, curve: Curves.easeIn)
        .drive(Tween(begin: 0.0, end: 1.0));

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _particleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    _textCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _textOpacity = CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: 0.0, end: 1.0));
    _textSlide = CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: const Offset(0, 0.4), end: Offset.zero));

    _exitCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _exitOpacity = CurvedAnimation(parent: _exitCtrl, curve: Curves.easeIn)
        .drive(Tween(begin: 1.0, end: 0.0));

    _runSequence();
  }

  void _spawnParticles() {
    for (var i = 0; i < 55; i++) {
      _particles.add(_Particle(
        x: _rng.nextDouble(),
        y: _rng.nextDouble(),
        radius: _rng.nextDouble() * 3 + 1,
        speed: _rng.nextDouble() * 0.18 + 0.06,
        opacity: _rng.nextDouble() * 0.5 + 0.15,
        drift: _rng.nextDouble() * 0.06 - 0.03,
        phase: _rng.nextDouble() * 2 * pi,
      ));
    }
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 700));
    _textCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 2000));
    _exitCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const HomeScreen(),
          transitionDuration: Duration.zero,
        ),
      );
    }
  }

  @override
  void dispose() {
    _gradientCtrl.dispose();
    _logoCtrl.dispose();
    _particleCtrl.dispose();
    _textCtrl.dispose();
    _exitCtrl.dispose();
    _glowCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _exitOpacity,
      child: AnimatedBuilder(
        animation: _gradientCtrl,
        builder: (context, _) {
          final t = _gradientCtrl.value;
          final colors = List.generate(
            3,
            (i) => Color.lerp(_currentGradient[i], _nextGradient[i], t)!,
          );
          return Scaffold(
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  AnimatedBuilder(
                    animation: _particleCtrl,
                    builder: (context, _) => CustomPaint(
                      painter: _ParticlePainter(_particles, _particleCtrl.value),
                      size: Size.infinite,
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedBuilder(
                          animation: Listenable.merge([_logoCtrl, _glowCtrl]),
                          builder: (context, _) {
                            final glow = 20.0 + 14.0 * _glowCtrl.value;
                            return Opacity(
                              opacity: _logoOpacity.value,
                              child: Transform.scale(
                                scale: _logoScale.value,
                                child: Container(
                                  width: 130,
                                  height: 130,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.10),
                                    border: Border.all(
                                      color: Colors.white.withValues(alpha: 0.30),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.cyanAccent
                                            .withValues(alpha: 0.35),
                                        blurRadius: glow,
                                        spreadRadius: glow * 0.4,
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withValues(alpha: 0.08),
                                        blurRadius: 40,
                                        spreadRadius: 10,
                                      ),
                                    ],
                                  ),
                                  child: const _AnimatedWeatherIcon(),
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 40),
                        FadeTransition(
                          opacity: _textOpacity,
                          child: SlideTransition(
                            position: _textSlide,
                            child: Column(
                              children: [
                                const Text(
                                  'SKYVISION',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 8,
                                    height: 1,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'live weather  •  anywhere',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.65),
                                    fontSize: 13,
                                    letterSpacing: 2.5,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: 48,
                    left: 0,
                    right: 0,
                    child: FadeTransition(
                      opacity: _textOpacity,
                      child: const Center(child: _PulsingDots()),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


class _AnimatedWeatherIcon extends StatefulWidget {
  const _AnimatedWeatherIcon();

  @override
  State<_AnimatedWeatherIcon> createState() => _AnimatedWeatherIconState();
}

class _AnimatedWeatherIconState extends State<_AnimatedWeatherIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) => CustomPaint(
        painter: _WeatherIconPainter(_ctrl.value * 2 * pi),
        size: const Size(130, 130),
      ),
    );
  }
}

class _WeatherIconPainter extends CustomPainter {
  final double angle;
  _WeatherIconPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2 - 6;

    final sunPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.amberAccent, Colors.orange.shade600],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 22));
    canvas.drawCircle(Offset(cx, cy), 22, sunPaint);

    final rayPaint = Paint()
      ..color = Colors.amberAccent.withValues(alpha: 0.85)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final a = angle + i * pi / 4;
      canvas.drawLine(
        Offset(cx + cos(a) * 26, cy + sin(a) * 26),
        Offset(cx + cos(a) * 34, cy + sin(a) * 34),
        rayPaint,
      );
    }

    final ca = -angle * 0.4;
    final ccx = cx + cos(ca) * 14;
    final ccy = cy + sin(ca) * 8 + 18;

    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.92)
      ..style = PaintingStyle.fill;

    void blob(double dx, double dy, double r) =>
        canvas.drawCircle(Offset(ccx + dx, ccy + dy), r, cloudPaint);

    blob(0, 0, 13);
    blob(-10, 5, 10);
    blob(10, 5, 10);
    blob(-18, 8, 7);
    blob(18, 8, 7);
    canvas.drawRect(
        Rect.fromLTRB(ccx - 25, ccy + 5, ccx + 25, ccy + 15), cloudPaint);
  }

  @override
  bool shouldRepaint(_WeatherIconPainter old) => old.angle != angle;
}


class _Particle {
  final double x, radius, speed, opacity, drift, phase;
  double y;

  _Particle({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.opacity,
    required this.drift,
    required this.phase,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;

  _ParticlePainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      final y = (p.y - t * p.speed + 1.0) % 1.0;
      final x = p.x + sin(t * 2 * pi + p.phase) * p.drift;
      canvas.drawCircle(
        Offset(x * size.width, y * size.height),
        p.radius,
        Paint()
          ..color = Colors.white.withValues(alpha: p.opacity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.t != t;
}


class _PulsingDots extends StatefulWidget {
  const _PulsingDots();

  @override
  State<_PulsingDots> createState() => _PulsingDotsState();
}

class _PulsingDotsState extends State<_PulsingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final phase = (_ctrl.value - i / 3 + 1.0) % 1.0;
            final scale = 0.6 + 0.4 * sin(phase * pi).clamp(0.0, 1.0);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Transform.scale(
                scale: scale,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white
                        .withValues(alpha: 0.4 + 0.6 * (scale - 0.6) / 0.4),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
