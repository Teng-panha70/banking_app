import 'package:flutter/material.dart';
import 'app_theme.dart' show LedgerColors;

/// Shown once when the app launches: the Betta Bank logo fades and scales
/// in on a navy background, sits for a moment, then crossfades into the
/// main app. Auto-advances after a couple of seconds — no tap needed.
class SplashScreen extends StatefulWidget {
  final WidgetBuilder nextScreenBuilder;

  const SplashScreen({
    super.key,
    required this.nextScreenBuilder,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _logoScale;
  late final Animation<double> _taglineOpacity;

  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    // Logo fades and scales in over the first ~70% of the animation.
    _logoOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.7, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );

    // Tagline trails in slightly after the logo for a layered feel.
    _taglineOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeOut),
    );

    _controller.forward();

    // Auto-advance to the main app after the entrance plays out and a
    // short hold, ~2 seconds total from launch.
    Future.delayed(const Duration(milliseconds: 2000), _goToApp);
  }

  void _goToApp() {
    if (_isNavigating || !mounted) return;
    _isNavigating = true;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) =>
            widget.nextScreenBuilder(context),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _logoOpacity.value,
              child: Transform.scale(
                scale: _logoScale.value,
                child: child,
              ),
            );
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // The logo's own background is solid white, so on a white
              // splash it sits directly on the page with no card/shadow
              // needed — it just reads as part of the background.
              SizedBox(
                width: 220,
                height: 220,
                child: Image.asset(
                  'assets/logobg.png',
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 28),
              FadeTransition(
                opacity: _taglineOpacity,
                child: Text(
                  'BETTER TODAY, BETTER TOMORROW',
                  style: TextStyle(
                    color: LedgerColors.navy,
                    fontSize: 12,
                    letterSpacing: 2.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}