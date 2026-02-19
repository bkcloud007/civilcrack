import 'package:flutter/services.dart';

class SecurityService {
  // Prevent screenshots (Android/iOS)
  static Future<void> enableSecureMode() async {
    try {
      await SystemChannels.platform.invokeMethod('enableSecureMode');
    } catch (e) {
      // Platform doesn't support or already enabled
    }
  }

  static Future<void> disableSecureMode() async {
    try {
      await SystemChannels.platform.invokeMethod('disableSecureMode');
    } catch (e) {
      // Ignore
    }
  }

  // Detect jailbreak/root
  static Future<bool> isDeviceCompromised() async {
    try {
      final result = await SystemChannels.platform.invokeMethod('checkRootJailbreak');
      return result as bool? ?? false;
    } catch (e) {
      return false; // Assume safe if check fails
    }
  }

  // Add watermark overlay
  static Widget watermarkOverlay({
    required String phoneNumber,
    required Widget child,
  }) {
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(
              painter: WatermarkPainter(phoneNumber: phoneNumber),
            ),
          ),
        ),
      ],
    );
  }
}

class WatermarkPainter extends CustomPainter {
  final String phoneNumber;

  WatermarkPainter({required this.phoneNumber});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x08FFFFFF) // Very faint white
      ..style = PaintingStyle.fill;

    final textStyle = TextStyle(
      color: const Color(0x08FFFFFF),
      fontSize: 12,
      fontFamily: 'monospace',
    );

    final textSpan = TextSpan(
      text: phoneNumber,
      style: textStyle,
    );

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();

    // Draw watermark diagonally across screen
    final xInterval = size.width / 3;
    final yInterval = size.height / 5;

    for (var x = 0.0; x < size.width; x += xInterval) {
      for (var y = 0.0; y < size.height; y += yInterval) {
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(-0.3); // Diagonal angle
        textPainter.paint(canvas, Offset.zero);
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(WatermarkPainter oldDelegate) {
    return phoneNumber != oldDelegate.phoneNumber;
  }
}
