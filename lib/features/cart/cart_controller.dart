import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '../../core/network/api_exception.dart';
import 'data/cart_api.dart';
import 'data/cart_mock_data.dart';
import 'models/cart_models.dart';

/// Cart state for Home / Catalog / Search / Product Detail / Cart tab.
///
/// Guests use local in-memory lines. Authenticated users sync with
/// `GET/POST/PATCH/DELETE /api/v1/cart`.
class CartController extends ChangeNotifier {
  CartController({
    CartApi? api,
    bool Function()? isAuthenticated,
    double Function()? freeDeliveryMinAmount,
    double Function()? deliveryCharges,
    double Function()? taxPercent,
    CartDemoMode initialMode = CartDemoMode.empty,
  }) : _api = api,
       _isAuthenticated = isAuthenticated ?? (() => false),
       _freeDeliveryMinAmount =
           freeDeliveryMinAmount ?? (() => CartMockData.freeDeliveryMinAmount),
       _deliveryCharges =
           deliveryCharges ?? (() => CartMockData.deliveryCharges),
       _taxPercent = taxPercent ?? (() => CartMockData.taxPercent) {
    if (initialMode != CartDemoMode.empty) {
      applyDemoMode(initialMode, notify: false);
    }
  }

  final CartApi? _api;
  final bool Function() _isAuthenticated;
  final double Function() _freeDeliveryMinAmount;
  final double Function() _deliveryCharges;
  final double Function() _taxPercent;

  final List<CartLine> _items = [];

  /// Guest lines still to be merged into the server cart.
  final List<CartLine> _unsynced = [];
  Future<String?>? _merging;
  CartDemoMode _demoMode = CartDemoMode.empty;
  bool _syncing = false;
  String? _syncError;
  double? _serverSubtotal;
  double? _serverDeliveryCharges;
  double? _serverTaxPercent;
  double? _serverTaxAmount;
  double? _serverGrandTotal;
  bool? _serverFreeDeliveryApplied;
  double? _serverFreeDeliveryMinAmount;

  List<CartLine> get items => List.unmodifiable(_items);

  CartDemoMode get demoMode => _demoMode;

  bool get isSyncing => _syncing;

  String? get syncError => _syncError;

  bool get isEmpty => _items.isEmpty;

  bool get hasBlockingErrors => _items.any((i) => i.hasStockIssue);

  bool get usesServer => _api != null && _isAuthenticated();

  double get freeDeliveryMinAmount {
    if (_serverFreeDeliveryMinAmount != null && usesServer) {
      return _serverFreeDeliveryMinAmount!;
    }
    return _freeDeliveryMinAmount();
  }

  double get standardDeliveryCharges => _deliveryCharges();

  /// Badge / items_count — sum of quantities for lines that still count.
  int get itemsCount {
    var total = 0;
    for (final item in _items) {
      if (item.status == CartLineStatus.unavailable) continue;
      total += item.quantity;
    }
    return total;
  }

  /// Subtotal excluding unavailable lines.
  double get subtotal {
    if (_serverSubtotal != null && usesServer) {
      return _serverSubtotal!;
    }
    var sum = 0.0;
    for (final item in _items) {
      if (item.status == CartLineStatus.unavailable) continue;
      sum += item.lineTotal;
    }
    return sum;
  }

  int get chargeableItemCount {
    var total = 0;
    for (final item in _items) {
      if (item.status == CartLineStatus.unavailable) continue;
      total += item.quantity;
    }
    return total;
  }

  double get taxPercent {
    if (_serverTaxPercent != null && usesServer) {
      return _serverTaxPercent!;
    }
    return _taxPercent();
  }

  /// Tax on items plus delivery. Logged-in carts use the server amount.
  double get taxAmount {
    if (_serverTaxAmount != null && usesServer) {
      return _serverTaxAmount!;
    }
    return roundMoney((subtotal + deliveryFee) * taxPercent / 100);
  }

