import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/osnova_theme.dart';
import '../controllers/pos_controller.dart';

/// Анімований цифровий дощ у стилі «Матриця» для фону POS-термінала
class MatrixDigitalRainOverlay extends StatefulWidget {
  const MatrixDigitalRainOverlay({super.key});

  @override
  State<MatrixDigitalRainOverlay> createState() =>
      _MatrixDigitalRainOverlayState();
}

class _MatrixDigitalRainOverlayState extends State<MatrixDigitalRainOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _MatrixRainPainter(
                progress: _controller.value,
                primaryColor: OsnovaTheme.gold,
                headColor: OsnovaTheme.goldBright,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _MatrixRainPainter extends CustomPainter {
  final double progress;
  final Color primaryColor;
  final Color headColor;

  _MatrixRainPainter({
    required this.progress,
    required this.primaryColor,
    required this.headColor,
  });

  static const String _glyphs = '0101763OSNOVA0198245367';

  @override
  void paint(Canvas canvas, Size size) {
    const colWidth = 26.0;
    const rowHeight = 18.0;
    final cols = (size.width / colWidth).ceil();
    final rows = (size.height / rowHeight).ceil() + 8;

    for (int c = 0; c < cols; c++) {
      final rnd = Random(c * 97 + 13);
      final speed = 1.0 + rnd.nextDouble() * 1.8;
      final offset = rnd.nextDouble() * rows;
      final tailLen = 7 + rnd.nextInt(9);

      final headRow = ((progress * rows * speed * 2.5) + offset) % (rows + tailLen);

      for (int t = 0; t < tailLen; t++) {
        final r = headRow.floor() - t;
        final y = r * rowHeight;
        if (y < -rowHeight || y > size.height) continue;

        final fade = (1.0 - (t / tailLen)).clamp(0.0, 1.0);
        final isHead = t == 0;
        final glyphIndex = (c * 7 + r + (progress * 40).floor()) % _glyphs.length;
        final char = _glyphs[glyphIndex];

        final tp = TextPainter(
          text: TextSpan(
            text: char,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: isHead ? 13 : 11.5,
              fontWeight: isHead ? FontWeight.w900 : FontWeight.w600,
              color: isHead
                  ? headColor.withValues(alpha: 0.55)
                  : primaryColor.withValues(alpha: 0.24 * fade),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        tp.paint(canvas, Offset(c * colWidth + 6, y));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MatrixRainPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primaryColor != primaryColor;
}

/// Діалог вибору теми (9 на сторінку + Counter Dots) та шрифту
class OsnovaThemePickerDialog extends StatefulWidget {
  final PosController controller;

  const OsnovaThemePickerDialog({super.key, required this.controller});

  static Future<void> show(
    BuildContext context,
    PosController controller,
  ) async {
    await showDialog(
      context: context,
      builder: (_) => OsnovaThemePickerDialog(controller: controller),
    );
  }

  @override
  State<OsnovaThemePickerDialog> createState() =>
      _OsnovaThemePickerDialogState();
}

class _OsnovaThemePickerDialogState extends State<OsnovaThemePickerDialog> {
  static const int _itemsPerPage = 9;
  late final PageController _pageController;
  late final List<List<OsnovaPalette>> _pages;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    final all = OsnovaTheme.palettes.values.toList();
    _pages = [];
    for (int i = 0; i < all.length; i += _itemsPerPage) {
      _pages.add(
        all.sublist(i, (i + _itemsPerPage).clamp(0, all.length)),
      );
    }

    final activeIdx =
        all.indexWhere((p) => p.id == OsnovaTheme.currentTheme);
    _currentPage = activeIdx >= 0 ? (activeIdx ~/ _itemsPerPage) : 0;
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int page) {
    if (page < 0 || page >= _pages.length) return;
    HapticFeedback.selectionClick();
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        OsnovaTheme.themeNotifier,
        OsnovaTheme.fontNotifier,
      ]),
      builder: (context, _) {
        final activeId = OsnovaTheme.currentTheme;
        final activeFont = OsnovaTheme.currentFontStyle;
        final size = MediaQuery.sizeOf(context);
        final maxDialogHeight = (size.height - 24).clamp(420.0, 690.0);

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          backgroundColor: OsnovaTheme.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(
              color: OsnovaTheme.goldBright.withValues(alpha: 0.55),
              width: 1.4,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 780,
              maxHeight: maxDialogHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Шапка діалогу
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          gradient: OsnovaTheme.goldGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.palette_rounded,
                          color: OsnovaTheme.bgDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'АТМОСФЕРА, ТЕМА ТА ШРИФТ OSNOVA',
                              style: TextStyle(
                                color: OsnovaTheme.goldBright,
                                fontWeight: FontWeight.w900,
                                fontSize: 15.5,
                                letterSpacing: 0.9,
                              ),
                            ),
                            Text(
                              'Оберіть стиль зміни або кінотему (сторінка ${_currentPage + 1} з ${_pages.length})',
                              style: TextStyle(
                                color: OsnovaTheme.sageMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(
                          Icons.close_rounded,
                          color: OsnovaTheme.sageMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Панель вибору шрифтів
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: OsnovaTheme.fonts.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (ctx, i) {
                        final fontCfg = OsnovaTheme.fonts[i];
                        final isFontSelected = fontCfg.id == activeFont;
                        return GestureDetector(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            OsnovaTheme.setFont(fontCfg.id);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              gradient: isFontSelected
                                  ? OsnovaTheme.goldGradient
                                  : null,
                              color: isFontSelected
                                  ? null
                                  : OsnovaTheme.bgDark.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isFontSelected
                                    ? OsnovaTheme.goldBright
                                    : OsnovaTheme.gold.withValues(alpha: 0.35),
                                width: isFontSelected ? 1.4 : 1.0,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.font_download_rounded,
                                  size: 14,
                                  color: isFontSelected
                                      ? OsnovaTheme.bgDark
                                      : OsnovaTheme.goldBright,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  fontCfg.title,
                                  style: TextStyle(
                                    fontFamily: fontCfg.fontFamily,
                                    color: isFontSelected
                                        ? OsnovaTheme.bgDark
                                        : OsnovaTheme.creamText,
                                    fontWeight: isFontSelected
                                        ? FontWeight.w900
                                        : FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Сітка 3×3 (9 тем на сторінку) з PageView
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _pages.length,
                      onPageChanged: (idx) {
                        setState(() => _currentPage = idx);
                      },
                      itemBuilder: (ctx, pageIndex) {
                        final pageItems = _pages[pageIndex];
                        return LayoutBuilder(
                          builder: (context, constraints) {
                            const spacing = 10.0;
                            final itemW =
                                (constraints.maxWidth - spacing * 2) / 3;
                            final itemH =
                                (constraints.maxHeight - spacing * 2) / 3;
                            final ratio = (itemW / itemH).clamp(1.25, 2.4);

                            return GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: spacing,
                                mainAxisSpacing: spacing,
                                childAspectRatio: ratio,
                              ),
                              itemCount: pageItems.length,
                              itemBuilder: (_, idx) {
                                final palette = pageItems[idx];
                                final isSelected = palette.id == activeId;
                                return _ThemeCardTile(
                                  palette: palette,
                                  isSelected: isSelected,
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    widget.controller.setTheme(palette.id);
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Нижня панель: Counter Dots + Навігація + Кнопка «Готово»
                  Row(
                    children: [
                      // Стрілка вліво
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: _currentPage > 0
                            ? () => _goToPage(_currentPage - 1)
                            : null,
                        icon: Icon(
                          Icons.chevron_left_rounded,
                          color: _currentPage > 0
                              ? OsnovaTheme.goldBright
                              : OsnovaTheme.sageMuted.withValues(alpha: 0.35),
                        ),
                      ),

                      // Counter Dots (індикатор сторінок)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(_pages.length, (index) {
                          final active = index == _currentPage;
                          return GestureDetector(
                            onTap: () => _goToPage(index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: active ? 24 : 9,
                              height: 9,
                              decoration: BoxDecoration(
                                gradient:
                                    active ? OsnovaTheme.goldGradient : null,
                                color: active
                                    ? null
                                    : OsnovaTheme.gold.withValues(alpha: 0.28),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: active
                                      ? OsnovaTheme.goldBright
                                      : Colors.transparent,
                                  width: 1,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),

                      // Стрілка вправо
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        onPressed: _currentPage < _pages.length - 1
                            ? () => _goToPage(_currentPage + 1)
                            : null,
                        icon: Icon(
                          Icons.chevron_right_rounded,
                          color: _currentPage < _pages.length - 1
                              ? OsnovaTheme.goldBright
                              : OsnovaTheme.sageMuted.withValues(alpha: 0.35),
                        ),
                      ),

                      const SizedBox(width: 8),
                      Text(
                        _currentPage == 0
                            ? 'Базові та ігрові'
                            : 'Кіно та фантастика',
                        style: TextStyle(
                          color: OsnovaTheme.sageMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const Spacer(),

                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: OsnovaTheme.goldBright,
                          foregroundColor: OsnovaTheme.bgDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 11,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          'Готово',
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ThemeCardTile extends StatelessWidget {
  final OsnovaPalette palette;
  final bool isSelected;
  final VoidCallback onTap;

  const _ThemeCardTile({
    required this.palette,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              palette.surfaceCard,
              palette.bgDark,
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected
                ? palette.goldBright
                : palette.gold.withValues(alpha: 0.38),
            width: isSelected ? 2.0 : 1.1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: palette.neonGlow.withValues(alpha: 0.25),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Декоративні матричні циферки на картці теми The Matrix
            if (palette.hasMatrixRain)
              Positioned(
                right: 6,
                top: 24,
                child: Text(
                  '0101\n1010\n0110',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 10,
                    height: 1.1,
                    fontWeight: FontWeight.w800,
                    color: palette.gold.withValues(alpha: 0.28),
                  ),
                ),
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: palette.bgDeep,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: palette.gold.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Icon(
                        palette.icon,
                        color: palette.gold,
                        size: 16,
                      ),
                    ),
                    const Spacer(),
                    _dot(palette.bgDeep),
                    const SizedBox(width: 4),
                    _dot(palette.gold),
                    const SizedBox(width: 4),
                    _dot(palette.goldBright),
                    if (isSelected) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.all(2.5),
                        decoration: BoxDecoration(
                          color: palette.goldBright,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 11,
                          color: palette.bgDark,
                        ),
                      ),
                    ],
                  ],
                ),
                const Spacer(),
                Text(
                  palette.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.creamText,
                    fontWeight: FontWeight.w800,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  palette.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: palette.gold,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(Color c) => Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: c,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.25),
            width: 0.7,
          ),
        ),
      );
}