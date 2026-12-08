import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import '../theme/kinetic_theme.dart';

class CustomTitleBar extends StatefulWidget {
  final VoidCallback? onSettingsPressed;

  const CustomTitleBar({super.key, this.onSettingsPressed});

  @override
  State<CustomTitleBar> createState() => _CustomTitleBarState();
}

class _CustomTitleBarState extends State<CustomTitleBar> {
  bool _closeHovered = false;
  bool _minimizeHovered = false;
  bool _githubHovered = false;
  bool _settingsHovered = false;

  void _handleMinimize() {
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      windowManager.minimize();
    }
  }

  void _handleClose() {
    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
      windowManager.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = KineticPalette.of(context);

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: palette.isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white.withValues(alpha: 0.65),
        border: Border(
          bottom: BorderSide(color: palette.border, width: 1.0),
        ),
      ),
      child: Row(
        children: [
          // Left: App brand mark & title inside drag area
          DragToMoveArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Image.asset(
                      'Assets/app_icon.png',
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'THUMBFORGE',
                    style: KineticTheme.labelSmall.copyWith(
                      color: palette.foreground,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Center: Fill remaining space as draggable region
          Expanded(
            child: DragToMoveArea(
              child: Container(
                color: Colors.transparent,
              ),
            ),
          ),

          // Right Controls: Theme Toggle & Window Buttons
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Github Button
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _githubHovered = true),
                onExit: (_) => setState(() => _githubHovered = false),
                child: GestureDetector(
                  onTap: () {
                    if (!Platform.environment.containsKey('FLUTTER_TEST')) {
                      Process.run('cmd', ['/c', 'start', 'https://github.com/mahtab-jack/ThumbForge']);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    color: _githubHovered ? palette.surface : Colors.transparent,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CustomPaint(
                          size: const Size(15, 15),
                          painter: _GitHubIconPainter(color: palette.foreground),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'GITHUB',
                          style: KineticTheme.labelSmall.copyWith(
                            color: palette.foreground,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 24,
                color: palette.border,
              ),

              // Settings Button
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _settingsHovered = true),
                onExit: (_) => setState(() => _settingsHovered = false),
                child: GestureDetector(
                  onTap: widget.onSettingsPressed,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 44,
                    height: 42,
                    color: _settingsHovered ? palette.surface : Colors.transparent,
                    child: Center(
                      child: Icon(
                        Icons.settings_outlined,
                        size: 16,
                        color: palette.foreground,
                      ),
                    ),
                  ),
                ),
              ),

              Container(
                width: 1,
                height: 24,
                color: palette.border,
              ),

              // Minimize
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _minimizeHovered = true),
                onExit: (_) => setState(() => _minimizeHovered = false),
                child: GestureDetector(
                  onTap: _handleMinimize,
                  child: Container(
                    width: 46,
                    height: 42,
                    color: _minimizeHovered ? palette.surface : Colors.transparent,
                    child: Center(
                      child: Icon(
                        Icons.remove,
                        size: 16,
                        color: palette.foreground,
                      ),
                    ),
                  ),
                ),
              ),

              // Close
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _closeHovered = true),
                onExit: (_) => setState(() => _closeHovered = false),
                child: GestureDetector(
                  onTap: _handleClose,
                  child: Container(
                    width: 46,
                    height: 42,
                    color: _closeHovered ? KineticColors.error : Colors.transparent,
                    child: Center(
                      child: Icon(
                        Icons.close,
                        size: 16,
                        color: _closeHovered ? Colors.white : palette.foreground,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GitHubIconPainter extends CustomPainter {
  final Color color;
  _GitHubIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // GitHub Octocat mark normalized to 24x24 viewBox
    final scale = size.width / 24.0;
    canvas.save();
    canvas.scale(scale, size.height / 24.0);

    final path = Path()
      ..moveTo(12, 0.5)
      ..cubicTo(5.37, 0.5, 0, 5.87, 0, 12.5)
      ..cubicTo(0, 17.8, 3.44, 22.3, 8.21, 23.89)
      ..cubicTo(8.81, 24.0, 9.03, 23.63, 9.03, 23.31)
      ..cubicTo(9.03, 23.02, 9.02, 22.27, 9.02, 21.26)
      ..cubicTo(5.67, 21.99, 4.97, 19.65, 4.97, 19.65)
      ..cubicTo(4.42, 18.26, 3.63, 17.89, 3.63, 17.89)
      ..cubicTo(2.54, 17.15, 3.71, 17.16, 3.71, 17.16)
      ..cubicTo(4.92, 17.25, 5.56, 18.4, 5.56, 18.4)
      ..cubicTo(6.63, 20.24, 8.38, 19.71, 9.07, 19.4)
      ..cubicTo(9.18, 18.62, 9.49, 18.09, 9.83, 17.79)
      ..cubicTo(7.16, 17.49, 4.35, 16.46, 4.35, 11.86)
      ..cubicTo(4.35, 10.55, 4.82, 9.48, 5.59, 8.64)
      ..cubicTo(5.47, 8.33, 5.05, 7.11, 5.71, 5.45)
      ..cubicTo(5.71, 5.45, 6.72, 5.13, 9.01, 6.68)
      ..cubicTo(9.97, 6.41, 11.0, 6.28, 12.02, 6.27)
      ..cubicTo(13.04, 6.28, 14.07, 6.41, 15.03, 6.68)
      ..cubicTo(17.32, 5.13, 18.33, 5.45, 18.33, 5.45)
      ..cubicTo(18.99, 7.11, 18.57, 8.33, 18.45, 8.64)
      ..cubicTo(19.22, 9.48, 19.69, 10.55, 19.69, 11.86)
      ..cubicTo(19.69, 16.47, 16.88, 17.49, 14.2, 17.78)
      ..cubicTo(14.63, 18.15, 15.01, 18.88, 15.01, 20.0)
      ..cubicTo(15.01, 21.6, 15.0, 22.89, 15.0, 23.31)
      ..cubicTo(15.0, 23.63, 15.22, 24.01, 15.83, 23.89)
      ..cubicTo(20.56, 22.3, 24.0, 17.8, 24.0, 12.5)
      ..cubicTo(24.0, 5.87, 18.63, 0.5, 12.0, 0.5)
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GitHubIconPainter oldDelegate) => oldDelegate.color != color;
}