  double get freeDeliveryRemaining {
    final left = freeDeliveryMinAmount - subtotal;
    return left < 0 ? 0 : left;
  }

  double get freeDeliveryProgress {
    final min = freeDeliveryMinAmount;
    if (min <= 0) return 1;
    return (subtotal / min).clamp(0.0, 1.0);
  }

  bool get freeDeliveryUnlocked => freeDeliveryRemaining <= 0 && subtotal > 0;

  /// Delivery fee applied at checkout (0 when free-delivery threshold is met).
  double get deliveryFee {
    if (_serverDeliveryCharges != null && usesServer) {
      return _serverDeliveryCharges!;
    }
    if (subtotal <= 0) return 0;
    return freeDeliveryUnlocked ? 0 : standardDeliveryCharges;
  }

  bool get deliveryIsFree {
    if (_serverFreeDeliveryApplied != null && usesServer) {
      return _serverFreeDeliveryApplied!;
    }
    return subtotal > 0 && freeDeliveryUnlocked;
  }

  /// Subtotal + delivery + tax. Logged-in carts use the server grand total.
  double get checkoutTotal {
    if (_serverGrandTotal != null && usesServer) {
      return _serverGrandTotal!;
    }
    return roundMoney(subtotal + deliveryFee + taxAmount);
  }

