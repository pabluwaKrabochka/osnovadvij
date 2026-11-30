import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:osnova_pos/features/pos/data/services/fortune_generator.dart';
import '../../../../core/theme/osnova_theme.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../data/datasources/pos_local_datasource.dart';
import '../../domain/entities/pos_entities.dart';
import 'osnova_toast.dart';
import 'receipt_print_template.dart';

class ReceiptPreviewDialog extends StatefulWidget {
  final List<CartItemEntity> currentCart;
  final String paymentMethod;
  final int discountCents;
  final double? discountPercent;
  final int? finalTotalCents;

  const ReceiptPreviewDialog({
    super.key,
    required this.currentCart,
    required this.paymentMethod,
    this.discountCents = 0,
    this.discountPercent,
    this.finalTotalCents,
  });

  static Future<void> show(
    BuildContext context, {
    required List<CartItemEntity> currentCart,
    required String paymentMethod,
    int discountCents = 0,
    double? discountPercent,
    int? finalTotalCents,
  }) {
    return showDialog(
      context: context,
      builder: (_) => ReceiptPreviewDialog(
        currentCart: currentCart,
        paymentMethod: paymentMethod,
        discountCents: discountCents,
        discountPercent: discountPercent,
        finalTotalCents: finalTotalCents,
      ),
    );
  }

  @override
  State<ReceiptPreviewDialog> createState() => _ReceiptPreviewDialogState();
}

class _ReceiptPreviewDialogState extends State<ReceiptPreviewDialog> {
  bool _fortuneEnabled = true;
  bool _preview80mm = true;
  String _currentFortune = '';
  List _customFortunes = [];

  final GlobalKey _fortuneInputRowKey = GlobalKey();
  final _customFortuneCtrl = TextEditingController();
  final _customFortuneFocusNode = FocusNode();
  final _receiptScrollCtrl = ScrollController();
  final _fortunesScrollCtrl = ScrollController();

  void _unfocusAll() {
    if (_customFortuneFocusNode.hasFocus) {
      _customFortuneFocusNode.unfocus();
    }
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    _customFortuneCtrl.dispose();
    _customFortuneFocusNode.dispose();
    _receiptScrollCtrl.dispose();
    _fortunesScrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    final enabled = await PosLocalDataSource.instance.isFortuneEnabled();
    final customs = await PosLocalDataSource.instance.getCustomFortunes();
    final customTexts = customs.map((e) => e['text'] as String).toList();
    if (!mounted) return;
    setState(() {
      _fortuneEnabled = enabled;
      _customFortunes = customs;
      _currentFortune =
          FortuneGenerator.generate(customFortunes: customTexts);
    });
  }

  void _regenerateFortune() {
    _unfocusAll();
    final customTexts =
        _customFortunes.map((e) => e['text'] as String).toList();
    setState(() {
      _currentFortune =
          FortuneGenerator.generate(customFortunes: customTexts);
    });
  }

  Future<void> _toggleFortune(bool value) async {
    _unfocusAll();
    await PosLocalDataSource.instance.setFortuneEnabled(value);
    setState(() => _fortuneEnabled = value);
  }

  Future<void> _addCustomFortune() async {
    _unfocusAll();
    final text = _customFortuneCtrl.text.trim();
    if (text.isEmpty) return;
    await PosLocalDataSource.instance.addCustomFortune(text);
    _customFortuneCtrl.clear();
    final customs = await PosLocalDataSource.instance.getCustomFortunes();
    if (!mounted) return;
    setState(() {
      _customFortunes = customs;
      _currentFortune = text;
    });
    OsnovaToast.success(context, 'Передбачення додано до бази закладу');
  }

  String _formatPercent(double value) =>
      value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardBottom = media.viewInsets.bottom;
    final availableHeight =
        (media.size.height - keyboardBottom - 24).clamp(260.0, 660.0);

