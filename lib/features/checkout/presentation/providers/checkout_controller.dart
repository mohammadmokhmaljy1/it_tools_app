import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/checkout/data/datasources/checkout_remote_datasource.dart';
import 'package:it_tools_app/features/checkout/data/repositories/api_checkout_repository.dart';
import 'package:it_tools_app/features/checkout/data/repositories/fake_checkout_repository.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';

class CheckoutController extends ChangeNotifier {
  final CheckoutRepository _repository;

  CheckoutController(this._repository, {String? initialCouponCode})
    : _couponCode = initialCouponCode {
    initialize();
  }

  CheckoutOptions? _options;
  CheckoutPreview? _preview;
  DeliveryMethod _deliveryMethod = DeliveryMethod.shipping;
  PaymentCurrency _paymentCurrency = PaymentCurrency.usd;
  List<Address> _savedAddresses = List<Address>.from(
    FakeCheckoutRepository.defaultAddresses,
  );
  Address? _selectedAddress = FakeCheckoutRepository.defaultAddresses.first;
  final String? _couponCode;
  bool _forcedPickupOnly = false;
  bool _shouldReturnToCart = false;
  bool _isLoading = false;
  bool _isPlacing = false;
  String? _errorMessage;

  CheckoutOptions? get options => _options;
  CheckoutPreview? get preview => _preview;
  DeliveryMethod get deliveryMethod => _deliveryMethod;
  PaymentCurrency get paymentCurrency => _paymentCurrency;
  List<Address> get savedAddresses =>
      List<Address>.unmodifiable(_savedAddresses);
  Address? get selectedAddress => _selectedAddress;
  bool get isLoading => _isLoading;
  bool get isPlacing => _isPlacing;
  String? get errorMessage => _errorMessage;
  bool get shouldReturnToCart => _shouldReturnToCart;

  bool get isPickupOnly => _forcedPickupOnly || (_options?.pickupOnly ?? false);
  String get pickupStore => _options?.pickupStore ?? 'الجميلية، حلب';
  List<Governorate> get governorates =>
      (_options?.governorates.isNotEmpty ?? false)
      ? _options!.governorates
      : FakeCheckoutRepository.syrianGovernorates;

  Governorate get activeGovernorate {
    final govId = _selectedAddress?.governorateId ?? 'aleppo';
    return governorates.firstWhere(
      (g) => g.id == govId,
      orElse: () => governorates.first,
    );
  }

  void onCartChanged() {
    final repo = _repository;
    if (repo is ApiCheckoutRepository) {
      repo.regenerateIdempotencyKey();
    }
    _refreshPreview().then((_) => notifyListeners());
  }

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    _shouldReturnToCart = false;
    notifyListeners();

