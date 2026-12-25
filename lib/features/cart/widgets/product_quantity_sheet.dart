import 'package:flutter/material.dart';

import '../../../app/app_routes.dart';
import '../../../core/theme/theme.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/feedback/app_toast.dart';
import '../cart_controller.dart';

Future<bool> showProductQuantitySheet({
  required BuildContext context,
  required CartController cart,
  required String productId,
  required String name,
  required double unitPrice,
  double? originalUnitPrice,
  required String imageAsset,
  required String unitLabel,
  required int? stockQuantity,
  int? itemsPerCarton,
  String? packLabel,
  String? sku,
  VoidCallback? onViewCart,
  bool alreadyViewingCart = false,
}) async {
  final currentQuantity = cart.quantityFor(productId);
  final normalizedPackSize = itemsPerCarton != null && itemsPerCarton >= 2
      ? itemsPerCarton
      : null;
  final normalizedPackLabel = packLabel?.trim().isNotEmpty == true
      ? packLabel!.trim()
      : 'Carton';

  final selectedQuantity = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ProductQuantitySheet(
      productName: name,
      unitLabel: unitLabel,
      initialQuantity: currentQuantity,
      stockQuantity: stockQuantity,
      itemsPerCarton: normalizedPackSize,
      packLabel: normalizedPackLabel,
    ),
  );

  if (!context.mounted ||
      selectedQuantity == null ||
      selectedQuantity == currentQuantity) {
    return false;
  }

  final message = await cart.setQuantity(
    productId: productId,
    name: name,
    unitPrice: unitPrice,
    originalUnitPrice: originalUnitPrice,
    imageAsset: imageAsset,
    quantity: selectedQuantity,
    unitLabel: unitLabel,
    sku: sku,
    maxStock: stockQuantity,
    itemsPerCarton: normalizedPackSize,
    packLabel: normalizedPackSize == null ? null : normalizedPackLabel,
  );

  if (!context.mounted) return false;

  if (message != null) {
    AppToast.warning(context, title: 'Stock limit', message: message);
    return false;
  }

  if (selectedQuantity > currentQuantity) {
    final checkout = await showDialog<bool>(
      context: context,
      useRootNavigator: false,
      builder: (context) => AlertDialog(
        title: const Text('Added to cart'),
        content: Text(name),
        scrollable: true,
        actions: [
          AppButton(
            label: 'Checkout',
            onPressed: () => Navigator.of(context).pop(true),
          ),
          AppButton(
            label: 'Continue shopping',
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
        actionsOverflowButtonSpacing: AppSpacing.sm,
      ),
    );

    if (checkout == true && context.mounted && !alreadyViewingCart) {
      if (onViewCart != null) {
        onViewCart();
      } else {
        Navigator.of(context).pushNamed(AppRoutes.cart);
      }
    }
  } else if (selectedQuantity <= 0) {
    AppToast.success(
      context,
      title: 'Removed from cart',
      message: '$name was removed from your cart.',
    );
  } else {
    AppToast.success(
      context,
      title: 'Cart updated',
      message: '$selectedQuantity pieces of $name are now in your cart.',
    );
  }

  return true;
}

class ProductQuantitySheet extends StatefulWidget {
  const ProductQuantitySheet({
    super.key,
    required this.productName,
    required this.unitLabel,
    required this.initialQuantity,
    required this.stockQuantity,
    this.itemsPerCarton,
    this.packLabel = 'Carton',
  });

  final String productName;
  final String unitLabel;
  final int initialQuantity;
  final int? stockQuantity;
  final int? itemsPerCarton;
  final String packLabel;

  static const itemDecrementKey = Key('packing-item-decrement');
  static const itemIncrementKey = Key('packing-item-increment');
  static const packDecrementKey = Key('packing-pack-decrement');
  static const packIncrementKey = Key('packing-pack-increment');

  @override
  State<ProductQuantitySheet> createState() => _ProductQuantitySheetState();
}

class _ProductQuantitySheetState extends State<ProductQuantitySheet> {
  late int _quantity;

  int get _maxQuantity => widget.stockQuantity?.clamp(0, 999) ?? 999;

  int? get _packSize {
    final size = widget.itemsPerCarton;
    return size != null && size >= 2 ? size : null;
  }

  bool get _valid => _quantity >= 0 && _quantity <= _maxQuantity;

  @override
  void initState() {
    super.initState();
    _quantity = widget.initialQuantity.clamp(0, 999);
  }

  void _changeBy(int delta) {
    final next = _quantity + delta;
    if (next < 0 || next > _maxQuantity) return;
    setState(() => _quantity = next);
  }

  @override
  Widget build(BuildContext context) {
    final packSize = _packSize;
    final label = widget.packLabel.trim().isEmpty
        ? 'Carton'
        : widget.packLabel.trim();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: AppPalette.of(context).borderDefault,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              widget.productName,
              style: AppTypography.h4(color: AppPalette.of(context).textInk),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Choose how many pieces to keep in your cart.',
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            _QuantityChoiceRow(
              title: 'Item',
              subtitle: widget.unitLabel.trim().isEmpty
                  ? 'Adds or removes 1 piece'
                  : '${widget.unitLabel} · adds or removes 1 piece',
              value: _quantity,
              decrementKey: ProductQuantitySheet.itemDecrementKey,
              incrementKey: ProductQuantitySheet.itemIncrementKey,
              onDecrement: _quantity > 0 ? () => _changeBy(-1) : null,
              onIncrement: _quantity < _maxQuantity ? () => _changeBy(1) : null,
            ),
            if (packSize != null) ...[
              const SizedBox(height: AppSpacing.md),
              _QuantityChoiceRow(
                title: label,
                subtitle: '$packSize items per ${label.toLowerCase()}',
                value: _quantity ~/ packSize,
                decrementKey: ProductQuantitySheet.packDecrementKey,
                incrementKey: ProductQuantitySheet.packIncrementKey,
                onDecrement: _quantity >= packSize
                    ? () => _changeBy(-packSize)
                    : null,
                onIncrement: _quantity + packSize <= _maxQuantity
                    ? () => _changeBy(packSize)
                    : null,
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppPalette.of(context).pageBackgroundCool,
                borderRadius: AppRadius.smRadius,
                border: Border.all(color: AppPalette.of(context).borderDefault),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$_quantity ${_quantity == 1 ? 'piece' : 'pieces'} selected',
                    style: AppTypography.bodySemibold(
                      color: _valid
                          ? AppPalette.of(context).brandDark
                          : AppPalette.of(context).danger,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.stockQuantity == null
                        ? 'Final availability will be checked when you update the cart.'
                        : '$_maxQuantity pieces available in stock.',
                    style: AppTypography.caption(
                      color: AppPalette.of(context).textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: _quantity <= 0
                  ? 'Remove from cart'
                  : widget.initialQuantity > 0
                  ? 'Update cart'
                  : 'Add to cart',
              variant: _quantity <= 0
                  ? AppButtonVariant.destructive
                  : AppButtonVariant.primary,
              borderRadius: AppRadius.smRadius,
              onPressed: !_valid || _quantity == widget.initialQuantity
                  ? null
                  : () => Navigator.of(context).pop(_quantity),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

class _QuantityChoiceRow extends StatelessWidget {
  const _QuantityChoiceRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.decrementKey,
    required this.incrementKey,
    this.onDecrement,
    this.onIncrement,
  });

  final String title;
  final String subtitle;
  final int value;
  final Key decrementKey;
  final Key incrementKey;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: AppRadius.smRadius,
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTypography.caption(
                    color: AppPalette.of(context).textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          _RoundQuantityButton(
            buttonKey: decrementKey,
            icon: Icons.remove,
            onPressed: onDecrement,
          ),
          SizedBox(
            width: 42,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTypography.bodySemibold(
                color: AppPalette.of(context).textPrimary,
              ),
            ),
          ),
          _RoundQuantityButton(
            buttonKey: incrementKey,
            icon: Icons.add,
            onPressed: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _RoundQuantityButton extends StatelessWidget {
  const _RoundQuantityButton({
    required this.buttonKey,
    required this.icon,
    this.onPressed,
  });

  final Key buttonKey;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filledTonal(
      key: buttonKey,
      onPressed: onPressed,
      icon: Icon(icon, size: 18),
      visualDensity: VisualDensity.compact,
      style: IconButton.styleFrom(
        foregroundColor: AppPalette.of(context).brandDark,
        disabledForegroundColor: AppPalette.of(context).textTertiary,
      ),
    );
  }
}