    final hasRealCart = widget.currentCart.isNotEmpty;
    final previewItems = hasRealCart
        ? widget.currentCart
            .map(
              (e) => ReceiptPrintItem(
                name: e.product.name,
                qty: e.qty,
                unitPriceText: MoneyFormatter.format(e.product.price),
                totalPriceText: MoneyFormatter.format(e.totalPrice),
              ),
            )
            .toList()
        : [
            ReceiptPrintItem(
              name: 'Капучіно (L)',
              qty: 1,
              unitPriceText: MoneyFormatter.format(6000),
              totalPriceText: MoneyFormatter.format(6000),
            ),
            ReceiptPrintItem(
              name: 'Спартак',
              qty: 1,
              unitPriceText: MoneyFormatter.format(10000),
              totalPriceText: MoneyFormatter.format(10000),
            ),
          ];

    final rawSubtotal = hasRealCart
        ? widget.currentCart.fold<int>(0, (s, e) => s + e.totalPrice)
        : 16000;

    int effectiveDiscount = 0;
    if (hasRealCart) {
      if (widget.discountCents > 0) {
        effectiveDiscount = widget.discountCents.clamp(0, rawSubtotal);
      } else if ((widget.discountPercent ?? 0) > 0) {
        effectiveDiscount =
            (rawSubtotal * widget.discountPercent! / 100).round().clamp(
                  0,
                  rawSubtotal,
                );
      } else if (widget.finalTotalCents != null &&
          widget.finalTotalCents! < rawSubtotal) {
        effectiveDiscount =
            (rawSubtotal - widget.finalTotalCents!).clamp(0, rawSubtotal);
      }
    }

    final finalTotal = hasRealCart
        ? (widget.finalTotalCents ?? (rawSubtotal - effectiveDiscount))
            .clamp(0, rawSubtotal)
        : rawSubtotal;

    final hasDiscount = effectiveDiscount > 0;
    final discountLabel =
        (widget.discountPercent != null && widget.discountPercent! > 0)
            ? 'Знижка ${_formatPercent(widget.discountPercent!)}%:'
            : 'Знижка (${MoneyFormatter.format(effectiveDiscount)}):';

    final payLabel = switch (widget.paymentMethod) {
      'card' => 'Картка (Термінал)',
      'oplata24' => 'Оплата24 (ПриватБанк)',
      _ => 'Готівка',
    };

    final now = DateTime.now();
    final sampleCode =
        '763-${DateFormat('ddMMyy-HHmm').format(now)}-001-7630';

