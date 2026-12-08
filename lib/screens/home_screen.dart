import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/kinetic_theme.dart';
import '../services/shell_service.dart';
import '../widgets/custom_title_bar.dart';
import '../widgets/kinetic_button.dart';
import '../widgets/kinetic_toggle_card.dart';
import '../widgets/preview_gallery.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isApplyLoading = false;
  bool _isResetLoading = false;
  bool _isRefreshLoading = false;

  bool get _isAnyActionLoading =>
      _isApplyLoading || _isResetLoading || _isRefreshLoading;

  bool _pdfEnabled = true;
  bool _videoEnabled = true;
  bool _audioEnabled = true;
  bool _apkEnabled = true;
  bool _codeEnabled = true;
  bool _htmlEnabled = true;
  bool _epubEnabled = true;
  bool _imageEnabled = true;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    final s = await ShellService.getStatus();
    if (mounted) {
      setState(() {
        if (s.isDllRegistered) {
          _pdfEnabled = s.isPdfEnabled;
          _videoEnabled = s.isVideoEnabled;
          _audioEnabled = s.isAudioEnabled;
          _apkEnabled = s.isApkEnabled;
          _codeEnabled = s.isCodeEnabled;
          _htmlEnabled = s.isHtmlEnabled;
          _epubEnabled = s.isEpubEnabled;
          _imageEnabled = s.isImageEnabled;
        }
      });
    }
  }

  Future<void> _handleApply() async {
    setState(() {
      _isApplyLoading = true;
    });

    final ok = await ShellService.applyThumbnails(
      enablePdf: _pdfEnabled,
      enableVideo: _videoEnabled,
      enableAudio: _audioEnabled,
      enableApk: _apkEnabled,
      enableCode: _codeEnabled,
      enableHtml: _htmlEnabled,
      enableEpub: _epubEnabled,
      enableImage: _imageEnabled,
    );

    if (ok) {
      await ShellService.refreshExplorer();
    }
    await _refreshStatus();

    if (mounted) {
      setState(() {
        _isApplyLoading = false;
      });
      _showStatusPopup(
        title: ok ? 'THUMBNAILS APPLIED' : 'REGISTRATION FAILED',
        message: ok
            ? 'Custom thumbnail handlers are registered, cache purged, and Windows Explorer notified.'
            : 'Could not register all thumbnail providers. Please check component availability.',
        isSuccess: ok,
      );
    }
  }

  Future<void> _handleReset() async {
    setState(() {
      _isResetLoading = true;
    });

    final ok = await ShellService.resetThumbnails();
    if (ok) {
      await ShellService.refreshExplorer();
    }
    await _refreshStatus();

    if (mounted) {
      setState(() {
        _isResetLoading = false;
      });
      _showStatusPopup(
        title: ok ? 'DEFAULTS RESTORED' : 'RESET WARNING',
        message: ok
            ? 'Windows default thumbnails restored, cache purged, and Windows Explorer notified.'
            : 'Reset completed with warnings.',
        isSuccess: ok,
      );
    }
  }

  Future<void> _handleRefreshCache() async {
    setState(() {
      _isRefreshLoading = true;
    });

    final ok = await ShellService.refreshExplorer();

    if (mounted) {
      setState(() {
        _isRefreshLoading = false;
      });
      _showStatusPopup(
        title: ok ? 'CACHE PURGED' : 'REFRESH FAILED',
        message: ok
            ? 'Thumbnail cache cleared and Windows Explorer reloaded.'
            : 'Failed to purge thumbnail cache.',
        isSuccess: ok,
      );
    }
  }

  void _showStatusPopup({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) {
        final palette = KineticPalette.of(context);
        final statusColor = isSuccess ? palette.accent : KineticColors.error;

        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                width: 440,
                decoration: BoxDecoration(
                  color: const Color(0xE007070C),
                  borderRadius: BorderRadius.zero,
                  border: Border.all(color: palette.borderLight, width: 1.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        border: Border(
                          bottom: BorderSide(color: palette.border, width: 1.0),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                color: statusColor,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                title,
                                style: KineticTheme.cardTitle.copyWith(
                                  color: palette.foreground,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(dialogContext).pop(),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Icon(
                                Icons.close,
                                size: 18,
                                color: palette.mutedForeground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        message,
                        style: KineticTheme.bodyText.copyWith(
                          color: palette.foreground.withValues(alpha: 0.9),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showProviderInfoPopup({
    required String title,
    required IconData icon,
    required String description,
    required List<String> tags,
  }) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) {
        final palette = KineticPalette.of(context);
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                width: 440,
                decoration: BoxDecoration(
                  color: const Color(0xE007070C),
                  borderRadius: BorderRadius.zero,
                  border: Border.all(color: palette.borderLight, width: 1.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        border: Border(
                          bottom: BorderSide(color: palette.border, width: 1.0),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(icon, size: 18, color: palette.accent),
                              const SizedBox(width: 10),
                              Text(
                                title,
                                style: KineticTheme.cardTitle.copyWith(
                                  color: palette.foreground,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(dialogContext).pop(),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Icon(
                                Icons.close,
                                size: 18,
                                color: palette.mutedForeground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            description,
                            style: KineticTheme.bodyText.copyWith(
                              color: palette.foreground.withValues(alpha: 0.9),
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'SUPPORTED FILE TYPES',
                            style: KineticTheme.labelSmall.copyWith(
                              color: palette.mutedForeground,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: tags.map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.06),
                                  borderRadius: BorderRadius.zero,
                                  border: Border.all(
                                    color: palette.border,
                                    width: 1.0,
                                  ),
                                ),
                                child: Text(
                                  tag,
                                  style: KineticTheme.labelSmall.copyWith(
                                    color: palette.foreground,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _openSettingsDialog() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      builder: (dialogContext) {
        final palette = KineticPalette.of(context);
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          child: ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                width: 440,
                decoration: BoxDecoration(
                  color: const Color(0xE007070C),
                  borderRadius: BorderRadius.zero,
                  border: Border.all(color: palette.borderLight, width: 1.5),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.05),
                        border: Border(
                          bottom: BorderSide(color: palette.border, width: 1.0),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                color: palette.accent,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'SETTINGS',
                                style: KineticTheme.cardTitle.copyWith(
                                  color: palette.foreground,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => Navigator.of(dialogContext).pop(),
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: Icon(
                                Icons.close,
                                size: 18,
                                color: palette.mutedForeground,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'EXPLORER THUMBNAIL CACHE',
                            style: KineticTheme.labelSmall.copyWith(
                              color: palette.mutedForeground,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 12),
                          KineticButton(
                            label: 'PURGE CACHE & RELOAD EXPLORER',
                            variant: KineticButtonVariant.outline,
                            height: 44,
                            isLoading: _isRefreshLoading,
                            onPressed: _isAnyActionLoading
                                ? null
                                : () async {
                                    Navigator.of(dialogContext).pop();
                                    await _handleRefreshCache();
                                  },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = KineticPalette.of(context);

    return Scaffold(
      backgroundColor: palette.background,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.85, -0.85),
            radius: 1.35,
            colors: palette.isDark
                ? [
                    palette.accent.withValues(alpha: 0.14),
                    const Color(0xFF000000),
                  ]
                : [
                    palette.accent.withValues(alpha: 0.10),
                    const Color(0xFFECEEF6),
                  ],
          ),
        ),
        child: Column(
          children: [
            // Custom Frameless Top Bar with Window Controls & Theme Switcher
            CustomTitleBar(onSettingsPressed: _openSettingsDialog),

            // Main Responsive Content Area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Control Column
                    Expanded(
                      flex: 5,
                      child: Container(
                        decoration: palette.glassDecoration(),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.04),
                                border: Border(
                                  bottom: BorderSide(color: palette.border, width: 1.0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    color: palette.accent,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'THUMBNAIL PROVIDERS',
                                    style: KineticTheme.cardTitle.copyWith(
                                      color: palette.foreground,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                                Expanded(
                                  child: SingleChildScrollView(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        // Module 01: PDF
                                        KineticToggleCard(
                                          icon: Icons.picture_as_pdf_outlined,
                                          title: 'PDF',
                                          value: _pdfEnabled,
                                          onChanged: (val) => setState(() => _pdfEnabled = val),
                                          onTap: () => _showProviderInfoPopup(
                                            title: 'PDF',
                                            icon: Icons.picture_as_pdf_outlined,
                                            description:
                                                'Renders Page 1 previews at full document height via PDFium, with centered lock and warning indicators for password-protected or corrupted PDFs.',
                                            tags: const ['.PDF', 'PAGE 1', 'LOCKED', 'CORRUPT', 'PDFIUM'],
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        // Module 02: Video
                                        KineticToggleCard(
                                          icon: Icons.movie_outlined,
                                          title: 'Video',
                                          value: _videoEnabled,
                                          onChanged: (val) => setState(() => _videoEnabled = val),
                                          onTap: () => _showProviderInfoPopup(
                                            title: 'Video',
                                            icon: Icons.movie_outlined,
                                            description:
                                                'Extracts frames with FFmpeg while preserving 16:9, 9:16, and 1:1 aspect ratios and a centered play-button overlay.',
                                            tags: const [
                                              '.MP4', '.MKV', '.AVI', '.MOV', '.WEBM',
                                              '.WMV', '.FLV', '.M4V', '.TS', '.3GP',
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        // Module 03: Audio
                                        KineticToggleCard(
                                          icon: Icons.music_note_outlined,
                                          title: 'Audio',
                                          value: _audioEnabled,
                                          onChanged: (val) => setState(() => _audioEnabled = val),
                                          onTap: () => _showProviderInfoPopup(
                                            title: 'Audio',
                                            icon: Icons.music_note_outlined,
                                            description:
                                                'Displays embedded album cover art with a centered music emblem, or a vinyl disc fallback when no cover art is present.',
                                            tags: const [
                                              '.MP3', '.FLAC', '.WAV', '.M4A',
                                              '.AAC', '.OGG', '.WMA', '.OPUS',
                                            ],
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        // Module 04: APK
                                        KineticToggleCard(
                                          icon: Icons.android_outlined,
                                          title: 'APK',
                                          value: _apkEnabled,
                                          onChanged: (val) => setState(() => _apkEnabled = val),
                                          onTap: () => _showProviderInfoPopup(
                                            title: 'APK',
                                            icon: Icons.android_outlined,
                                            description:
                                                'Extracts the Android app launcher icon directly from the APK package and centers it cleanly on a thumbnail card.',
                                            tags: const ['.APK', 'APP ICON'],
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        // Module 05: Code & Markup
                                        KineticToggleCard(
                                          icon: Icons.code,
                                          title: 'Code & Markup',
                                          value: _codeEnabled,
                                          onChanged: (val) => setState(() => _codeEnabled = val),
                                          onTap: () => _showProviderInfoPopup(
                                            title: 'Code & Markup',
                                            icon: Icons.code,
                                            description:
                                                'Generates syntax-highlighted code sheets with line numbers and a format badge header.',
                                            tags: const ['.JSON', '.MD', '.MARKDOWN', '.JS', '.MJS', '.CSS'],
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        // Module 06: HTML
                                        KineticToggleCard(
                                          icon: Icons.language,
                                          title: 'HTML',
                                          value: _htmlEnabled,
                                          onChanged: (val) => setState(() => _htmlEnabled = val),
                                          onTap: () => _showProviderInfoPopup(
                                            title: 'HTML',
                                            icon: Icons.language,
                                            description:
                                                'Renders live web page previews in an A4-ratio layout instead of plain source text.',
                                            tags: const ['.HTML', '.HTM', 'A4 RATIO'],
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        // Module 07: EPUB
                                        KineticToggleCard(
                                          icon: Icons.menu_book_outlined,
                                          title: 'EPUB',
                                          value: _epubEnabled,
                                          onChanged: (val) => setState(() => _epubEnabled = val),
                                          onTap: () => _showProviderInfoPopup(
                                            title: 'EPUB',
                                            icon: Icons.menu_book_outlined,
                                            description:
                                                'Renders an A4 book sheet with embedded cover art or chapter preview.',
                                            tags: const ['.EPUB', 'COVER ART', 'A4 SHEET'],
                                          ),
                                        ),

                                        const SizedBox(height: 12),

                                        // Module 08: HEIC / HEIF Images
                                        KineticToggleCard(
                                          icon: Icons.photo_outlined,
                                          title: 'HEIC',
                                          value: _imageEnabled,
                                          onChanged: (val) => setState(() => _imageEnabled = val),
                                          onTap: () => _showProviderInfoPopup(
                                            title: 'HEIC',
                                            icon: Icons.photo_outlined,
                                            description:
                                                'Decodes Apple HEIC and HEIF photos via FFmpeg with full aspect ratio preservation.',
                                            tags: const ['.HEIC', '.HEIF'],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                  const SizedBox(width: 20),

                  // Right Live Preview Column
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Expanded(
                          child: PreviewGallery(),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: KineticButton(
                                label: 'RESET DEFAULTS',
                                variant: KineticButtonVariant.outline,
                                isLoading: _isResetLoading,
                                onPressed: _isAnyActionLoading ? null : _handleReset,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 3,
                              child: KineticButton(
                                label: 'APPLY THUMBNAILS',
                                variant: KineticButtonVariant.primary,
                                isLoading: _isApplyLoading,
                                onPressed: _isAnyActionLoading ? null : _handleApply,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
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
