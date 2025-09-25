import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'store_select_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
        ..forward();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AppState>().loadSession();
      await Future.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, StoreSelectScreen.route);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const surface = Color(0xFFFFF7FA);
    const petalPink = Color(0xFFFFE4EC);
    const bubblePink = Color(0xFFFFA7C4);
    const subtitleWarmGray = Color(0xFF6B4B57);

    return Scaffold(
      backgroundColor: surface,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter, end: Alignment.bottomCenter,
            colors: [surface, petalPink],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _c, curve: Curves.easeOut),
            child: ScaleTransition(
              scale: Tween<double>(begin: .96, end: 1).animate(
                CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: const [
                  _BrandTitle(),
                  SizedBox(height: 8),
                  Text(
                    'tus compras locales favoritas',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: subtitleWarmGray,
                    ),
                  ),
                  SizedBox(height: 22),
                  _HeartBeat(size: 22, color: bubblePink),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class _BrandTitle extends StatelessWidget {
  const _BrandTitle();

  @override
  Widget build(BuildContext context) {
    const bubblePink = Color(0xFFFFA7C4);
    return _GradientText(
      'QuickCart',
      style: const TextStyle(
        fontSize: 42,
        fontWeight: FontWeight.w900,
        fontStyle: FontStyle.italic,
        letterSpacing: .3,
      ),
      gradient: const LinearGradient(
        colors: [Color(0xFFFF6F91), bubblePink],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ),
    );
  }
}

class _GradientText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient gradient;
  const _GradientText(this.text, {required this.style, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => gradient.createShader(Offset.zero & bounds.size),
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: style.copyWith(color: Colors.white),
      ),
    );
  }
}


class _HeartBeat extends StatefulWidget {
  final double size;
  final Color color;
  const _HeartBeat({required this.size, required this.color});

  @override
  State<_HeartBeat> createState() => _HeartBeatState();
}

class _HeartBeatState extends State<_HeartBeat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _hb =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
        ..repeat();

  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.18).chain(CurveTween(curve: Curves.easeOut)), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.18, end: 1.0).chain(CurveTween(curve: Curves.easeIn)), weight: 20),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.12).chain(CurveTween(curve: Curves.easeOut)), weight: 15),
    TweenSequenceItem(tween: Tween(begin: 1.12, end: 1.0).chain(CurveTween(curve: Curves.easeIn)), weight: 15),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 20),
  ]).animate(_hb);

  @override
  void dispose() {
    _hb.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (_, __) {
        final glow = ( (_scale.value - 1.0) * 40 ).clamp(0.0, 16.0);
        return Container(
          width: widget.size + 16,
          height: widget.size + 16,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.35),
                blurRadius: glow,
                spreadRadius: glow * .25,
              ),
            ],
          ),
          child: Transform.scale(
            scale: _scale.value,
            child: Icon(Icons.favorite_rounded, size: widget.size, color: widget.color),
          ),
        );
      },
    );
  }
}