  /// Settings callbacks are read live; notify listeners when they change.
  ///
  /// Schedules the notify after the current frame when called during build
  /// (e.g. Riverpod settings listeners firing from a child `ref.watch`).
  void refreshPricingFromSettings() {
    final phase = SchedulerBinding.instance.schedulerPhase;
    final duringBuild =
        phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.midFrameMicrotasks;
    if (duringBuild) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (hasListeners) notifyListeners();
      });
      return;
    }
    notifyListeners();
  }

  int quantityFor(String productId) {
    final match = _items.where((i) => i.productId == productId);
    if (match.isEmpty) return 0;
    return match.first.quantity;
  }

  CartLine? _lineForProduct(String productId) {
    for (final item in _items) {
      if (item.productId == productId) return item;
    }
    return null;
  }

  /// QA helper — seeds mock cart scenarios.
  void applyDemoMode(CartDemoMode mode, {bool notify = true}) {
    _demoMode = mode;
    _clearServerTotals();
    _syncError = null;
    _items
      ..clear()
      ..addAll(switch (mode) {
        CartDemoMode.empty => const <CartLine>[],
        CartDemoMode.filled => CartMockData.filledItems(),
        CartDemoMode.stockErrors => CartMockData.stockErrorItems(),
      });
    if (notify) notifyListeners();
  }

  void resetLocal() {
    _items.clear();
    _unsynced.clear();
    _demoMode = CartDemoMode.empty;
    _clearServerTotals();
    _syncError = null;
    _syncing = false;
    notifyListeners();
  }

  /// Pull server cart after login / shell open.
  Future<void> refresh() async {
    if (!usesServer) return;
    final api = _api;
    if (api == null) return;

    _syncing = true;
    _syncError = null;
    notifyListeners();

    final mergeError = await _mergeUnsynced();
    try {
      final snapshot = await api.fetchCart();
      _applySnapshot(snapshot);
      _syncError = mergeError;
    } on ApiException catch (error) {
      _showUnsyncedOnly();
      _syncError = error.displayMessage;
    } catch (_) {
      _showUnsyncedOnly();
      _syncError = 'Could not load cart. Please try again.';
    }
    _syncing = false;
    notifyListeners();
  }

  /// Drops cached server prices after the account or its verification changes.
  Future<void> reloadPrices() async {
    if (!usesServer) return;
    _items.clear();
    _clearServerTotals();
    _syncDemoMode();
    notifyListeners();
    await refresh();
  }

  /// Merge any guest-local lines into the server cart, then refresh. Lines the
  /// server does not accept stay in the cart and are retried on refresh.
  Future<void> onAuthenticated() async {
    if (!usesServer) return;
    for (final line in _items) {
      if (line.id.startsWith('local-') && line.quantity > 0) {
        _dropUnsynced(line.productId);
        _unsynced.add(line);
      }
    }
    await refresh();
  }

  /// Shared so that overlapping refreshes never add the same line twice.
  Future<String?> _mergeUnsynced() {
    if (_unsynced.isEmpty) return Future.value();
    return _merging ??= _addUnsynced().whenComplete(() => _merging = null);
  }

  /// Returns the last failure; one rejected line does not stop the others.
  Future<String?> _addUnsynced() async {
    String? failure;
    for (final line in List<CartLine>.from(_unsynced)) {
      // Removed or cleared while earlier lines were being sent.
      if (!_unsynced.contains(line)) continue;
      try {
        await _api!.addItem(productId: line.productId, quantity: line.quantity);
        _unsynced.remove(line);
      } on ApiException catch (error) {
        failure = error.displayMessage;
      } catch (_) {
        failure = 'Could not sync cart. Please try again.';
      }
    }
    return failure;
  }

  void _dropUnsynced(String productId) {
    _unsynced.removeWhere((line) => line.productId == productId);
  }

  CartLine? _unsyncedLine(String productId) {
    for (final line in _unsynced) {
      if (line.productId == productId) return line;
    }
    return null;
  }

  Iterable<CartLine> _notAddedLines(Iterable<CartLine> serverLines) {
    final onServer = {for (final line in serverLines) line.productId};
    return [
      for (final line in _unsynced)
        if (!onServer.contains(line.productId))
          line.copyWith(status: CartLineStatus.notAdded),
    ];
  }

  void _showUnsyncedOnly() {
    if (_unsynced.isEmpty && !_items.any((i) => i.id.startsWith('local-'))) {
      return;
    }
    _items
      ..clear()
      ..addAll(_notAddedLines(const []));
    _clearServerTotals();
    _syncDemoMode();
  }

  Future<void> clear() async {
    if (!usesServer) {
      resetLocal();
      return;
    }
    final api = _api;
    if (api == null) return;
    _unsynced.clear();
    try {
      final snapshot = await api.clearCart();
      _applySnapshot(snapshot);
      notifyListeners();
    } on ApiException catch (error) {
      _syncError = error.displayMessage;
      notifyListeners();
      rethrow;
    }
  }

  /// Add or set absolute quantity from product cards / detail.
  /// Returns a stock/API message when rejected, otherwise null.
  Future<String?> setQuantity({
    required String productId,
    required String name,
    required double unitPrice,
    double? originalUnitPrice,
    required String imageAsset,
    required int quantity,
    String unitLabel = 'unit',
    String? sku,
    int? maxStock,
    int? itemsPerCarton,
    String? packLabel,
  }) async {
    final nextQty = quantity.clamp(0, 999);
    if (maxStock != null && nextQty > maxStock) {
      return 'Only $maxStock pieces of $name are available.';
    }

    if (!usesServer) {
      return _setQuantityLocal(
        productId: productId,
        name: name,
        unitPrice: unitPrice,
        originalUnitPrice: originalUnitPrice,
        imageAsset: imageAsset,
        quantity: nextQty,
        unitLabel: unitLabel,
        sku: sku,
        maxStock: maxStock,
        itemsPerCarton: itemsPerCarton,
        packLabel: packLabel,
      );
    }

    final api = _api!;
    var existing = _lineForProduct(productId);
    if (existing?.isNotAdded == true) {
      if (nextQty <= 0) {
        _removeNotAdded(productId);
        return null;
      }
      existing = null;
    }
    try {
      if (nextQty <= 0) {
        if (existing == null) return null;
        final snapshot = await api.removeItem(existing.id);
        _applySnapshot(snapshot);
        notifyListeners();
        return null;
      }

      final CartSnapshot snapshot;
      if (existing != null) {
        snapshot = await api.updateItem(
          cartItemId: existing.id,
          quantity: nextQty,
        );
      } else {
        snapshot = await api.addItem(productId: productId, quantity: nextQty);
      }
      _dropUnsynced(productId);
      _applySnapshot(snapshot);
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      await refresh();
      return error.displayMessage;
    }
  }

  Future<String?> incrementProduct({
    required String productId,
    required String name,
    required double unitPrice,
    double? originalUnitPrice,
    required String imageAsset,
    String unitLabel = 'unit',
    String? sku,
    int? maxStock,
    int? itemsPerCarton,
    String? packLabel,
  }) async {
    if (!usesServer) {
      final current = quantityFor(productId);
      return _setQuantityLocal(
        productId: productId,
        name: name,
        unitPrice: unitPrice,
        originalUnitPrice: originalUnitPrice,
        imageAsset: imageAsset,
        quantity: current + 1,
        unitLabel: unitLabel,
        sku: sku,
        maxStock: maxStock,
        itemsPerCarton: itemsPerCarton,
        packLabel: packLabel,
      );
    }

    try {
      final current = quantityFor(productId);
      if (maxStock != null && current + 1 > maxStock) {
        return 'Only $maxStock pieces of $name are available.';
      }
      // A line that never reached the server is sent in full.
      final waiting = _unsyncedLine(productId)?.quantity ?? 0;
      final snapshot = await _api!.addItem(
        productId: productId,
        quantity: waiting + 1,
      );
      _dropUnsynced(productId);
      _applySnapshot(snapshot);
      notifyListeners();
      return null;
    } on ApiException catch (error) {
      return error.displayMessage;
    }
  }

  Future<void> decrementProduct(String productId) async {
    final existing = _lineForProduct(productId);
    if (existing == null) return;
    final next = existing.quantity - 1;

    if (!usesServer) {
      _setQuantityLocal(
        productId: existing.productId,
        name: existing.name,
        unitPrice: existing.unitPrice,
        originalUnitPrice: existing.originalUnitPrice,
        imageAsset: existing.imageAsset,
        quantity: next,
        unitLabel: existing.unitLabel,
        sku: existing.sku,
        maxStock: existing.availableStock,
      );
      return;
    }

    if (existing.isNotAdded) {
      if (next <= 0) _removeNotAdded(productId);
      return;
    }

    try {
      if (next <= 0) {
        final snapshot = await _api!.removeItem(existing.id);
        _applySnapshot(snapshot);
      } else {
        final snapshot = await _api!.updateItem(
          cartItemId: existing.id,
          quantity: next,
        );
        _applySnapshot(snapshot);
      }
      notifyListeners();
    } on ApiException {
      // Keep prior state; caller may toast via updateLineQuantity path.
    }
  }

  Future<String?> updateLineQuantity(String lineId, int quantity) async {
    final index = _items.indexWhere((i) => i.id == lineId);
    if (index < 0) return null;
    final item = _items[index];
    if (item.isUnavailable) return null;

    return setQuantity(
      productId: item.productId,
      name: item.name,
      unitPrice: item.unitPrice,
      originalUnitPrice: item.originalUnitPrice,
      imageAsset: item.imageAsset,
      quantity: quantity,
      unitLabel: item.unitLabel,
      sku: item.sku,
      maxStock: item.availableStock,
      itemsPerCarton: item.itemsPerCarton,
      packLabel: item.packLabel,
    );
  }

  Future<void> removeLine(String lineId) async {
    final index = _items.indexWhere((i) => i.id == lineId);
    if (index < 0) return;

    if (!usesServer) {
      _items.removeAt(index);
      _syncDemoMode();
      notifyListeners();
      return;
    }

    if (_items[index].isNotAdded) {
      _removeNotAdded(_items[index].productId);
      return;
    }

    try {
      final snapshot = await _api!.removeItem(lineId);
      _applySnapshot(snapshot);
      notifyListeners();
    } on ApiException catch (error) {
      _syncError = error.displayMessage;
      notifyListeners();
    }
  }

  void _removeNotAdded(String productId) {
    _dropUnsynced(productId);
    _items.removeWhere((i) => i.productId == productId && i.isNotAdded);
    _syncDemoMode();
    notifyListeners();
  }

  void _applySnapshot(CartSnapshot snapshot) {
    _items
      ..clear()
      ..addAll(snapshot.items)
      ..addAll(_notAddedLines(snapshot.items));
    _serverSubtotal = snapshot.subtotal;
    _serverDeliveryCharges = snapshot.deliveryCharges;
    _serverTaxPercent = snapshot.taxPercent;
    _serverTaxAmount = snapshot.taxAmount;
    _serverGrandTotal = snapshot.grandTotal;
    _serverFreeDeliveryApplied = snapshot.freeDeliveryApplied;
    _serverFreeDeliveryMinAmount = snapshot.freeDeliveryMinAmount;
    _syncError = null;
    _syncDemoMode();
  }

  void _clearServerTotals() {
    _serverSubtotal = null;
    _serverDeliveryCharges = null;
    _serverTaxPercent = null;
    _serverTaxAmount = null;
    _serverGrandTotal = null;
    _serverFreeDeliveryApplied = null;
    _serverFreeDeliveryMinAmount = null;
  }

  String? _setQuantityLocal({
    required String productId,
    required String name,
    required double unitPrice,
    double? originalUnitPrice,
    required String imageAsset,
    required int quantity,
    String unitLabel = 'unit',
    String? sku,
    int? maxStock,
    int? itemsPerCarton,
    String? packLabel,
  }) {
    final nextQty = quantity.clamp(0, 999);

    if (maxStock != null && nextQty > maxStock) {
      return 'Only $maxStock pieces of $name are available.';
    }

    final index = _items.indexWhere((i) => i.productId == productId);

    if (nextQty <= 0) {
      if (index >= 0) {
        _items.removeAt(index);
        _clearServerTotals();
        _syncDemoMode();
        notifyListeners();
      }
      return null;
    }

    if (index >= 0) {
      final existing = _items[index];
      _items[index] = existing.copyWith(
        quantity: nextQty,
        name: name,
        unitPrice: unitPrice,
        originalUnitPrice: originalUnitPrice,
        clearOriginalUnitPrice: originalUnitPrice == null,
        imageAsset: imageAsset,
        unitLabel: unitLabel,
        sku: sku ?? existing.sku,
        status: CartLineStatus.ok,
        availableStock: maxStock,
        itemsPerCarton: itemsPerCarton,
        packLabel: packLabel,
        clearAvailableStock: maxStock == null,
        clearPacking: itemsPerCarton == null,
      );
    } else {
      _items.add(
        CartLine(
          id: 'local-$productId',
          productId: productId,
          name: name,
          unitPrice: unitPrice,
          originalUnitPrice: originalUnitPrice,
          quantity: nextQty,
          imageAsset: imageAsset,
          unitLabel: unitLabel,
          sku: sku,
          status: CartLineStatus.ok,
          availableStock: maxStock,
          itemsPerCarton: itemsPerCarton,
          packLabel: packLabel,
        ),
      );
    }

    _clearServerTotals();
    _syncDemoMode();
    notifyListeners();
    return null;
  }

  void _syncDemoMode() {
    if (_items.isEmpty) {
      _demoMode = CartDemoMode.empty;
    } else if (_items.any((i) => i.hasStockIssue)) {
      _demoMode = CartDemoMode.stockErrors;
    } else {
      _demoMode = CartDemoMode.filled;
    }
  }
}

/// Provides [CartController] to the widget tree via [InheritedNotifier].
class CartScope extends InheritedNotifier<CartController> {
  const CartScope({
    super.key,
    required CartController controller,
    required super.child,
  }) : super(notifier: controller);

  static CartController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<CartScope>();
    assert(scope != null, 'CartScope not found in widget tree');
    return scope!.notifier!;
  }

  static CartController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<CartScope>()?.notifier;
  }
}