    final previewData = ReceiptPrintData(
      documentTitle: 'ТОВАРНИЙ ЧЕК',
      receiptCode: sampleCode,
      shiftReceiptLabel: 'Чек за зміну: №1',
      dateTimeText: DateFormat('dd.MM.yyyy HH:mm').format(now),
      items: previewItems,
      summaryRows: [
        if (hasDiscount) ...[
          ReceiptSummaryRow(
            label: 'Сума без знижки:',
            value: MoneyFormatter.format(rawSubtotal),
          ),
          ReceiptSummaryRow(
            label: discountLabel,
            value: '-${MoneyFormatter.format(effectiveDiscount)}',
            isBold: true,
          ),
        ],
      ],
      grandTotalLabel: 'ДО СПЛАТИ:',
      grandTotalValue: MoneyFormatter.format(finalTotal),
      paymentMethodText: payLabel,
      fortuneText: (_fortuneEnabled && _currentFortune.isNotEmpty)
          ? _currentFortune
          : null,
      footerNote: 'Дякуємо, що завітали в OSNOVA!',
      showSocials: true,
    );

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: keyboardBottom),
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: MediaQuery.removeViewInsets(
        removeBottom: true,
        context: context,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: _unfocusAll,
          child: Dialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            backgroundColor: OsnovaTheme.surfaceCard,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(
                color: OsnovaTheme.gold.withValues(alpha: 0.48),
                width: 1.2,
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 880,
                maxHeight: availableHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ЛІВА ПАНЕЛЬ: Точна копія термочека, що йде на Xprinter
                    Expanded(
                      flex: 48,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1914),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: OsnovaTheme.gold.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.receipt_long_rounded,
                                      size: 16,
                                      color: OsnovaTheme.goldBright,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      hasRealCart
                                          ? 'ПОТОЧНИЙ ЧЕК (1:1)'
                                          : 'ЗРАЗОК ЧЕКА (1:1)',
                                      style: TextStyle(
                                        color: OsnovaTheme.goldBright,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                        letterSpacing: 0.9,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: OsnovaTheme.surfaceCard,
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(
                                      color: OsnovaTheme.gold
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _widthPill(
                                        label: '80 мм',
                                        active: _preview80mm,
                                        onTap: () {
                                          _unfocusAll();
                                          setState(() => _preview80mm = true);
                                        },
                                      ),
                                      _widthPill(
                                        label: '58 мм',
                                        active: !_preview80mm,
                                        onTap: () {
                                          _unfocusAll();
                                          setState(() => _preview80mm = false);
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Expanded(
                              child: RawScrollbar(
                                controller: _receiptScrollCtrl,
                                thumbVisibility: true,
                                trackVisibility: true,
                                interactive: true,
                                thickness: 5,
                                radius: const Radius.circular(8),
                                thumbColor:
                                    OsnovaTheme.gold.withValues(alpha: 0.72),
                                trackColor:
                                    OsnovaTheme.bgDeep.withValues(alpha: 0.5),
                                child: Center(
                                  child: SingleChildScrollView(
                                    controller: _receiptScrollCtrl,
                                    padding: const EdgeInsets.only(right: 8),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black
                                                .withValues(alpha: 0.55),
                                            blurRadius: 18,
                                            offset: const Offset(0, 6),
                                          ),
                                        ],
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: ReceiptPaperContent(
                                        data: previewData,
                                        is80mm: _preview80mm,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 18),

                    // ПРАВА ПАНЕЛЬ: Генератор передбачень та налаштування
                    Expanded(
                      flex: 52,
                      child: LayoutBuilder(
                        builder: (context, rightConstraints) {
                          final isCompactHeight =
                              rightConstraints.maxHeight < 410;

                          final rightWidgets = <Widget>[
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(9),
                                  decoration: BoxDecoration(
                                    gradient: OsnovaTheme.goldGradient,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    Icons.auto_awesome_rounded,
                                    color: OsnovaTheme.bgDark,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ПЕРЕДБАЧЕННЯ НА ЧЕКУ',
                                        style: TextStyle(
                                          color: OsnovaTheme.goldBright,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 16,
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                      Text(
                                        'Атмосферні побажання для гостей OSNOVA',
                                        style: TextStyle(
                                          color: OsnovaTheme.sageMuted,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () {
                                    _unfocusAll();
                                    Navigator.pop(context);
                                  },
                                  icon: Icon(
                                    Icons.close_rounded,
                                    color: OsnovaTheme.sageMuted,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            Material(
                              color: const Color(0xFF11261F),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color:
                                      OsnovaTheme.gold.withValues(alpha: 0.3),
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                child: SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    'Друкувати передбачення на чеку',
                                    style: TextStyle(
                                      color: OsnovaTheme.creamText,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Кожен гість отримає рандомне побажання внизу чека',
                                    style: TextStyle(
                                      color: OsnovaTheme.sageMuted,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                  value: _fortuneEnabled,
                                  activeThumbColor: OsnovaTheme.bgDark,
                                  activeTrackColor: OsnovaTheme.gold,
                                  onChanged: _toggleFortune,
                                ),
                              ),
                            ),

                            const SizedBox(height: 10),

                            Container(
                              decoration: BoxDecoration(
                                gradient: _fortuneEnabled
                                    ? OsnovaTheme.goldGradient
                                    : null,
                                color: _fortuneEnabled
                                    ? null
                                    : OsnovaTheme.surfaceElevated,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(14),
                                  onTap: _fortuneEnabled
                                      ? _regenerateFortune
                                      : null,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 13,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.casino_rounded,
                                          size: 20,
                                          color: _fortuneEnabled
                                              ? OsnovaTheme.bgDark
                                              : OsnovaTheme.sageMuted,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Згенерувати інше передбачення',
                                          style: TextStyle(
                                            color: _fortuneEnabled
                                                ? OsnovaTheme.bgDark
                                                : OsnovaTheme.sageMuted,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ВЛАСНІ ПЕРЕДБАЧЕННЯ ЗАКЛАДУ:',
                                  style: TextStyle(
                                    color: OsnovaTheme.goldBright,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.7,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A1914),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${_customFortunes.length}',
                                    style: TextStyle(
                                      color: OsnovaTheme.goldBright,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              key: _fortuneInputRowKey,
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _customFortuneCtrl,
                                    focusNode: _customFortuneFocusNode,
                                    autofocus: false,
                                    scrollPadding:
                                        const EdgeInsets.only(bottom: 100),
                                    onSubmitted: (_) => _addCustomFortune(),
                                    style: TextStyle(
                                      color: OsnovaTheme.creamText,
                                      fontSize: 13,
                                    ),
                                    decoration: InputDecoration(
                                      hintText:
                                          'Напр.: Знижка 10% на наступну гру...',
                                      hintStyle: TextStyle(
                                        color: OsnovaTheme.sageMuted
                                            .withValues(alpha: 0.6),
                                        fontSize: 12.5,
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFF0A1914),
                                      isDense: true,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: OsnovaTheme.gold
                                              .withValues(alpha: 0.28),
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: OsnovaTheme.gold
                                              .withValues(alpha: 0.28),
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                          color: OsnovaTheme.goldBright,
                                          width: 1.4,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: OsnovaTheme.gold,
                                    foregroundColor: OsnovaTheme.bgDark,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  onPressed: _addCustomFortune,
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text(
                                    'Додати',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w900),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                          ];

                          final fortunesBox = Container(
                            height: isCompactHeight ? 120 : null,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A1914),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: OsnovaTheme.gold.withValues(alpha: 0.2),
                              ),
                            ),
                            child: _customFortunes.isEmpty
                                ? Center(
                                    child: Text(
                                      'Працює вбудований генератор (24+ передбачення та конструктор фраз)',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: OsnovaTheme.sageMuted,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  )
                                : RawScrollbar(
                                    controller: _fortunesScrollCtrl,
                                    thumbVisibility: true,
                                    trackVisibility: true,
                                    interactive: true,
                                    thickness: 5,
                                    radius: const Radius.circular(8),
                                    thumbColor: OsnovaTheme.gold
                                        .withValues(alpha: 0.72),
                                    trackColor: OsnovaTheme.bgDeep
                                        .withValues(alpha: 0.5),
                                    child: ListView.separated(
                                      controller: _fortunesScrollCtrl,
                                      keyboardDismissBehavior:
                                          ScrollViewKeyboardDismissBehavior
                                              .onDrag,
                                      padding: const EdgeInsets.only(right: 8),
                                      itemCount: _customFortunes.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: 6),
                                      itemBuilder: (context, index) {
                                        final item = _customFortunes[index];
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF11261F),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.star_rounded,
                                                size: 15,
                                                color: OsnovaTheme.goldBright,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  item['text'] as String,
                                                  style: TextStyle(
                                                    color:
                                                        OsnovaTheme.creamText,
                                                    fontSize: 12.5,
                                                  ),
                                                ),
                                              ),
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                icon: const Icon(
                                                  Icons.delete_outline_rounded,
                                                  color: Colors.redAccent,
                                                  size: 18,
                                                ),
                                                onPressed: () async {
                                                  _unfocusAll();
                                                  await PosLocalDataSource
                                                      .instance
                                                      .deleteCustomFortune(
                                                    item['id'] as int,
                                                  );
                                                  await _initData();
                                                },
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                          );

                          if (isCompactHeight) {
                            return SingleChildScrollView(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  ...rightWidgets,
                                  fortunesBox,
                                ],
                              ),
                            );
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...rightWidgets,
                              Expanded(child: fortunesBox),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _widthPill({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: active ? OsnovaTheme.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? OsnovaTheme.bgDark : OsnovaTheme.creamText,
            fontWeight: FontWeight.w900,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}