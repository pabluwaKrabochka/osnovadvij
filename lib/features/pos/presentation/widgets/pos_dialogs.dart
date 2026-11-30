import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:osnova_pos/features/pos/data/services/osnova_telegram_services.dart';
import 'package:osnova_pos/features/pos/domain/entities/pos_entities.dart';
import '../../../../core/theme/osnova_theme.dart';
import '../../../../core/utils/money_formatter.dart';
import '../controllers/pos_controller.dart';
import 'cash_operations_z_report.dart';
import 'osnova_toast.dart';

/// Гарантує виклик dispose() для контролерів лише ПІСЛЯ завершення анімації закриття діалогу.
class _DialogResourceScope extends StatefulWidget {
  final List<ChangeNotifier> resources;
  final Widget child;

  const _DialogResourceScope({
    required this.resources,
    required this.child,
  });

  @override
  State<_DialogResourceScope> createState() => _DialogResourceScopeState();
}

class _DialogResourceScopeState extends State<_DialogResourceScope> {
  @override
  void dispose() {
    for (final resource in widget.resources) {
      resource.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class PosDialogs {
  static void _unfocusAll() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  /// Базова обгортка для всіх діалогів:
  /// - піднімає вікно над клавіатурою
  /// - ховає клавіатуру при тапі в будь-яке пусте місце діалогу
  static Widget _keyboardSafeDialog({
    required BuildContext context,
    required double maxWidth,
    double? maxHeight,
    Color? borderColor,
    required Widget child,
  }) {
    final media = MediaQuery.of(context);
    final keyboardBottom = media.viewInsets.bottom;
    final availableHeight = (media.size.height - keyboardBottom - 24).clamp(
      220.0,
      maxHeight ?? 680.0,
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
                color: borderColor ?? OsnovaTheme.gold.withValues(alpha: 0.48),
                width: 1.2,
              ),
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: maxWidth,
                maxHeight: availableHeight,
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  static InputDecoration _premiumInput({
    required String label,
    String? hint,
    String? suffixText,
    IconData? icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffixText,
      labelStyle: TextStyle(color: OsnovaTheme.sageMuted, fontSize: 12.5),
      hintStyle: TextStyle(
        color: OsnovaTheme.sageMuted.withValues(alpha: 0.55),
        fontSize: 12.5,
      ),
      suffixStyle: TextStyle(
        color: OsnovaTheme.goldBright,
        fontWeight: FontWeight.w800,
      ),
      prefixIcon: icon != null
          ? Icon(icon, size: 18, color: OsnovaTheme.goldBright)
          : null,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFF0A1914),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: OsnovaTheme.gold.withValues(alpha: 0.28)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: OsnovaTheme.gold.withValues(alpha: 0.28)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: OsnovaTheme.goldBright, width: 1.5),
      ),
    );
  }

  static Widget _dialogHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onClose,
    Color? accentColor,
    Widget? trailing,
  }) {
    final badgeColor = accentColor ?? OsnovaTheme.goldBright;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: accentColor == null
                ? OsnovaTheme.goldGradient
                : LinearGradient(
                    colors: [
                      accentColor,
                      accentColor.withValues(alpha: 0.78),
                    ],
                  ),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: badgeColor.withValues(alpha: 0.28),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(icon, color: OsnovaTheme.bgDark, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: badgeColor,
                  fontWeight: FontWeight.w900,
                  fontSize: 16.5,
                  letterSpacing: 0.9,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: OsnovaTheme.sageMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) ...[
          trailing,
          const SizedBox(width: 6),
        ],
        IconButton(
          onPressed: () {
            _unfocusAll();
            onClose();
          },
          icon: Icon(Icons.close_rounded, color: OsnovaTheme.sageMuted),
        ),
      ],
    );
  }

  static Widget _goldPrimaryButton({
    required IconData icon,
    required String label,
    required VoidCallback? onPressed,
    Color? solidColor,
  }) {
    final enabled = onPressed != null;
    return Container(
      decoration: BoxDecoration(
        gradient: !enabled
            ? null
            : solidColor != null
                ? LinearGradient(
                    colors: [solidColor, solidColor.withValues(alpha: 0.85)],
                  )
                : OsnovaTheme.goldGradient,
        color: !enabled ? OsnovaTheme.surfaceElevated : null,
        borderRadius: BorderRadius.circular(13),
        boxShadow: enabled
            ? [
                BoxShadow(
                  color: (solidColor ?? OsnovaTheme.gold)
                      .withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onPressed == null
              ? null
              : () {
                  _unfocusAll();
                  onPressed();
                },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: enabled ? OsnovaTheme.bgDark : OsnovaTheme.sageMuted,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    color: enabled ? OsnovaTheme.bgDark : OsnovaTheme.sageMuted,
                    fontWeight: FontWeight.w900,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Керування категоріями слайдера (додавання, редагування, порядок, видалення)
  static Future<void> showManageCategoriesDialog(
    BuildContext context,
    PosController controller, {
    String? initialEditCategory,
  }) async {
    final newCatCtrl = TextEditingController();
    final catScrollCtrl = ScrollController();

    await showDialog(
      context: context,
      builder: (ctx) => _DialogResourceScope(
        resources: [newCatCtrl, catScrollCtrl],
        child: ListenableBuilder(
          listenable: controller,
          builder: (ctx, _) {
            final editableCategories =
                controller.categories.where((c) => c != 'Усі').toList();

            return _keyboardSafeDialog(
              context: ctx,
              maxWidth: 500,
              maxHeight: 580,
              child: LayoutBuilder(
                builder: (ctx, boxConstraints) {
                  final isCompactHeight = boxConstraints.maxHeight < 380;

                  final header = _dialogHeader(
                    icon: Icons.category_rounded,
                    title: 'КАТЕГОРІЇ ВІТРИНИ',
                    subtitle:
                        'Додавайте, перейменовуйте, видаляйте та змінюйте порядок вкладок',
                    onClose: () => Navigator.pop(ctx),
                  );

                  final addRow = Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: newCatCtrl,
                          maxLength: 24,
                          scrollPadding: const EdgeInsets.only(bottom: 100),
                          style: TextStyle(
                            color: OsnovaTheme.creamText,
                            fontWeight: FontWeight.w700,
                          ),
                          decoration: _premiumInput(
                            label: 'Нова категорія',
                            hint: 'Напр. Кальяни / Снеки / Турніри',
                            icon: Icons.add_box_outlined,
                          ).copyWith(counterText: ''),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _goldPrimaryButton(
                        icon: Icons.add_rounded,
                        label: 'Додати',
                        onPressed: () async {
                          final name = newCatCtrl.text.trim();
                          if (name.isEmpty) return;
                          final ok = await controller.addCategory(name);
                          if (!ctx.mounted) return;
                          if (ok) {
                            newCatCtrl.clear();
                            OsnovaToast.success(
                              ctx,
                              'Категорію додано',
                              subtitle: name,
                            );
                          } else {
                            OsnovaToast.warning(
                              ctx,
                              'Така категорія вже існує',
                            );
                          }
                        },
                      ),
                    ],
                  );

                  final listTitle = Text(
                    'ПОТОЧНІ КАТЕГОРІЇ (ПЕРЕТЯГУЙТЕ ЗА ⋮⋮ ДЛЯ ЗМІНИ ПОРЯДКУ):',
                    style: TextStyle(
                      color: OsnovaTheme.sageMuted,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.7,
                    ),
                  );

                  final categoriesList = RawScrollbar(
                    controller: catScrollCtrl,
                    thumbVisibility: true,
                    trackVisibility: true,
                    interactive: true,
                    thickness: 5.5,
                    radius: const Radius.circular(8),
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 2,
                    ),
                    thumbColor: OsnovaTheme.gold.withValues(alpha: 0.85),
                    trackColor: OsnovaTheme.bgDeep.withValues(alpha: 0.65),
                    trackBorderColor: OsnovaTheme.gold.withValues(alpha: 0.25),
                    child: ReorderableListView.builder(
                      scrollController: catScrollCtrl,
                      buildDefaultDragHandles: false,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.only(right: 12),
                      itemCount: editableCategories.length,
                      onReorderItem: (oldIndex, newIndex) async {
                        final updated = List<String>.from(editableCategories);
                        final moved = updated.removeAt(oldIndex);
                        updated.insert(newIndex, moved);
                        await controller.reorderCategories(updated);
                      },
                      itemBuilder: (ctx, idx) {
                        final cat = editableCategories[idx];
                        final isProtected = cat == 'Основне меню';
                        final count = controller.allProducts
                            .where((p) => p.category == cat)
                            .length;

                        return Container(
                          key: ValueKey('cat_$cat'),
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A1914),
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(
                              color: OsnovaTheme.gold.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Row(
                            children: [
                              ReorderableDragStartListener(
                                index: idx,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    2,
                                    6,
                                    10,
                                    6,
                                  ),
                                  child: Icon(
                                    Icons.drag_indicator_rounded,
                                    color: OsnovaTheme.goldBright,
                                    size: 20,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cat,
                                      style: TextStyle(
                                        color: OsnovaTheme.creamText,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    Text(
                                      '$count поз.',
                                      style: TextStyle(
                                        color: OsnovaTheme.sageMuted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Перейменувати',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.edit_rounded,
                                  size: 18,
                                  color: OsnovaTheme.goldBright,
                                ),
                                onPressed: () {
                                  _unfocusAll();
                                  showEditCategoryDialog(
                                    ctx,
                                    controller,
                                    cat,
                                  );
                                },
                              ),
                              if (!isProtected)
                                IconButton(
                                  tooltip: 'Видалити категорію',
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 19,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () async {
                                    _unfocusAll();
                                    await controller.deleteCategory(cat);
                                    if (ctx.mounted) {
                                      OsnovaToast.success(
                                        ctx,
                                        'Категорію видалено',
                                        subtitle:
                                            'Позиції перенесено в «Основне меню»',
                                      );
                                    }
                                  },
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  );

                  final doneButton = Align(
                    alignment: Alignment.centerRight,
                    child: _goldPrimaryButton(
                      icon: Icons.check_rounded,
                      label: 'Готово',
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  );

                  if (isCompactHeight) {
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          const SizedBox(height: 12),
                          addRow,
                          const SizedBox(height: 12),
                          listTitle,
                          const SizedBox(height: 8),
                          SizedBox(height: 150, child: categoriesList),
                          const SizedBox(height: 10),
                          doneButton,
                        ],
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        const SizedBox(height: 14),
                        addRow,
                        const SizedBox(height: 14),
                        listTitle,
                        const SizedBox(height: 8),
                        Expanded(child: categoriesList),
                        const SizedBox(height: 10),
                        doneButton,
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );

    _unfocusAll();
  }

  /// Швидке редагування / видалення конкретної категорії
  static Future<void> showEditCategoryDialog(
    BuildContext context,
    PosController controller,
    String categoryName,
  ) async {
    final editCtrl = TextEditingController(text: categoryName);
    final isProtected = categoryName == 'Основне меню';

    await showDialog(
      context: context,
      builder: (ctx) => _DialogResourceScope(
        resources: [editCtrl],
        child: _keyboardSafeDialog(
          context: ctx,
          maxWidth: 420,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _dialogHeader(
                  icon: Icons.edit_rounded,
                  title: 'РЕДАГУВАННЯ КАТЕГОРІЇ',
                  subtitle: 'Зміна назви вкладки на верхньому слайдері',
                  onClose: () => Navigator.pop(ctx),
                  trailing: isProtected
                      ? null
                      : IconButton(
                          tooltip: 'Видалити категорію',
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Colors.redAccent,
                          ),
                          onPressed: () async {
                            _unfocusAll();
                            await controller.deleteCategory(categoryName);
                            if (ctx.mounted) {
                              OsnovaToast.success(
                                ctx,
                                'Категорію видалено',
                                subtitle: 'Позиції перенесено в «Основне меню»',
                              );
                              Navigator.pop(ctx);
                            }
                          },
                        ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: editCtrl,
                  autofocus: true,
                  maxLength: 24,
                  scrollPadding: const EdgeInsets.only(bottom: 100),
                  style: TextStyle(
                    color: OsnovaTheme.creamText,
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: _premiumInput(
                    label: 'Назва категорії',
                    icon: Icons.label_outline_rounded,
                  ).copyWith(counterText: ''),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        _unfocusAll();
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Скасувати',
                        style: TextStyle(color: OsnovaTheme.sageMuted),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _goldPrimaryButton(
                      icon: Icons.save_rounded,
                      label: 'Зберегти',
                      onPressed: () async {
                        final newName = editCtrl.text.trim();
                        if (newName.isEmpty) return;
                        final ok = await controller.renameCategory(
                          categoryName,
                          newName,
                        );
                        if (!ctx.mounted) return;
                        if (ok) {
                          OsnovaToast.success(
                            ctx,
                            'Категорію оновлено',
                            subtitle: newName,
                          );
                          Navigator.pop(ctx);
                        } else {
                          OsnovaToast.warning(
                            ctx,
                            'Категорія з такою назвою вже існує',
                          );
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    _unfocusAll();
  }

  /// 1. Ручне редагування суми готівки в касі
  static Future<void> showEditCashDialog(
    BuildContext context,
    PosController controller,
  ) async {
    final initialGrn = (controller.currentCashInDrawer / 100).toStringAsFixed(2);
    final cashCtrl = TextEditingController(text: initialGrn);

    void addQuickDelta(int deltaUah) {
      final currentKopecks = MoneyFormatter.parseToKopecks(cashCtrl.text);
      final updated = (currentKopecks + deltaUah * 100).clamp(0, 99999999);
      cashCtrl.text = (updated / 100).toStringAsFixed(2);
    }

    await showDialog(
      context: context,
      builder: (ctx) => _DialogResourceScope(
        resources: [cashCtrl],
        child: _keyboardSafeDialog(
          context: ctx,
          maxWidth: 460,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _dialogHeader(
                  icon: Icons.payments_rounded,
                  title: 'КОРЕГУВАННЯ ГОТІВКИ В КАСІ',
                  subtitle: 'Фактичний залишок у шухляді (розмін + виручка)',
                  onClose: () => Navigator.pop(ctx),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF143126), Color(0xFF0A1914)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: OsnovaTheme.gold.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Поточний баланс у системі:',
                        style: TextStyle(
                          color: OsnovaTheme.sageMuted,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        MoneyFormatter.format(controller.currentCashInDrawer),
                        style: TextStyle(
                          color: OsnovaTheme.goldBright,
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: cashCtrl,
                  autofocus: true,
                  scrollPadding: const EdgeInsets.only(bottom: 100),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  style: TextStyle(
                    color: OsnovaTheme.goldBright,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                  decoration: _premiumInput(
                    label: 'Нова сума в касі',
                    suffixText: 'грн',
                    icon: Icons.account_balance_wallet_outlined,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [100, 200, 500, 1000].map((delta) {
                    return ActionChip(
                      backgroundColor: const Color(0xFF11261F),
                      side: BorderSide(
                        color: OsnovaTheme.gold.withValues(alpha: 0.35),
                      ),
                      label: Text(
                        '+$delta грн',
                        style: TextStyle(
                          color: OsnovaTheme.goldBright,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                      onPressed: () => addQuickDelta(delta),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () {
                        _unfocusAll();
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        'Скасувати',
                        style: TextStyle(color: OsnovaTheme.sageMuted),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _goldPrimaryButton(
                      icon: Icons.check_circle_rounded,
                      label: 'Оновити касу',
                      onPressed: () async {
                        final newKopecks =
                            MoneyFormatter.parseToKopecks(cashCtrl.text);
                        await controller.updateCashInDrawer(newKopecks);
                        if (ctx.mounted) {
                          OsnovaToast.success(
                            ctx,
                            'Готівку в касі оновлено',
                            subtitle: MoneyFormatter.format(newKopecks),
                          );
                          Navigator.pop(ctx);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    _unfocusAll();
  }

  /// 2. Журнал поточної зміни (Чеки, Журнал витрат, Касові операції)
  static Future<void> showShiftHistoryDialog(
    BuildContext context,
    PosController controller,
  ) async {
    await showDialog(
      context: context,
      builder: (ctx) => ListenableBuilder(
        listenable: controller,
        builder: (ctx, _) {
          final totalSales = controller.shiftOrders
              .fold<int>(0, (sum, o) => sum + o.totalAmount);
          final totalExpenses = controller.shiftExpenses
              .fold<int>(0, (sum, e) => sum + e.amount);
          final maxDialogHeight =
              (MediaQuery.sizeOf(ctx).height - 24).clamp(320.0, 590.0);

          return DefaultTabController(
            length: 3,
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
                  maxWidth: 720,
                  maxHeight: maxDialogHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _dialogHeader(
                        icon: Icons.history_edu_rounded,
                        title: 'ЖУРНАЛ ПОТОЧНОЇ ЗМІНИ',
                        subtitle:
                            'Оплачені чеки, витрати зміни та службові рухи готівки',
                        onClose: () => Navigator.pop(ctx),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _miniKpiBox(
                            label: 'Виручка за чеками',
                            value: MoneyFormatter.format(totalSales),
                            valueColor: OsnovaTheme.goldBright,
                            icon: Icons.receipt_long_rounded,
                          ),
                          const SizedBox(width: 10),
                          _miniKpiBox(
                            label: 'Витрати за зміну',
                            value: '-${MoneyFormatter.format(totalExpenses)}',
                            valueColor: Colors.redAccent,
                            icon: Icons.trending_down_rounded,
                          ),
                          const SizedBox(width: 10),
                          _miniKpiBox(
                            label: 'В касі зараз',
                            value: MoneyFormatter.format(
                              controller.currentCashInDrawer,
                            ),
                            valueColor: OsnovaTheme.liveGreen,
                            icon: Icons.payments_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1914),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: OsnovaTheme.gold.withValues(alpha: 0.25),
                          ),
                        ),
                        child: TabBar(
                          dividerColor: Colors.transparent,
                          indicatorSize: TabBarIndicatorSize.tab,
                          indicator: BoxDecoration(
                            gradient: OsnovaTheme.goldGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          labelColor: OsnovaTheme.bgDark,
                          unselectedLabelColor: OsnovaTheme.creamText,
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12.5,
                          ),
                          unselectedLabelStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                          tabs: [
                            Tab(
                              text: 'Чеки (${controller.shiftOrders.length})',
                            ),
                            Tab(
                              text:
                                  'Витрати (${controller.shiftExpenses.length})',
                            ),
                            Tab(
                              text:
                                  'Каса (${controller.shiftCashOperations.length})',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: TabBarView(
                          children: [
                            controller.shiftOrders.isEmpty
                                ? _emptyJournalState(
                                    icon: Icons.receipt_outlined,
                                    text: 'За цю зміну ще немає пробитих чеків',
                                  )
                                : ListView.separated(
                                    itemCount: controller.shiftOrders.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (_, i) {
                                      final order = controller.shiftOrders[i];
                                      final time = order.createdAt.length >= 16
                                          ? order.createdAt.substring(11, 16)
                                          : '';
                                      final payType = switch (
                                          order.paymentMethod) {
                                        'cash' => 'Готівка',
                                        'oplata24' => 'Оплата24',
                                        _ => 'Картка',
                                      };
                                      final payColor = switch (
                                          order.paymentMethod) {
                                        'cash' => OsnovaTheme.goldBright,
                                        'oplata24' => OsnovaTheme.liveGreen,
                                        _ => const Color(0xFF4FC3F7),
                                      };

                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF11261F),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: OsnovaTheme.gold
                                                .withValues(alpha: 0.22),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
                                                vertical: 6,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFF0A1914),
                                                borderRadius:
                                                    BorderRadius.circular(9),
                                                border: Border.all(
                                                  color: OsnovaTheme.gold
                                                      .withValues(alpha: 0.4),
                                                ),
                                              ),
                                              child: Text(
                                                '№${order.receiptNum}',
                                                style: TextStyle(
                                                  color: OsnovaTheme.goldBright,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 12.5,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        time,
                                                        style: TextStyle(
                                                          color: OsnovaTheme
                                                              .sageMuted,
                                                          fontSize: 11.5,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 7,
                                                          vertical: 2,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: payColor
                                                              .withValues(
                                                                  alpha: 0.15),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6),
                                                        ),
                                                        child: Text(
                                                          payType,
                                                          style: TextStyle(
                                                            color: payColor,
                                                            fontSize: 10.5,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Text(
                                                    order.itemsSummary,
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      color:
                                                          OsnovaTheme.creamText,
                                                      fontSize: 12.5,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              MoneyFormatter.format(
                                                order.totalAmount,
                                              ),
                                              style: TextStyle(
                                                color: OsnovaTheme.goldBright,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            IconButton(
                                              tooltip:
                                                  'Скасувати помилковий чек',
                                              visualDensity:
                                                  VisualDensity.compact,
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                color: Colors.redAccent,
                                                size: 20,
                                              ),
                                              onPressed: () => controller
                                                  .deleteOrder(order.id),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                            controller.shiftExpenses.isEmpty
                                ? _emptyJournalState(
                                    icon: Icons.savings_outlined,
                                    text: 'Витрат за цю зміну ще немає',
                                  )
                                : ListView.separated(
                                    itemCount: controller.shiftExpenses.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (_, i) {
                                      final exp = controller.shiftExpenses[i];
                                      final time = exp.createdAt.length >= 16
                                          ? exp.createdAt.substring(11, 16)
                                          : '';
                                      final isCash =
                                          exp.source == 'cash_drawer';
                                      final src = isCash
                                          ? 'З касової шухляди'
                                          : 'З картки / зовнішні';

                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF11261F),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: Colors.redAccent
                                                .withValues(alpha: 0.28),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: Colors.redAccent
                                                    .withValues(alpha: 0.14),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: const Icon(
                                                Icons.outbound_outlined,
                                                color: Colors.redAccent,
                                                size: 19,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    exp.title,
                                                    style: TextStyle(
                                                      color:
                                                          OsnovaTheme.creamText,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 13.5,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 3),
                                                  Row(
                                                    children: [
                                                      Text(
                                                        time,
                                                        style: TextStyle(
                                                          color: OsnovaTheme
                                                              .sageMuted,
                                                          fontSize: 11.5,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          horizontal: 7,
                                                          vertical: 2,
                                                        ),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: (isCash
                                                                  ? OsnovaTheme
                                                                      .gold
                                                                  : const Color(
                                                                      0xFF4FC3F7))
                                                              .withValues(
                                                                  alpha: 0.15),
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(6),
                                                        ),
                                                        child: Text(
                                                          src,
                                                          style: TextStyle(
                                                            color: isCash
                                                                ? OsnovaTheme
                                                                    .goldBright
                                                                : const Color(
                                                                    0xFF4FC3F7),
                                                            fontSize: 10.5,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              '-${MoneyFormatter.format(exp.amount)}',
                                              style: const TextStyle(
                                                color: Colors.redAccent,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            IconButton(
                                              tooltip:
                                                  'Видалити помилкову витрату',
                                              visualDensity:
                                                  VisualDensity.compact,
                                              icon: const Icon(
                                                Icons.delete_outline_rounded,
                                                color: Colors.redAccent,
                                                size: 20,
                                              ),
                                              onPressed: () => controller
                                                  .deleteExpense(exp.id),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                            controller.shiftCashOperations.isEmpty
                                ? _emptyJournalState(
                                    icon: Icons.swap_vert_rounded,
                                    text:
                                        'Службових внесень та винесень за зміну немає',
                                  )
                                : ListView.separated(
                                    itemCount:
                                        controller.shiftCashOperations.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 8),
                                    itemBuilder: (_, i) {
                                      final op =
                                          controller.shiftCashOperations[i];
                                      final isIn =
                                          op.type == CashOpType.serviceIn;
                                      final hh = op.createdAt.hour
                                          .toString()
                                          .padLeft(2, '0');
                                      final mm = op.createdAt.minute
                                          .toString()
                                          .padLeft(2, '0');
                                      final color = isIn
                                          ? OsnovaTheme.liveGreen
                                          : Colors.orangeAccent;

                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF11261F),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: color.withValues(alpha: 0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: color.withValues(
                                                  alpha: 0.15,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Icon(
                                                isIn
                                                    ? Icons
                                                        .add_circle_outline_rounded
                                                    : Icons
                                                        .remove_circle_outline_rounded,
                                                color: color,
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
                                                    isIn
                                                        ? 'Службове внесення'
                                                        : 'Службове винесення',
                                                    style: TextStyle(
                                                      color:
                                                          OsnovaTheme.creamText,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                      fontSize: 13.5,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '[$hh:$mm] ${op.reason}',
                                                    style: TextStyle(
                                                      color:
                                                          OsnovaTheme.sageMuted,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Text(
                                              '${isIn ? '+' : '-'}${MoneyFormatter.format(op.amountCents)}',
                                              style: TextStyle(
                                                color: color,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: OsnovaTheme.goldBright,
                              side: BorderSide(
                                color: OsnovaTheme.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              showExpenseDialog(context, controller);
                            },
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('Додати витрату'),
                          ),
                          _goldPrimaryButton(
                            icon: Icons.check_rounded,
                            label: 'Готово',
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _miniKpiBox({
    required String label,
    required String value,
    required Color valueColor,
    required IconData icon,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF143126), Color(0xFF0A1914)],
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: OsnovaTheme.gold.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 13, color: OsnovaTheme.gold),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: OsnovaTheme.sageMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _emptyJournalState({
    required IconData icon,
    required String text,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A1914).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: OsnovaTheme.gold.withValues(alpha: 0.16)),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 40,
              color: OsnovaTheme.gold.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 10),
            Text(
              text,
              style: TextStyle(
                color: OsnovaTheme.sageMuted,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 3. Додавання позиції в меню
  static Future<void> showAddProductDialog(
    BuildContext context,
    PosController controller,
  ) async {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final costCtrl = TextEditingController();

    final availableCats =
        controller.categories.where((c) => c != 'Усі').toList();
    String category = availableCats.contains('Основне меню')
        ? 'Основне меню'
        : (availableCats.isNotEmpty ? availableCats.first : 'Основне меню');

    await showDialog(
      context: context,
      builder: (ctx) => _DialogResourceScope(
        resources: [nameCtrl, priceCtrl, costCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDialogState) {
            final previewPrice = MoneyFormatter.parseToKopecks(priceCtrl.text);
            final previewCost = MoneyFormatter.parseToKopecks(costCtrl.text);
            final marginKopecks = previewPrice > 0 && previewCost > 0
                ? previewPrice - previewCost
                : 0;

            return _keyboardSafeDialog(
              context: ctx,
              maxWidth: 640,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _dialogHeader(
                      icon: Icons.add_business_rounded,
                      title: 'НОВА ПОЗИЦІЯ В МЕНЮ',
                      subtitle:
                          'Додайте напій, десерт, ігрову годину або подію на вітрину каси',
                      onClose: () => Navigator.pop(ctx),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 60,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: nameCtrl,
                                autofocus: true,
                                scrollPadding:
                                    const EdgeInsets.only(bottom: 100),
                                onChanged: (_) => setDialogState(() {}),
                                style: TextStyle(
                                  color: OsnovaTheme.creamText,
                                  fontWeight: FontWeight.w700,
                                ),
                                decoration: _premiumInput(
                                  label: 'Назва товару / послуги',
                                  hint: 'Напр. Лате Солона Карамель / PS5 (1 год)',
                                  icon: Icons.local_cafe_outlined,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: priceCtrl,
                                      scrollPadding:
                                          const EdgeInsets.only(bottom: 100),
                                      onChanged: (_) => setDialogState(() {}),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.,]'),
                                        ),
                                      ],
                                      style: TextStyle(
                                        color: OsnovaTheme.goldBright,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 16,
                                      ),
                                      decoration: _premiumInput(
                                        label: 'Ціна продажу',
                                        suffixText: 'грн',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextField(
                                      controller: costCtrl,
                                      scrollPadding:
                                          const EdgeInsets.only(bottom: 100),
                                      onChanged: (_) => setDialogState(() {}),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                      inputFormatters: [
                                        FilteringTextInputFormatter.allow(
                                          RegExp(r'[0-9.,]'),
                                        ),
                                      ],
                                      style: TextStyle(
                                        color: OsnovaTheme.creamText,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      decoration: _premiumInput(
                                        label: 'Собівартість',
                                        hint: 'Необовʼязково',
                                        suffixText: 'грн',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [45, 55, 65, 80, 100, 150].map((p) {
                                  return ActionChip(
                                    backgroundColor: const Color(0xFF11261F),
                                    side: BorderSide(
                                      color: OsnovaTheme.gold
                                          .withValues(alpha: 0.3),
                                    ),
                                    label: Text(
                                      '$p грн',
                                      style: TextStyle(
                                        color: OsnovaTheme.goldBright,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    onPressed: () {
                                      _unfocusAll();
                                      setDialogState(() {
                                        priceCtrl.text = p.toString();
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'КАТЕГОРІЯ ВІТРИНИ:',
                                style: TextStyle(
                                  color: OsnovaTheme.sageMuted,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: availableCats.map((cat) {
                                  final selected = category == cat;
                                  return ChoiceChip(
                                    label: Text(
                                      cat,
                                      style: TextStyle(
                                        color: selected
                                            ? OsnovaTheme.bgDark
                                            : OsnovaTheme.creamText,
                                        fontWeight: selected
                                            ? FontWeight.w900
                                            : FontWeight.w600,
                                        fontSize: 12,
                                      ),
                                    ),
                                    selected: selected,
                                    selectedColor: OsnovaTheme.gold,
                                    backgroundColor: const Color(0xFF0A1914),
                                    side: BorderSide(
                                      color: selected
                                          ? OsnovaTheme.goldBright
                                          : OsnovaTheme.gold
                                              .withValues(alpha: 0.28),
                                    ),
                                    onSelected: (_) {
                                      _unfocusAll();
                                      setDialogState(() => category = cat);
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 40,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0A1914),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: OsnovaTheme.gold.withValues(alpha: 0.35),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'ВИГЛЯД НА КАСІ',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: OsnovaTheme.goldBright,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Color(0xFF143126),
                                        Color(0xFF0D2019),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: OsnovaTheme.goldBright
                                          .withValues(alpha: 0.55),
                                      width: 1.3,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0A1914),
                                          borderRadius:
                                              BorderRadius.circular(7),
                                        ),
                                        child: Text(
                                          category,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: OsnovaTheme.sageMuted,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        nameCtrl.text.trim().isEmpty
                                            ? 'Назва позиції'
                                            : nameCtrl.text.trim(),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: nameCtrl.text.trim().isEmpty
                                              ? OsnovaTheme.sageMuted
                                              : OsnovaTheme.creamText,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        MoneyFormatter.format(previewPrice),
                                        style: TextStyle(
                                          color: OsnovaTheme.goldBright,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 18,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (marginKopecks > 0) ...[
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: OsnovaTheme.liveGreen
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: OsnovaTheme.liveGreen
                                            .withValues(alpha: 0.45),
                                      ),
                                    ),
                                    child: Text(
                                      'Маржа: +${MoneyFormatter.format(marginKopecks)}',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: OsnovaTheme.liveGreen,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            _unfocusAll();
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            'Скасувати',
                            style: TextStyle(color: OsnovaTheme.sageMuted),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _goldPrimaryButton(
                          icon: Icons.add_circle_rounded,
                          label: 'Додати в меню',
                          onPressed: () async {
                            final price =
                                MoneyFormatter.parseToKopecks(priceCtrl.text);
                            final cost =
                                MoneyFormatter.parseToKopecks(costCtrl.text);
                            if (nameCtrl.text.trim().isNotEmpty && price > 0) {
                              await controller.addProduct(
                                nameCtrl.text.trim(),
                                category,
                                price,
                                cost,
                              );
                              if (ctx.mounted) {
                                OsnovaToast.success(
                                  ctx,
                                  'Позицію додано в меню',
                                  subtitle:
                                      '${nameCtrl.text.trim()} • ${MoneyFormatter.format(price)}',
                                );
                                Navigator.pop(ctx);
                              }
                            } else {
                              OsnovaToast.warning(
                                ctx,
                                'Вкажіть назву та ціну позиції',
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    _unfocusAll();
  }

  /// 4. Внесення витрати
  static Future<void> showExpenseDialog(
    BuildContext context,
    PosController controller,
  ) async {
    final titleCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    String source = 'cash_drawer';

    const quickTemplates = [
      'Молоко',
      'Тости / Хліб',
      'Сир / Шинка',
      'Вода / Лід',
      'Серветки / Розхідники',
      'Таксі / Доставка',
    ];

    await showDialog(
      context: context,
      builder: (ctx) => _DialogResourceScope(
        resources: [titleCtrl, amountCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDialogState) {
            final enteredKopecks =
                MoneyFormatter.parseToKopecks(amountCtrl.text);
            final exceedsDrawer = source == 'cash_drawer' &&
                enteredKopecks > controller.currentCashInDrawer;

            return _keyboardSafeDialog(
              context: ctx,
              maxWidth: 520,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _dialogHeader(
                      icon: Icons.outbound_rounded,
                      title: 'НОВА ВИТРАТА ЗІ ЗМІНИ',
                      subtitle:
                          'Оперативні закупівлі продуктів, розхідників або оплата послуг',
                      accentColor: Colors.redAccent,
                      onClose: () => Navigator.pop(ctx),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: quickTemplates.map((tpl) {
                        return ActionChip(
                          backgroundColor: const Color(0xFF11261F),
                          side: BorderSide(
                            color: OsnovaTheme.gold.withValues(alpha: 0.3),
                          ),
                          label: Text(
                            tpl,
                            style: TextStyle(
                              color: OsnovaTheme.creamText,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: () {
                            _unfocusAll();
                            setDialogState(() => titleCtrl.text = tpl);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: titleCtrl,
                      autofocus: true,
                      scrollPadding: const EdgeInsets.only(bottom: 100),
                      style: TextStyle(
                        color: OsnovaTheme.creamText,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: _premiumInput(
                        label: 'На що витрачено',
                        hint: 'Напр. Тости, Сир, Молоко, Вода...',
                        icon: Icons.shopping_bag_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      scrollPadding: const EdgeInsets.only(bottom: 100),
                      onChanged: (_) => setDialogState(() {}),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      style: const TextStyle(
                        color: Colors.redAccent,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                      decoration: _premiumInput(
                        label: 'Сума витрати',
                        suffixText: 'грн',
                        icon: Icons.payments_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'ДЖЕРЕЛО СПИСАННЯ КОШТІВ:',
                      style: TextStyle(
                        color: OsnovaTheme.sageMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _sourceSelectorCard(
                            title: 'З каси (готівка)',
                            subtitle:
                                'Доступно: ${MoneyFormatter.format(controller.currentCashInDrawer)}',
                            icon: Icons.point_of_sale_rounded,
                            isSelected: source == 'cash_drawer',
                            accentColor: OsnovaTheme.goldBright,
                            onTap: () {
                              _unfocusAll();
                              setDialogState(() => source = 'cash_drawer');
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _sourceSelectorCard(
                            title: 'З картки / особисті',
                            subtitle: 'Не зменшує готівку в касі',
                            icon: Icons.credit_card_rounded,
                            isSelected: source == 'external',
                            accentColor: const Color(0xFF4FC3F7),
                            onTap: () {
                              _unfocusAll();
                              setDialogState(() => source = 'external');
                            },
                          ),
                        ),
                      ],
                    ),
                    if (exceedsDrawer) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orangeAccent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Colors.orangeAccent.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: Colors.orangeAccent,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Увага: сума витрати перевищує поточну готівку в касовій шухляді.',
                                style: TextStyle(
                                  color: OsnovaTheme.creamText,
                                  fontSize: 11.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            _unfocusAll();
                            Navigator.pop(ctx);
                          },
                          child: Text(
                            'Скасувати',
                            style: TextStyle(color: OsnovaTheme.sageMuted),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _goldPrimaryButton(
                          icon: Icons.check_circle_rounded,
                          label: 'Зафіксувати витрату',
                          onPressed: () async {
                            final amount =
                                MoneyFormatter.parseToKopecks(amountCtrl.text);
                            if (titleCtrl.text.trim().isNotEmpty && amount > 0) {
                              await controller.addExpense(
                                titleCtrl.text.trim(),
                                amount,
                                source,
                              );
                              if (ctx.mounted) {
                                OsnovaToast.success(
                                  ctx,
                                  'Витрату збережено',
                                  subtitle:
                                      '${titleCtrl.text.trim()} • -${MoneyFormatter.format(amount)}',
                                );
                                Navigator.pop(ctx);
                              }
                            } else {
                              OsnovaToast.warning(
                                ctx,
                                'Заповніть назву та суму витрати',
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    _unfocusAll();
  }

  static Widget _sourceSelectorCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF143126)
              : const Color(0xFF0A1914),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? accentColor
                : OsnovaTheme.gold.withValues(alpha: 0.2),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? accentColor : OsnovaTheme.sageMuted,
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isSelected
                          ? OsnovaTheme.creamText
                          : OsnovaTheme.sageMuted,
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: OsnovaTheme.sageMuted,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

/// 5. X-звіт та Z-звіт
  static Future<void> showReportDialog(
    BuildContext context,
    PosController controller, {
    required bool isZReport,
    required void Function(String? error) onPrintFinished,
  }) async {
    final report = await controller.buildReport(
      isZReport: isZReport,
      commitClose: false,
    );
    if (report == null || !context.mounted) return;

    final standardZ = controller.lastStandardZReport;
    final lines = controller.buildReportReceiptLines(report);
    final hasPrinter = controller.connectedPrinterIp != null;
    final tgConfigured = OsnovaTelegramService.instance.isConfigured;

    await showDialog(
      context: context,
      builder: (ctx) {
        bool isClosingShift = false;

        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final maxDialogHeight =
                (MediaQuery.sizeOf(ctx).height - 24).clamp(320.0, 680.0);

            Future<void> handleCloseShift() async {
              final confirmed = await showDialog<bool>(
                context: ctx,
                builder: (confirmCtx) => AlertDialog(
                  backgroundColor: OsnovaTheme.surfaceCard,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(
                      color: OsnovaTheme.goldBright.withValues(alpha: 0.55),
                    ),
                  ),
                  title: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: OsnovaTheme.goldBright,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Закрити зміну №${report.shiftId}?',
                          style: TextStyle(
                            color: OsnovaTheme.goldBright,
                            fontWeight: FontWeight.w900,
                            fontSize: 17,
                          ),
                        ),
                      ),
                    ],
                  ),
                  content: Text(
                    'Готівка в касі (${MoneyFormatter.format(report.expectedCashInDrawer)}) буде обнулена, поточна зміна закриється${tgConfigured ? ', а фінальний Z-звіт надішлеться в Telegram' : ''}.\n\nПродовжити?',
                    style: TextStyle(
                      color: OsnovaTheme.creamText,
                      fontSize: 13.5,
                      height: 1.4,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(confirmCtx, false),
                      child: Text(
                        'Скасувати',
                        style: TextStyle(color: OsnovaTheme.sageMuted),
                      ),
                    ),
                    _goldPrimaryButton(
                      icon: Icons.lock_clock_rounded,
                      label: 'Так, закрити зміну',
                      onPressed: () => Navigator.pop(confirmCtx, true),
                    ),
                  ],
                ),
              );

              if (confirmed != true || !ctx.mounted) return;

              setDialogState(() => isClosingShift = true);
              await controller.closeShiftFromZReport();

              if (!ctx.mounted) return;
              OsnovaToast.success(
                ctx,
                'Зміну №${report.shiftId} закрито',
                subtitle: 'Касу обнулено, відкрито нову зміну',
              );
              Navigator.pop(ctx);
            }

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              backgroundColor: OsnovaTheme.surfaceCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(
                  color: (isZReport
                          ? OsnovaTheme.goldBright
                          : OsnovaTheme.liveGreen)
                      .withValues(alpha: 0.55),
                  width: 1.3,
                ),
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 540,
                  maxHeight: maxDialogHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _dialogHeader(
                        icon: isZReport
                            ? Icons.lock_clock_rounded
                            : Icons.analytics_rounded,
                        title: isZReport
                            ? 'Z-ЗВІТ • ЗМІНА №${report.shiftId}'
                            : 'X-ЗВІТ • ПРОМІЖНИЙ ЗВІТ №${report.shiftId}',
                        subtitle: isZReport
                            ? 'Попередній підсумок перед закриттям зміни та обнуленням каси'
                            : 'Поточний зріз каси без закриття робочої зміни',
                        accentColor: isZReport ? null : OsnovaTheme.liveGreen,
                        onClose:
                            isClosingShift ? () {} : () => Navigator.pop(ctx),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          _miniKpiBox(
                            label: 'Загальна виручка',
                            value: MoneyFormatter.format(report.totalRevenue),
                            valueColor: OsnovaTheme.goldBright,
                            icon: Icons.trending_up_rounded,
                          ),
                          const SizedBox(width: 8),
                          _miniKpiBox(
                            label: 'Готівка в касі',
                            value: MoneyFormatter.format(
                              report.expectedCashInDrawer,
                            ),
                            valueColor: OsnovaTheme.liveGreen,
                            icon: Icons.payments_outlined,
                          ),
                          const SizedBox(width: 8),
                          _miniKpiBox(
                            label: 'Пробито чеків',
                            value: '${report.ordersCount} шт',
                            valueColor: OsnovaTheme.creamText,
                            icon: Icons.receipt_long_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (standardZ != null)
                                StandardZReportView(report: standardZ)
                              else
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF0A1914),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: OsnovaTheme.gold
                                          .withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Text(
                                    lines.join('\n'),
                                    style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 13,
                                      color: OsnovaTheme.creamText,
                                    ),
                                  ),
                                ),
                              if (isZReport) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: OsnovaTheme.gold
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: OsnovaTheme.gold
                                          .withValues(alpha: 0.38),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline_rounded,
                                        color: OsnovaTheme.goldBright,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Зміна ще активна. Натисніть «Закрити зміну», щоб зафіксувати Z-звіт${tgConfigured ? ', надіслати його в Telegram' : ''} та обнулити касу.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: OsnovaTheme.creamText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              if (!hasPrinter) ...[
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: OsnovaTheme.gold
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: OsnovaTheme.gold
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.print_disabled_outlined,
                                        color: OsnovaTheme.goldBright,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Принтер Xprinter не підключено — звіт можна надіслати файлом у Telegram.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: OsnovaTheme.creamText,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (isZReport) ...[
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: OsnovaTheme.goldBright,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  side: BorderSide(
                                    color: OsnovaTheme.gold
                                        .withValues(alpha: 0.45),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.send_rounded, size: 17),
                                label: const Text(
                                  'Файл у Telegram',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                onPressed: isClosingShift
                                    ? null
                                    : () async {
                                        await controller
                                            .exportReportToTelegram(report);
                                      },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: OsnovaTheme.goldBright,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 11,
                                  ),
                                  side: BorderSide(
                                    color: OsnovaTheme.gold
                                        .withValues(alpha: 0.45),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.print_rounded, size: 17),
                                label: const Text(
                                  'Друк (Xprinter)',
                                  style: TextStyle(fontWeight: FontWeight.w800),
                                ),
                                onPressed: (!hasPrinter || isClosingShift)
                                    ? null
                                    : () async {
                                        final err = await controller
                                            .printCurrentReceipt();
                                        onPrintFinished(err);
                                      },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            TextButton(
                              onPressed: isClosingShift
                                  ? null
                                  : () => Navigator.pop(ctx),
                              child: Text(
                                'Скасувати',
                                style: TextStyle(color: OsnovaTheme.sageMuted),
                              ),
                            ),
                            const Spacer(),
                            _goldPrimaryButton(
                              icon: Icons.lock_clock_rounded,
                              label: isClosingShift
                                  ? 'Закриття...'
                                  : 'Закрити зміну',
                              onPressed:
                                  isClosingShift ? null : handleCloseShift,
                            ),
                          ],
                        ),
                      ] else
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: Text(
                                'Закрити',
                                style: TextStyle(color: OsnovaTheme.sageMuted),
                              ),
                            ),
                            const Spacer(),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: OsnovaTheme.goldBright,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                side: BorderSide(
                                  color:
                                      OsnovaTheme.gold.withValues(alpha: 0.45),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: const Icon(Icons.send_rounded, size: 18),
                              label: const Text(
                                'Файл у Telegram',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                              onPressed: () async {
                                await controller.exportReportToTelegram(report);
                              },
                            ),
                            const SizedBox(width: 10),
                            _goldPrimaryButton(
                              icon: Icons.print_rounded,
                              label: 'Друк (Xprinter)',
                              onPressed: !hasPrinter
                                  ? null
                                  : () async {
                                      final err = await controller
                                          .printCurrentReceipt();
                                      onPrintFinished(err);
                                      if (ctx.mounted) Navigator.pop(ctx);
                                    },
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
      },
    );
  }

  /// 6. Редагування позиції + КОНСТРУКТОР ПОРЯДКУ В СІТЦІ (Drag & Drop)
  static Future<void> showEditProductDialog(
    BuildContext context,
    PosController controller,
    ProductEntity product,
  ) async {
    final nameCtrl = TextEditingController(text: product.name);
    final priceCtrl = TextEditingController(
      text: (product.price / 100).toStringAsFixed(2),
    );
    final costCtrl = TextEditingController(
      text: product.costPrice > 0
          ? (product.costPrice / 100).toStringAsFixed(2)
          : '',
    );
    final reorderScrollCtrl = ScrollController();

    final availableCategories =
        controller.categories.where((c) => c != 'Усі').toList();
    String category = availableCategories.contains(product.category)
        ? product.category
        : (availableCategories.isNotEmpty
            ? availableCategories.first
            : 'Основне меню');

    // 0 = Параметри позиції, 1 = Конструктор порядку в сітці
    int activeTab = 0;
    bool onlySameCategory = true;

    List<ProductEntity> workingOrder =
        List<ProductEntity>.from(controller.allProducts);
    bool orderChanged = false;

    await showDialog(
      context: context,
      builder: (ctx) => _DialogResourceScope(
        resources: [nameCtrl, priceCtrl, costCtrl, reorderScrollCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDialogState) {
            final pCents = MoneyFormatter.parseToKopecks(priceCtrl.text);
            final cCents = MoneyFormatter.parseToKopecks(costCtrl.text);
            final margin = pCents > 0 && cCents > 0 ? pCents - cCents : 0;

            final visibleForReorder = onlySameCategory
                ? workingOrder.where((p) => p.category == category).toList()
                : workingOrder;

            return _keyboardSafeDialog(
              context: ctx,
              maxWidth: activeTab == 0 ? 480 : 560,
              maxHeight: 620,
              child: LayoutBuilder(
                builder: (ctx, boxConstraints) {
                  final isCompactHeight = boxConstraints.maxHeight < 380;

                  final header = _dialogHeader(
                    icon: activeTab == 0
                        ? Icons.edit_note_rounded
                        : Icons.drag_indicator_rounded,
                    title: activeTab == 0
                        ? 'РЕДАГУВАННЯ ПОЗИЦІЇ'
                        : 'КОНСТРУКТОР СІТКИ МЕНЮ',
                    subtitle: activeTab == 0
                        ? 'Зміна назви, ціни, категорії або перехід до порядку'
                        : 'Тягніть за ⋮⋮ для переміщення або скрольте список по картках',
                    onClose: () => Navigator.pop(ctx),
                    trailing: activeTab == 0
                        ? IconButton(
                            tooltip: 'Видалити з меню',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                            ),
                            onPressed: () async {
                              _unfocusAll();
                              await controller.deleteProduct(product.id);
                              if (ctx.mounted) {
                                OsnovaToast.success(
                                  ctx,
                                  'Позицію видалено з меню',
                                  subtitle: product.name,
                                );
                                Navigator.pop(ctx);
                              }
                            },
                          )
                        : null,
                  );

                  final modeSwitcher = Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A1914),
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: OsnovaTheme.gold.withValues(alpha: 0.28),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _unfocusAll();
                              setDialogState(() => activeTab = 0);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                gradient: activeTab == 0
                                    ? OsnovaTheme.goldGradient
                                    : null,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 16,
                                    color: activeTab == 0
                                        ? OsnovaTheme.bgDark
                                        : OsnovaTheme.creamText,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Параметри',
                                    style: TextStyle(
                                      color: activeTab == 0
                                          ? OsnovaTheme.bgDark
                                          : OsnovaTheme.creamText,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _unfocusAll();
                              setDialogState(() => activeTab = 1);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                gradient: activeTab == 1
                                    ? OsnovaTheme.goldGradient
                                    : null,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.swap_vert_rounded,
                                    size: 17,
                                    color: activeTab == 1
                                        ? OsnovaTheme.bgDark
                                        : OsnovaTheme.creamText,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Порядок у сітці',
                                    style: TextStyle(
                                      color: activeTab == 1
                                          ? OsnovaTheme.bgDark
                                          : OsnovaTheme.creamText,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );

                  final paramsForm = Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: nameCtrl,
                        scrollPadding: const EdgeInsets.only(bottom: 100),
                        style: TextStyle(
                          color: OsnovaTheme.creamText,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: _premiumInput(
                          label: 'Назва позиції',
                          icon: Icons.local_cafe_outlined,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: priceCtrl,
                              scrollPadding: const EdgeInsets.only(bottom: 100),
                              onChanged: (_) => setDialogState(() {}),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              style: TextStyle(
                                color: OsnovaTheme.goldBright,
                                fontWeight: FontWeight.w800,
                              ),
                              decoration: _premiumInput(
                                label: 'Ціна продажу',
                                suffixText: 'грн',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: costCtrl,
                              scrollPadding: const EdgeInsets.only(bottom: 100),
                              onChanged: (_) => setDialogState(() {}),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9.,]'),
                                ),
                              ],
                              style: TextStyle(
                                color: OsnovaTheme.creamText,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: _premiumInput(
                                label: 'Собівартість',
                                suffixText: 'грн',
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (margin > 0) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'Чиста маржа: +${MoneyFormatter.format(margin)}',
                            style: TextStyle(
                              color: OsnovaTheme.liveGreen,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: availableCategories.map((c) {
                          final selected = category == c;
                          return ChoiceChip(
                            label: Text(
                              c,
                              style: TextStyle(
                                color: selected
                                    ? OsnovaTheme.bgDark
                                    : OsnovaTheme.creamText,
                                fontWeight: selected
                                    ? FontWeight.w900
                                    : FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            selected: selected,
                            selectedColor: OsnovaTheme.gold,
                            backgroundColor: const Color(0xFF0A1914),
                            onSelected: (_) {
                              _unfocusAll();
                              setDialogState(() => category = c);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  );

                  final reorderFilterRow = Row(
                    children: [
                      ChoiceChip(
                        label: Text(
                          'Категорія «$category»',
                          style: TextStyle(
                            color: onlySameCategory
                                ? OsnovaTheme.bgDark
                                : OsnovaTheme.creamText,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                          ),
                        ),
                        selected: onlySameCategory,
                        selectedColor: OsnovaTheme.gold,
                        backgroundColor: const Color(0xFF0A1914),
                        onSelected: (_) =>
                            setDialogState(() => onlySameCategory = true),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: Text(
                          'Усе меню (${workingOrder.length})',
                          style: TextStyle(
                            color: !onlySameCategory
                                ? OsnovaTheme.bgDark
                                : OsnovaTheme.creamText,
                            fontWeight: FontWeight.w800,
                            fontSize: 11.5,
                          ),
                        ),
                        selected: !onlySameCategory,
                        selectedColor: OsnovaTheme.gold,
                        backgroundColor: const Color(0xFF0A1914),
                        onSelected: (_) =>
                            setDialogState(() => onlySameCategory = false),
                      ),
                    ],
                  );

                  final reorderList = RawScrollbar(
                    controller: reorderScrollCtrl,
                    thumbVisibility: true,
                    trackVisibility: true,
                    interactive: true,
                    thickness: 6,
                    radius: const Radius.circular(8),
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 2,
                    ),
                    thumbColor: OsnovaTheme.gold.withValues(alpha: 0.88),
                    trackColor: OsnovaTheme.bgDeep.withValues(alpha: 0.65),
                    trackBorderColor: OsnovaTheme.gold.withValues(alpha: 0.25),
                    child: ReorderableListView.builder(
                      scrollController: reorderScrollCtrl,
                      buildDefaultDragHandles: false,
                      padding: const EdgeInsets.only(right: 14),
                      itemCount: visibleForReorder.length,
                      onReorderItem: (oldIdx, newIdx) {
                        HapticFeedback.selectionClick();
                        setDialogState(() {
                          if (!onlySameCategory) {
                            final moved = workingOrder.removeAt(oldIdx);
                            workingOrder.insert(newIdx, moved);
                          } else {
                            final catItems =
                                List<ProductEntity>.from(visibleForReorder);
                            final moved = catItems.removeAt(oldIdx);
                            catItems.insert(newIdx, moved);

                            int ptr = 0;
                            for (int i = 0; i < workingOrder.length; i++) {
                              if (workingOrder[i].category == category) {
                                workingOrder[i] = catItems[ptr++];
                              }
                            }
                          }
                          orderChanged = true;
                        });
                      },
                      itemBuilder: (ctx, idx) {
                        final item = visibleForReorder[idx];
                        final isCurrent = item.id == product.id;

                        return ReorderableDelayedDragStartListener(
                          key: ValueKey('prod_order_${item.id}'),
                          index: idx,
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 7),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isCurrent
                                  ? const Color(0xFF17382C)
                                  : const Color(0xFF0A1914),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isCurrent
                                    ? OsnovaTheme.goldBright
                                    : OsnovaTheme.gold.withValues(alpha: 0.22),
                                width: isCurrent ? 1.4 : 1.0,
                              ),
                            ),
                            child: Row(
                              children: [
                                ReorderableDragStartListener(
                                  index: idx,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 6,
                                    ),
                                    child: Icon(
                                      Icons.drag_indicator_rounded,
                                      color: isCurrent
                                          ? OsnovaTheme.goldBright
                                          : OsnovaTheme.sageMuted,
                                      size: 22,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  width: 26,
                                  alignment: Alignment.center,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 2),
                                  decoration: BoxDecoration(
                                    color:
                                        OsnovaTheme.gold.withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${idx + 1}',
                                    style: TextStyle(
                                      color: OsnovaTheme.goldBright,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: isCurrent
                                              ? Colors.white
                                              : OsnovaTheme.creamText,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                      if (!onlySameCategory)
                                        Text(
                                          item.category,
                                          style: TextStyle(
                                            color: OsnovaTheme.sageMuted,
                                            fontSize: 10.5,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  MoneyFormatter.formatShort(item.price),
                                  style: TextStyle(
                                    color: OsnovaTheme.goldBright,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );

                  final actionButtons = Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          _unfocusAll();
                          Navigator.pop(ctx);
                        },
                        child: Text(
                          'Скасувати',
                          style: TextStyle(color: OsnovaTheme.sageMuted),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _goldPrimaryButton(
                        icon: Icons.save_rounded,
                        label: orderChanged && activeTab == 1
                            ? 'Зберегти порядок'
                            : 'Зберегти зміни',
                        onPressed: () async {
                          final newPrice =
                              MoneyFormatter.parseToKopecks(priceCtrl.text);
                          final newCost =
                              MoneyFormatter.parseToKopecks(costCtrl.text);

                          if (orderChanged) {
                            await controller.reorderProducts(
                              workingOrder.map((e) => e.id).toList(),
                            );
                          }

                          if (nameCtrl.text.trim().isNotEmpty && newPrice > 0) {
                            await controller.updateProduct(
                              id: product.id,
                              name: nameCtrl.text.trim(),
                              category: category,
                              priceKopecks: newPrice,
                              costPriceKopecks: newCost,
                            );
                          }

                          if (ctx.mounted) {
                            OsnovaToast.success(
                              ctx,
                              orderChanged
                                  ? 'Порядок і параметри збережено'
                                  : 'Зміни збережено',
                              subtitle: nameCtrl.text.trim(),
                            );
                            Navigator.pop(ctx);
                          }
                        },
                      ),
                    ],
                  );

                  if (isCompactHeight) {
                    return SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          const SizedBox(height: 12),
                          modeSwitcher,
                          const SizedBox(height: 12),
                          if (activeTab == 0)
                            paramsForm
                          else ...[
                            reorderFilterRow,
                            const SizedBox(height: 8),
                            SizedBox(height: 160, child: reorderList),
                          ],
                          const SizedBox(height: 14),
                          actionButtons,
                        ],
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        const SizedBox(height: 12),
                        modeSwitcher,
                        const SizedBox(height: 14),
                        if (activeTab == 0)
                          Flexible(
                            child: SingleChildScrollView(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              child: paramsForm,
                            ),
                          )
                        else ...[
                          reorderFilterRow,
                          const SizedBox(height: 8),
                          Expanded(child: reorderList),
                        ],
                        const SizedBox(height: 16),
                        actionButtons,
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );

    _unfocusAll();
  }

  /// 7. Налаштування мережевого термопринтера Xprinter
  static Future<void> showPrinterSettingsDialog(
    BuildContext context,
    PosController controller, {
    required void Function(String? error) onPrintFinished,
  }) async {
    final current = await controller.loadPrinterSettings();
    String selectedIp = current.ip;
    bool is80mm = current.is80mm;
    bool isScanning = true;
    List<String> foundPrinters = [];
    bool scanStarted = false;
    final manualIpCtrl = TextEditingController(text: current.ip);

    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (ctx) => _DialogResourceScope(
        resources: [manualIpCtrl],
        child: StatefulBuilder(
          builder: (ctx, setDialogState) {
            Future<void> runScan() async {
              _unfocusAll();
              setDialogState(() => isScanning = true);
              final printers = await controller.discoverPrinters();
              if (!ctx.mounted) return;
              setDialogState(() {
                foundPrinters = printers;
                isScanning = false;
                if (selectedIp.isEmpty && printers.isNotEmpty) {
                  selectedIp = printers.first;
                  manualIpCtrl.text = selectedIp;
                }
              });
            }

            if (!scanStarted) {
              scanStarted = true;
              Future.microtask(runScan);
            }

            final activeIp = manualIpCtrl.text.trim().isNotEmpty
                ? manualIpCtrl.text.trim()
                : selectedIp;

            return _keyboardSafeDialog(
              context: ctx,
              maxWidth: 510,
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _dialogHeader(
                      icon: Icons.print_rounded,
                      title: 'ТЕРМОПРИНТЕР XPRINTER',
                      subtitle:
                          'Автопошук у Wi-Fi мережі та налаштування ширини чека',
                      onClose: () => Navigator.pop(ctx),
                      trailing: IconButton(
                        tooltip: 'Оновити пошук у мережі',
                        onPressed: isScanning ? null : runScan,
                        icon: Icon(
                          Icons.refresh_rounded,
                          color: OsnovaTheme.goldBright,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (isScanning)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 22),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1914),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: OsnovaTheme.gold.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: OsnovaTheme.goldBright,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'Сканування локальної мережі (порт 9100)...',
                              style: TextStyle(
                                color: OsnovaTheme.creamText,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (foundPrinters.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: OsnovaTheme.gold.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: OsnovaTheme.gold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.wifi_find_rounded,
                              color: OsnovaTheme.goldBright,
                              size: 22,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Автопошук не знайшов принтер. Перевірте живлення Xprinter або вкажіть IP-адресу вручну нижче.',
                                style: TextStyle(
                                  color: OsnovaTheme.creamText,
                                  fontSize: 12.5,
                                  height: 1.35,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else ...[
                      Text(
                        'ЗНАЙДЕНІ ПРИСТРОЇ В МЕРЕЖІ:',
                        style: TextStyle(
                          color: OsnovaTheme.goldBright,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...foundPrinters.map((ip) {
                        final isSelected = ip == activeIp;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () {
                              _unfocusAll();
                              setDialogState(() {
                                selectedIp = ip;
                                manualIpCtrl.text = ip;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF143126)
                                    : const Color(0xFF0A1914),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? OsnovaTheme.goldBright
                                      : OsnovaTheme.gold.withValues(alpha: 0.25),
                                  width: isSelected ? 1.5 : 1.0,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: OsnovaTheme.gold
                                          .withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      Icons.print_rounded,
                                      color: OsnovaTheme.goldBright,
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
                                          'Xprinter ($ip)',
                                          style: TextStyle(
                                            color: OsnovaTheme.creamText,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          'TCP/IP RAW • Порт 9100',
                                          style: TextStyle(
                                            color: OsnovaTheme.sageMuted,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isSelected)
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: OsnovaTheme.liveGreen,
                                      size: 22,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                    const SizedBox(height: 12),
                    TextField(
                      controller: manualIpCtrl,
                      scrollPadding: const EdgeInsets.only(bottom: 100),
                      onChanged: (v) =>
                          setDialogState(() => selectedIp = v.trim()),
                      style: TextStyle(
                        color: OsnovaTheme.creamText,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: _premiumInput(
                        label: 'IP-адреса принтера',
                        hint: 'Напр. 192.168.0.105',
                        icon: Icons.lan_outlined,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'ШИРИНА ТЕРМОСТРІЧКИ:',
                      style: TextStyle(
                        color: OsnovaTheme.sageMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _sourceSelectorCard(
                            title: '80 мм (Широка)',
                            subtitle: 'Повноформатний чек OSNOVA',
                            icon: Icons.receipt_long_rounded,
                            isSelected: is80mm,
                            accentColor: OsnovaTheme.goldBright,
                            onTap: () {
                              _unfocusAll();
                              setDialogState(() => is80mm = true);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _sourceSelectorCard(
                            title: '58 мм (Компактна)',
                            subtitle: 'Вузька касова стрічка',
                            icon: Icons.receipt_outlined,
                            isSelected: !is80mm,
                            accentColor: OsnovaTheme.goldBright,
                            onTap: () {
                              _unfocusAll();
                              setDialogState(() => is80mm = false);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        if (activeIp.isNotEmpty)
                          TextButton(
                            onPressed: () async {
                              _unfocusAll();
                              await controller.clearPrinterSettings();
                              setDialogState(() {
                                selectedIp = '';
                                manualIpCtrl.clear();
                              });
                            },
                            child: const Text(
                              'Відключити',
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        const Spacer(),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: OsnovaTheme.goldBright,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 12,
                            ),
                            side: BorderSide(
                              color: OsnovaTheme.gold.withValues(alpha: 0.45),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: activeIp.isEmpty
                              ? null
                              : () async {
                                  _unfocusAll();
                                  await controller.savePrinterSettings(
                                    ip: activeIp,
                                    is80mm: is80mm,
                                  );
                                  controller.prepareTestReceipt(activeIp);
                                  final err =
                                      await controller.printCurrentReceipt();
                                  onPrintFinished(err);
                                },
                          icon: const Icon(Icons.bolt_rounded, size: 18),
                          label: const Text(
                            'Тест друку',
                            style: TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _goldPrimaryButton(
                          icon: Icons.check_circle_rounded,
                          label: 'Зберегти',
                          onPressed: activeIp.isEmpty
                              ? null
                              : () async {
                                  await controller.savePrinterSettings(
                                    ip: activeIp,
                                    is80mm: is80mm,
                                  );
                                  if (ctx.mounted) {
                                    OsnovaToast.success(
                                      ctx,
                                      'Принтер Xprinter збережено',
                                      subtitle:
                                          '$activeIp • ${is80mm ? '80 мм' : '58 мм'}',
                                    );
                                    Navigator.pop(ctx);
                                  }
                                },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );

    _unfocusAll();
  }
}