import 'package:flutter/material.dart';
import '../theme/kinetic_theme.dart';

class KineticToggleCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onTap;

  const KineticToggleCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
    this.onTap,
  });

  @override
  State<KineticToggleCard> createState() => _KineticToggleCardState();
}

class _KineticToggleCardState extends State<KineticToggleCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = KineticPalette.of(context);

    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
        decoration: palette.glassDecoration(
          active: widget.value,
          hovered: _isHovered,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(
                    widget.icon,
                    size: 20,
                    color: widget.value ? palette.accent : palette.mutedForeground,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: KineticTheme.cardTitle.copyWith(
                        color: palette.foreground,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Sharp AMOLED liquid glass toggle switch
            GestureDetector(
              onTap: () => widget.onChanged(!widget.value),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: 56,
                  height: 30,
                  decoration: BoxDecoration(
                    color: widget.value
                        ? palette.accent
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.zero,
                    border: Border.all(
                      color: widget.value
                          ? Colors.white.withValues(alpha: 0.35)
                          : palette.border,
                      width: 1.5,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 160),
                        curve: Curves.easeOutCubic,
                        left: widget.value ? 28 : 4,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: widget.value
                                ? palette.accentForeground
                                : palette.mutedForeground,
                            borderRadius: BorderRadius.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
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
