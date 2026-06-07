import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/location_provider.dart';
import '../providers/alert_provider.dart';
import '../utils/app_colors.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final loc = context.read<LocationProvider>();
    final alertProv = context.read<AlertProvider>();

    await loc.loadSavedLocation();
    await alertProv.loadPreferences();

    if (!loc.hasLocation) {
      await loc.detectLocation();
    }

    if (loc.hasLocation) {
      await alertProv.fetchAlerts(
        lat: loc.latitude,
        lon: loc.longitude,
        district: loc.district,
      );
      if (loc.latitude != null) {
        await alertProv.fetchWeather(loc.latitude!, loc.longitude!);
      }
    }

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // CropXplore logo text
            _CropXploreLogo(),
            const SizedBox(height: 32),
            const CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2.5,
            ),
          ],
        ),
      ),
    );
  }
}

/// CropXplore logo widget — text-based faithful recreation
class _CropXploreLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // "CROP" in black bold
        const Text(
          'CROP',
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        // Drone icon (4-arm cross with dots)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: _DroneIcon(size: 30),
        ),
        // "PLORE" in green bold
        const Text(
          'PLORE',
          style: TextStyle(
            color: Color(0xFF4CAF50),
            fontSize: 28,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

/// Custom drone icon matching the CropXplore logo (4-arm quadcopter shape)
class _DroneIcon extends StatelessWidget {
  final double size;
  const _DroneIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _DronePainter()),
    );
  }
}

class _DronePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final darkGreen = const Color(0xFF1B5E20);
    final lightGreen = const Color(0xFF66BB6A);

    final bodyPaint = Paint()
      ..color = darkGreen
      ..style = PaintingStyle.fill;

    final armPaint = Paint()
      ..color = lightGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.07
      ..strokeCap = StrokeCap.round;

    final dotPaint = Paint()
      ..color = lightGreen
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.18; // body radius
    final armLen = size.width * 0.34;
    final dotR = size.width * 0.09;

    // Body (rounded square)
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: r * 1.8, height: r * 1.8),
      Radius.circular(r * 0.4),
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    // 4 arms (NW, NE, SW, SE)
    final armOffsets = [
      Offset(-armLen, -armLen),
      Offset(armLen, -armLen),
      Offset(-armLen, armLen),
      Offset(armLen, armLen),
    ];
    for (final off in armOffsets) {
      canvas.drawLine(
        Offset(cx + off.dx * 0.28, cy + off.dy * 0.28),
        Offset(cx + off.dx, cy + off.dy),
        armPaint,
      );
      canvas.drawCircle(
          Offset(cx + off.dx, cy + off.dy), dotR, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
