import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/osnova_theme.dart';
import '../../../../core/utils/money_formatter.dart';
import '../../data/services/fortune_generator.dart';
import '../../domain/entities/pos_entities.dart';
import '../controllers/pos_controller.dart';

class CartPanel extends StatefulWidget {
  final PosController controller;
  final VoidCallback onCheckout;

  const CartPanel({
    super.key,
    required this.controller,
    required this.onCheckout,
  });

  @override
  State<CartPanel> createState() => _CartPanelState();
}

class _CartPanelState extends State<CartPanel> {
  static const int maxFortuneLength = 120;
  static const List<int> _presetDiscounts = [5, 8, 10];

  final GlobalKey _bottomCardKey = GlobalKey();
  late final TextEditingController _fortuneCtrl;
  late final FocusNode _fortuneFocusNode;
  late final ScrollController _cartScrollCtrl;
  late final ScrollController _compactScrollCtrl;

  @override
  void initState() {
    super.initState();
    _fortuneCtrl = TextEditingController(
      text: widget.controller.customFortuneText,
    );
    _fortuneFocusNode = FocusNode();
    _cartScrollCtrl = ScrollController();
    _compactScrollCtrl = ScrollController();
    widget.controller.addListener(_syncFortuneFromController);
  }

  void _syncFortuneFromController() {
    if (!mounted) return;
    final externalText = widget.controller.customFortuneText;
    if (_fortuneCtrl.text != externalText) {
      _fortuneCtrl.value = TextEditingValue(
        text: externalText,
        selection: TextSelection.collapsed(offset: externalText.length),
      );
      if (externalText.isEmpty && _fortuneFocusNode.hasFocus) {
        _fortuneFocusNode.unfocus();
      }
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant CartPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_syncFortuneFromController);
      widget.controller.addListener(_syncFortuneFromController);
      _syncFortuneFromController();
    }
  }

  @override
  void deactivate() {
    if (_fortuneFocusNode.hasFocus) {
      _fortuneFocusNode.unfocus();
    }
    super.deactivate();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncFortuneFromController);
    _fortuneCtrl.dispose();
    _fortuneFocusNode.dispose();
    _cartScrollCtrl.dispose();
    _compactScrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _showManualDiscountDialog() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final ctrl = widget.controller;
    if (ctrl.cart.isEmpty) return;

    await showDialog(
      context: context,
      builder: (ctx) => _ManualDiscountDialog(controller: ctrl),
    );
    if (mounted) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final isCartEmpty = controller.cart.isEmpty;
    final subtotalFormatted = MoneyFormatter.format(controller.cartSubtotal);
    final discountFormatted = MoneyFormatter.format(controller.discountAmount);
    final totalFormatted = MoneyFormatter.format(controller.cartTotal);
    final isOplata24 = controller.paymentMethod == 'oplata24';
    final isNeon = OsnovaTheme.isNeon;
    final isCyberpunk = OsnovaTheme.isCyberpunk;
    final isCustomDiscountActive = controller.fixedDiscountCents > 0 ||
        (controller.discountPercent > 0 &&
            !_presetDiscounts.contains(controller.discountPercent));

    final checkoutShape = OsnovaTheme.adaptiveShape(
      radius: 14,
      bevel: 10,
    );

    final headerWidget = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 10, 6),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    'ПОТОЧНЕ ЗАМОВЛЕННЯ',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: OsnovaTheme.goldBright,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      letterSpacing: 1.1,
                    ),
                  ),
                ),
                if (isCyberpunk) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: ShapeDecoration(
                      shape: OsnovaTheme.adaptiveShape(
                        radius: 4,
                        bevel: 3,
                        side: BorderSide(
                          color: OsnovaTheme.neonGlow.withValues(alpha: 0.5),
                        ),
                      ),
                      color: OsnovaTheme.bgDeep,
                    ),
                    child: Text(
                      'HUD',
                      style: TextStyle(
                        color: OsnovaTheme.neonGlow,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!isCartEmpty)
            IconButton(
              tooltip: 'Очистити замовлення',
              visualDensity: VisualDensity.compact,
              onPressed: () {
                HapticFeedback.lightImpact();
                controller.clearCart();
              },
              icon: Icon(
                Icons.delete_sweep_outlined,
                color: OsnovaTheme.sageMuted,
                size: 20,
              ),
            ),
        ],
      ),
    );

    final dividerWidget = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              color: OsnovaTheme.gold.withValues(alpha: 0.25),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Icon(
              isNeon ? Icons.bolt_rounded : Icons.eco_outlined,
              size: 15,
              color: OsnovaTheme.gold.withValues(alpha: 0.85),
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              color: OsnovaTheme.gold.withValues(alpha: 0.25),
            ),
          ),
        ],
      ),
    );

    final cartListWidget = isCartEmpty
        ? LayoutBuilder(
            builder: (context, emptyConstraints) {
              final isTight = emptyConstraints.maxHeight < 145;
              return Center(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: isTight ? 6 : 20,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isTight) ...[
                        Container(
                          width: 58,
                          height: 58,
                          decoration: ShapeDecoration(
                            shape: OsnovaTheme.adaptiveShape(
                              radius: 29,
                              bevel: 14,
                              side: BorderSide(
                                color:
                                    OsnovaTheme.gold.withValues(alpha: 0.28),
                              ),
                            ),
                            color:
                                OsnovaTheme.surfaceCard.withValues(alpha: 0.8),
                          ),
                          child: Icon(
                            Icons.receipt_long_outlined,
                            size: 28,
                            color: OsnovaTheme.gold.withValues(alpha: 0.72),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Text(
                        'Оберіть позиції з меню OSNOVA',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: OsnovaTheme.sageMuted,
                          fontSize: isTight ? 12.5 : 13.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          )
        : RawScrollbar(
            controller: _cartScrollCtrl,
            thumbVisibility: true,
            trackVisibility: true,
            interactive: true,
            thickness: 5.5,
            radius: const Radius.circular(8),
            padding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 3,
            ),
            thumbColor: OsnovaTheme.gold.withValues(alpha: 0.82),
            trackColor: OsnovaTheme.bgDeep.withValues(alpha: 0.65),
            trackBorderColor: OsnovaTheme.gold.withValues(alpha: 0.25),
            child: ListView.separated(
              controller: _cartScrollCtrl,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(12, 10, 15, 10),
              itemCount: controller.cart.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = controller.cart[index];
                return _CartItemTile(
                  item: item,
                  onDecrement: () {
                    HapticFeedback.selectionClick();
                    controller.decrementCartItem(index);
                  },
                  onIncrement: () {
                    HapticFeedback.selectionClick();
                    controller.addToCart(item.product);
                  },
                );
              },
            ),
          );

    final bottomCheckoutCard = Container(
      key: _bottomCardKey,
      margin: const EdgeInsets.all(10),
      padding: const EdgeInsets.all(10),
      decoration: ShapeDecoration(
        shape: OsnovaTheme.adaptiveShape(
          radius: 16,
          bevel: 10,
          side: BorderSide(
            color: OsnovaTheme.gold.withValues(alpha: 0.32),
          ),
        ),
        color: OsnovaTheme.surfaceCard.withValues(alpha: 0.92),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Панель вибору знижки (5%, 8%, 10% або вручну)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            decoration: ShapeDecoration(
              shape: OsnovaTheme.adaptiveShape(
                radius: 11,
                bevel: 6,
                side: BorderSide(
                  color: controller.hasDiscount
                      ? OsnovaTheme.goldBright.withValues(alpha: 0.55)
                      : OsnovaTheme.gold.withValues(alpha: 0.2),
                ),
              ),
              color: OsnovaTheme.bgDark.withValues(alpha: 0.72),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.percent_rounded,
                  size: 15,
                  color: controller.hasDiscount
                      ? OsnovaTheme.goldBright
                      : OsnovaTheme.sageMuted,
                ),
                const SizedBox(width: 5),
                Text(
                  'Знижка:',
                  style: TextStyle(
                    color: OsnovaTheme.sageMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                ..._presetDiscounts.map((pct) {
                  final isSelected = controller.fixedDiscountCents == 0 &&
                      controller.discountPercent == pct;
                  return Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: isCartEmpty
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              if (isSelected) {
                                controller.clearDiscount();
                              } else {
                                controller.setDiscountPercent(pct);
                              }
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient:
                              isSelected ? OsnovaTheme.goldGradient : null,
                          color: isSelected ? null : OsnovaTheme.bgDeep,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isSelected
                                ? OsnovaTheme.goldBright
                                : OsnovaTheme.gold.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Text(
                          '$pct%',
                          style: TextStyle(
                            color: isCartEmpty
                                ? OsnovaTheme.sageMuted.withValues(alpha: 0.45)
                                : isSelected
                                    ? OsnovaTheme.bgDark
                                    : OsnovaTheme.creamText,
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: isCartEmpty ? null : _showManualDiscountDialog,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: isCustomDiscountActive
                            ? OsnovaTheme.goldGradient
                            : null,
                        color:
                            isCustomDiscountActive ? null : OsnovaTheme.bgDeep,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isCustomDiscountActive
                              ? OsnovaTheme.goldBright
                              : OsnovaTheme.gold.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Text(
                        isCustomDiscountActive
                            ? (controller.discountPercent > 0
                                ? '${controller.discountPercent}%'
                                : '-${MoneyFormatter.formatShort(controller.discountAmount)}')
                            : 'Вручну',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isCartEmpty
                              ? OsnovaTheme.sageMuted.withValues(alpha: 0.45)
                              : isCustomDiscountActive
                                  ? OsnovaTheme.bgDark
                                  : OsnovaTheme.goldBright,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
                if (controller.hasDiscount) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.clearDiscount();
                    },
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: Colors.redAccent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 7),

          Container(
            padding: const EdgeInsets.all(3),
            decoration: ShapeDecoration(
              shape: OsnovaTheme.adaptiveShape(
                radius: 12,
                bevel: 7,
                side: BorderSide(
                  color: OsnovaTheme.gold.withValues(alpha: 0.28),
                ),
              ),
              color: OsnovaTheme.bgDark.withValues(alpha: 0.85),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _PaymentMethodOption(
                    label: 'Картка',
                    icon: Icons.credit_card_rounded,
                    isSelected: controller.paymentMethod == 'card',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.setPaymentMethod('card');
                    },
                  ),
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: _PaymentMethodOption(
                    label: 'Оплата24',
                    icon: Icons.contactless_rounded,
                    isSelected: isOplata24,
                    accentColor: OsnovaTheme.liveGreen,
                    showStatusDot: true,
                    isDotActive: controller.isOplata24Configured,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.setPaymentMethod('oplata24');
                    },
                  ),
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: _PaymentMethodOption(
                    label: 'Готівка',
                    icon: Icons.payments_outlined,
                    isSelected: controller.paymentMethod == 'cash',
                    onTap: () {
                      HapticFeedback.selectionClick();
                      controller.setPaymentMethod('cash');
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            decoration: ShapeDecoration(
              shape: OsnovaTheme.adaptiveShape(
                radius: 12,
                bevel: 7,
                side: BorderSide(
                  color: OsnovaTheme.gold.withValues(alpha: 0.18),
                ),
              ),
              color: OsnovaTheme.bgDark.withValues(alpha: 0.55),
            ),
            child: Row(
              children: [
                Icon(
                  controller.isPrinterConnected
                      ? Icons.print_rounded
                      : Icons.print_disabled_outlined,
                  size: 18,
                  color: controller.isPrinterConnected
                      ? OsnovaTheme.gold
                      : OsnovaTheme.sageMuted.withValues(alpha: 0.6),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Друкувати паперовий чек',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: controller.isPrinterConnected
                              ? OsnovaTheme.creamText
                              : OsnovaTheme.sageMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        controller.isPrinterConnected
                            ? 'Xprinter (${controller.connectedPrinterIp})'
                            : 'Доступно після підключення Xprinter',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: OsnovaTheme.sageMuted.withValues(alpha: 0.65),
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: controller.canPrintReceipt,
                  activeThumbColor: OsnovaTheme.bgDark,
                  activeTrackColor: OsnovaTheme.gold,
                  onChanged: controller.isPrinterConnected
                      ? (val) => controller.setPrintReceipt(val)
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 7),

          // Блок введення персонального «Щасливого побажання» на чек
          Container(
            padding: const EdgeInsets.fromLTRB(10, 6, 8, 6),
            decoration: ShapeDecoration(
              shape: OsnovaTheme.adaptiveShape(
                radius: 12,
                bevel: 7,
                side: BorderSide(
                  color: _fortuneCtrl.text.trim().isNotEmpty
                      ? OsnovaTheme.goldBright.withValues(alpha: 0.55)
                      : OsnovaTheme.gold.withValues(alpha: 0.2),
                ),
              ),
              color: OsnovaTheme.bgDark.withValues(alpha: 0.62),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 13.5,
                      color: OsnovaTheme.goldBright,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Щасливе побажання на чек',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: OsnovaTheme.goldBright,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      '${_fortuneCtrl.text.length}/$maxFortuneLength',
                      style: TextStyle(
                        color: _fortuneCtrl.text.length >= maxFortuneLength
                            ? Colors.orangeAccent
                            : OsnovaTheme.sageMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        fontFeatures: OsnovaTheme.tabularFigures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _fortuneCtrl,
                        focusNode: _fortuneFocusNode,
                        autofocus: false,
                        maxLength: maxFortuneLength,
                        maxLines: 2,
                        minLines: 1,
                        scrollPadding: const EdgeInsets.only(bottom: 90),
                        onChanged: (val) {
                          controller.setCustomFortuneText(val);
                          setState(() {});
                        },
                        style: TextStyle(
                          color: OsnovaTheme.creamText,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          isDense: true,
                          filled: true,
                          fillColor: OsnovaTheme.bgDeep,
                          hintText: 'Авто: випадкове (або впишіть своє...)',
                          hintStyle: TextStyle(
                            color: OsnovaTheme.sageMuted.withValues(alpha: 0.55),
                            fontSize: 11.5,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: OsnovaTheme.gold.withValues(alpha: 0.25),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: OsnovaTheme.gold.withValues(alpha: 0.25),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: OsnovaTheme.goldBright,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Підставити випадкове побажання',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 30,
                        minHeight: 30,
                      ),
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.casino_outlined,
                        size: 18,
                        color: OsnovaTheme.goldBright,
                      ),
                      onPressed: () {
                        HapticFeedback.selectionClick();
                        final generated = FortuneGenerator.generate();
                        final trimmed = generated.length > maxFortuneLength
                            ? generated.substring(0, maxFortuneLength)
                            : generated;
                        _fortuneCtrl.text = trimmed;
                        controller.setCustomFortuneText(trimmed);
                        setState(() {});
                      },
                    ),
                    if (_fortuneCtrl.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Очистити (повернути авто)',
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 28,
                          minHeight: 30,
                        ),
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 17,
                          color: Colors.redAccent,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          _fortuneCtrl.clear();
                          controller.setCustomFortuneText('');
                          _fortuneFocusNode.unfocus();
                          setState(() {});
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),

          if (!isCartEmpty && controller.hasDiscount) ...[
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Без знижки: $subtotalFormatted',
                    style: TextStyle(
                      color: OsnovaTheme.sageMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  Text(
                    '${controller.discountLabel}: -$discountFormatted',
                    style: TextStyle(
                      color: OsnovaTheme.liveGreen,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 8),
          DecoratedBox(
            decoration: ShapeDecoration(
              shape: checkoutShape,
              gradient: isCartEmpty
                  ? null
                  : isOplata24
                      ? const LinearGradient(
                          colors: [
                            Color(0xFF4ADE80),
                            Color(0xFF22C55E),
                          ],
                        )
                      : OsnovaTheme.goldGradient,
              color: isCartEmpty
                  ? OsnovaTheme.surfaceElevated.withValues(alpha: 0.55)
                  : null,
              shadows: isCartEmpty
                  ? null
                  : [
                      BoxShadow(
                        color: (isOplata24
                                ? OsnovaTheme.liveGreen
                                : OsnovaTheme.gold)
                            .withValues(alpha: isNeon ? 0.42 : 0.26),
                        blurRadius: isNeon ? 14 : 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: checkoutShape,
                onTap: isCartEmpty
                    ? null
                    : () {
                        HapticFeedback.mediumImpact();
                        _fortuneFocusNode.unfocus();
                        widget.onCheckout();
                      },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 14,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!isCartEmpty && isOplata24) ...[
                        Icon(
                          Icons.contactless_rounded,
                          color: OsnovaTheme.bgDark,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          !isCartEmpty && isOplata24
                              ? 'ОПЛАТА24 • $totalFormatted'
                              : 'ОПЛАТИТИ $totalFormatted',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isCartEmpty
                                ? OsnovaTheme.sageMuted.withValues(alpha: 0.55)
                                : OsnovaTheme.bgDark,
                            fontWeight: FontWeight.w900,
                            fontSize: 15.5,
                            letterSpacing: 0.6,
                            fontFeatures: OsnovaTheme.tabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.fromLTRB(4, 8, 12, 12),
      decoration: ShapeDecoration(
        shape: OsnovaTheme.adaptiveShape(
          radius: 18,
          bevel: 12,
          side: BorderSide(
            color: (isNeon ? OsnovaTheme.neonGlow : OsnovaTheme.gold)
                .withValues(alpha: isNeon ? 0.55 : 0.32),
            width: isNeon ? 1.3 : 1.1,
          ),
        ),
        color: OsnovaTheme.bgDark.withValues(alpha: 0.86),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isKeyboardCompact = constraints.maxHeight < 540;

          if (isKeyboardCompact) {
            return SingleChildScrollView(
              controller: _compactScrollCtrl,
              physics: const ClampingScrollPhysics(),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  headerWidget,
                  dividerWidget,
                  if (!isCartEmpty)
                    SizedBox(
                      height: 96,
                      child: cartListWidget,
                    ),
                  bottomCheckoutCard,
                ],
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              headerWidget,
              dividerWidget,
              Expanded(child: cartListWidget),
              bottomCheckoutCard,
            ],
          );
        },
      ),
    );
  }
}

class _ManualDiscountDialog extends StatefulWidget {
  final PosController controller;

  const _ManualDiscountDialog({required this.controller});

  @override
  State<_ManualDiscountDialog> createState() => _ManualDiscountDialogState();
}

class _ManualDiscountDialogState extends State<_ManualDiscountDialog> {
  late bool _isPercentMode;
  late final TextEditingController _valueCtrl;

  @override
  void initState() {
    super.initState();
    final ctrl = widget.controller;
    _isPercentMode = ctrl.fixedDiscountCents <= 0;
    _valueCtrl = TextEditingController(
      text: _isPercentMode
          ? (ctrl.discountPercent > 0 ? '${ctrl.discountPercent}' : '')
          : (ctrl.fixedDiscountCents > 0
              ? (ctrl.fixedDiscountCents / 100).toStringAsFixed(0)
              : ''),
    );
  }

  @override
  void dispose() {
    _valueCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final media = MediaQuery.of(context);
    final keyboardBottom = media.viewInsets.bottom;
    final maxDialogHeight =
        (media.size.height - keyboardBottom - 24).clamp(240.0, 520.0);

    final subtotal = ctrl.cartSubtotal;
    final parsedPercent = int.tryParse(_valueCtrl.text.trim()) ?? 0;
    final parsedCents = MoneyFormatter.parseToKopecks(_valueCtrl.text);

    final previewDiscount = _isPercentMode
        ? ((subtotal * parsedPercent.clamp(0, 100)) / 100)
            .round()
            .clamp(0, subtotal)
        : parsedCents.clamp(0, subtotal);
    final previewFinal = (subtotal - previewDiscount).clamp(0, subtotal);

    return AnimatedPadding(
      padding: EdgeInsets.only(bottom: keyboardBottom),
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: MediaQuery.removeViewInsets(
        removeBottom: true,
        context: context,
        child: Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          backgroundColor: OsnovaTheme.surfaceCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: OsnovaTheme.gold.withValues(alpha: 0.5),
              width: 1.2,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 420,
              maxHeight: maxDialogHeight,
            ),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          gradient: OsnovaTheme.goldGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.percent_rounded,
                          color: OsnovaTheme.bgDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'ЗНИЖКА НА ЧЕК',
                              style: TextStyle(
                                color: OsnovaTheme.goldBright,
                                fontWeight: FontWeight.w900,
                                fontSize: 15.5,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Text(
                              'Оберіть відсоток або введіть суму вручну',
                              style: TextStyle(
                                color: OsnovaTheme.sageMuted,
                                fontSize: 11.5,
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
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1914),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: OsnovaTheme.gold.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _isPercentMode = true;
                              _valueCtrl.clear();
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                gradient: _isPercentMode
                                    ? OsnovaTheme.goldGradient
                                    : null,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                'Відсоток (%)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: _isPercentMode
                                      ? OsnovaTheme.bgDark
                                      : OsnovaTheme.creamText,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() {
                              _isPercentMode = false;
                              _valueCtrl.clear();
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                gradient: !_isPercentMode
                                    ? OsnovaTheme.goldGradient
                                    : null,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                'Сума (грн)',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: !_isPercentMode
                                      ? OsnovaTheme.bgDark
                                      : OsnovaTheme.creamText,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _valueCtrl,
                    autofocus: true,
                    scrollPadding: const EdgeInsets.only(bottom: 100),
                    onChanged: (_) => setState(() {}),
                    keyboardType: TextInputType.numberWithOptions(
                      decimal: !_isPercentMode,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        _isPercentMode
                            ? RegExp(r'[0-9]')
                            : RegExp(r'[0-9.,]'),
                      ),
                    ],
                    style: TextStyle(
                      color: OsnovaTheme.goldBright,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: InputDecoration(
                      labelText: _isPercentMode
                          ? 'Розмір знижки (%)'
                          : 'Сума знижки (грн)',
                      hintText: _isPercentMode ? 'Напр. 15' : 'Напр. 25',
                      suffixText: _isPercentMode ? '%' : 'грн',
                      labelStyle: TextStyle(
                        color: OsnovaTheme.sageMuted,
                        fontSize: 12.5,
                      ),
                      suffixStyle: TextStyle(
                        color: OsnovaTheme.goldBright,
                        fontWeight: FontWeight.w900,
                      ),
                      filled: true,
                      fillColor: const Color(0xFF0A1914),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: (_isPercentMode
                            ? [5, 8, 10, 15, 20, 50]
                            : [10, 20, 30, 50, 100])
                        .map((val) {
                      return ActionChip(
                        backgroundColor: const Color(0xFF11261F),
                        side: BorderSide(
                          color: OsnovaTheme.gold.withValues(alpha: 0.35),
                        ),
                        label: Text(
                          _isPercentMode ? '$val%' : '$val грн',
                          style: TextStyle(
                            color: OsnovaTheme.goldBright,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                        onPressed: () {
                          setState(() {
                            _valueCtrl.text = val.toString();
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1914),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: OsnovaTheme.gold.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'До сплати зі знижкою:',
                          style: TextStyle(
                            color: OsnovaTheme.sageMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          MoneyFormatter.format(previewFinal),
                          style: TextStyle(
                            color: OsnovaTheme.liveGreen,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      if (ctrl.hasDiscount)
                        TextButton(
                          onPressed: () {
                            ctrl.clearDiscount();
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Скинути',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      const Spacer(),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          'Скасувати',
                          style: TextStyle(color: OsnovaTheme.sageMuted),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: OsnovaTheme.gold,
                          foregroundColor: OsnovaTheme.bgDark,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          if (_isPercentMode) {
                            final pct =
                                int.tryParse(_valueCtrl.text.trim()) ?? 0;
                            ctrl.setDiscountPercent(pct);
                          } else {
                            final cents =
                                MoneyFormatter.parseToKopecks(_valueCtrl.text);
                            ctrl.setFixedDiscount(cents);
                          }
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text(
                          'Застосувати',
                          style: TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentMethodOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color? accentColor;
  final bool showStatusDot;
  final bool isDotActive;
  final VoidCallback onTap;

  const _PaymentMethodOption({
    required this.label,
    required this.icon,
    required this.isSelected,
    this.accentColor,
    this.showStatusDot = false,
    this.isDotActive = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final activeBg = accentColor ?? OsnovaTheme.sageMuted;
    final optionShape = OsnovaTheme.adaptiveShape(radius: 9, bevel: 5);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      decoration: ShapeDecoration(
        shape: optionShape,
        color: isSelected ? activeBg : Colors.transparent,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          customBorder: optionShape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: isSelected
                      ? OsnovaTheme.bgDark
                      : (accentColor ?? OsnovaTheme.creamText),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected
                          ? OsnovaTheme.bgDark
                          : OsnovaTheme.creamText,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
                if (showStatusDot) ...[
                  const SizedBox(width: 4),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? OsnovaTheme.bgDark
                          : isDotActive
                              ? OsnovaTheme.liveGreen
                              : OsnovaTheme.gold.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartItemTile extends StatelessWidget {
  final CartItemEntity item;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _CartItemTile({
    required this.item,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: ShapeDecoration(
        shape: OsnovaTheme.adaptiveShape(
          radius: 12,
          bevel: 7,
          side: BorderSide(
            color: OsnovaTheme.gold.withValues(alpha: 0.24),
          ),
        ),
        color: OsnovaTheme.surfaceCard.withValues(alpha: 0.82),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: OsnovaTheme.creamText,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${MoneyFormatter.format(item.product.price)} × ${item.qty} = ${MoneyFormatter.format(item.totalPrice)}',
                  style: TextStyle(
                    color: OsnovaTheme.goldBright,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    fontFeatures: OsnovaTheme.tabularFigures,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: ShapeDecoration(
              shape: OsnovaTheme.adaptiveShape(
                radius: 10,
                bevel: 5,
                side: BorderSide(
                  color: OsnovaTheme.gold.withValues(alpha: 0.28),
                ),
              ),
              color: OsnovaTheme.bgDark.withValues(alpha: 0.8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: onDecrement,
                  icon: Icon(
                    item.qty == 1
                        ? Icons.delete_outline_rounded
                        : Icons.remove_rounded,
                    size: 16,
                    color: item.qty == 1
                        ? Colors.redAccent
                        : OsnovaTheme.creamText,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Text(
                    '${item.qty}',
                    style: TextStyle(
                      color: OsnovaTheme.creamText,
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      fontFeatures: OsnovaTheme.tabularFigures,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: onIncrement,
                  icon: Icon(
                    Icons.add_rounded,
                    size: 16,
                    color: OsnovaTheme.gold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}