    try {
      _options = await _repository.getOptions();
      if (_options!.pickupOnly) {
        _deliveryMethod = DeliveryMethod.pickup;
      }
      await _refreshPreview();
    } on CheckoutApiException catch (e) {
      _handleCheckoutException(e);
    } catch (_) {
      _errorMessage = 'تعذّر تحميل بيانات إتمام الطلب';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setDeliveryMethod(DeliveryMethod method) async {
    if (isPickupOnly && method == DeliveryMethod.shipping) return;
    if (_deliveryMethod == method) return;
    _deliveryMethod = method;
    _errorMessage = null;
    try {
      await _refreshPreview();
    } on CheckoutApiException catch (e) {
      _handleCheckoutException(e);
    }
    notifyListeners();
  }

  void setPaymentCurrency(PaymentCurrency currency) {
    if (_paymentCurrency == currency) return;
    _paymentCurrency = currency;
    notifyListeners();
  }

  Future<void> selectAddress(Address address) async {
    _selectedAddress = address;
    _errorMessage = null;
    try {
      await _refreshPreview();
    } on CheckoutApiException catch (e) {
      _handleCheckoutException(e);
    }
    notifyListeners();
  }

  Future<void> selectGovernorateByName(String governorateName) async {
    final gov = governorates.firstWhere(
      (g) => g.name == governorateName,
      orElse: () => governorates.first,
    );
    final current = _selectedAddress;
    _selectedAddress = Address(
      id: current?.id ?? 'addr-custom',
      label: current?.label ?? 'عنوان التوصيل',
      governorateId: gov.id,
      governorateName: gov.name,
      details: current?.details ?? '',
      phone: current?.phone ?? '',
      isDefault: current?.isDefault ?? true,
    );
    _errorMessage = null;
    try {
      await _refreshPreview();
    } on CheckoutApiException catch (e) {
      _handleCheckoutException(e);
    }
    notifyListeners();
  }

  Future<void> addNewAddress(Address address) async {
    _savedAddresses = [..._savedAddresses, address];
    _selectedAddress = address;
    _errorMessage = null;
    try {
      await _refreshPreview();
    } on CheckoutApiException catch (e) {
      _handleCheckoutException(e);
    }
    notifyListeners();
  }

  void clearAddresses() {
    _savedAddresses = [];
    _selectedAddress = null;
    notifyListeners();
  }

  Future<void> _refreshPreview() async {
    _preview = await _repository.preview(
      deliveryMethod: _deliveryMethod,
      governorateId: _deliveryMethod == DeliveryMethod.shipping
          ? activeGovernorate.id
          : null,
      couponCode: _couponCode,
    );
  }

  Future<Order?> placeOrder({String? notes}) async {
    if (_isPlacing) return null;
    _isPlacing = true;
    _errorMessage = null;
    _shouldReturnToCart = false;
    notifyListeners();

    try {
      final order = await _repository.placeOrder(
        PlaceOrderRequest(
          deliveryMethod: _deliveryMethod,
          addressId: _deliveryMethod == DeliveryMethod.shipping
              ? _selectedAddress?.id
              : null,
          governorateId: _deliveryMethod == DeliveryMethod.shipping
              ? activeGovernorate.id
              : null,
          paymentCurrency: _paymentCurrency,
          notes: notes,
          couponCode: _couponCode,
        ),
      );
      return order;
    } on CheckoutApiException catch (e) {
      _handleCheckoutException(e);
      return null;
    } catch (_) {
      _errorMessage = 'تعذّر تأكيد الطلب، يرجى المحاولة مرة أخرى';
      return null;
    } finally {
      _isPlacing = false;
      notifyListeners();
    }
  }

  void _handleCheckoutException(CheckoutApiException error) {
    switch (error.code) {
      case 'PICKUP_ONLY':
        _forcedPickupOnly = true;
        _deliveryMethod = DeliveryMethod.pickup;
        _errorMessage = 'الشحن غير متاح حالياً، يتوفر الاستلام من المتجر فقط';
        _refreshPreview().then((_) => notifyListeners());
        break;
      case 'OPEN_ORDERS_LIMIT':
        _errorMessage = 'عندك 3 طلبات مفتوحة، استلم أو ألغِ واحد منها أولاً';
        break;
      case 'INSUFFICIENT_STOCK':
        _shouldReturnToCart = true;
        _errorMessage =
            'نعتذر، تغيّرت الكمية المتوفرة لأحد المنتجات — يرجى مراجعة السلة';
        break;
      case 'CART_CHANGED':
        _shouldReturnToCart = true;
        _errorMessage =
            'تغيّرت أسعار أو عروض بعض المنتجات في السلة — يرجى المراجعة';
        break;
      default:
        _errorMessage = error.message;
    }
  }
}

final checkoutControllerProvider = Provider.autoDispose<CheckoutController>((
  ref,
) {
  final repo = ref.watch(checkoutRepositoryProvider);
  final cartCtrl = ref.watch(cartControllerProvider);
  final controller = CheckoutController(
    repo,
    initialCouponCode: cartCtrl.cart.coupon?.code,
  );
  ref.onDispose(controller.dispose);
  return controller;
});
