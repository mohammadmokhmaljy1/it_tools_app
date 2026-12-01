import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:it_tools_app/features/checkout/data/repositories/fake_checkout_repository.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';
import 'package:it_tools_app/features/checkout/domain/repositories/checkout_repository.dart';
import 'package:it_tools_app/features/checkout/presentation/providers/checkout_providers.dart';
import 'package:it_tools_app/features/orders/domain/entities/order_entities.dart';

class CheckoutController extends ChangeNotifier {
  final CheckoutRepository _repository;

  CheckoutController(this._repository) {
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
  String? _couponCode;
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

  bool get isPickupOnly => _options?.pickupOnly ?? false;
  String get pickupStore => _options?.pickupStore ?? 'الجميلية، حلب';
  List<Governorate> get governorates =>
      _options?.governorates ?? FakeCheckoutRepository.syrianGovernorates;

  Governorate get activeGovernorate {
    final govId = _selectedAddress?.governorateId ?? 'aleppo';
    return governorates.firstWhere(
      (g) => g.id == govId,
      orElse: () => governorates.first,
    );
  }

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _options = await _repository.getOptions();
      if (_options!.pickupOnly) {
        _deliveryMethod = DeliveryMethod.pickup;
      }
      await _refreshPreview();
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
    await _refreshPreview();
    notifyListeners();
  }

  void setPaymentCurrency(PaymentCurrency currency) {
    if (_paymentCurrency == currency) return;
    _paymentCurrency = currency;
    notifyListeners();
  }

  Future<void> selectAddress(Address address) async {
    _selectedAddress = address;
    await _refreshPreview();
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
    await _refreshPreview();
    notifyListeners();
  }

  Future<void> addNewAddress(Address address) async {
    _savedAddresses = [..._savedAddresses, address];
    _selectedAddress = address;
    await _refreshPreview();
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
    } catch (_) {
      _errorMessage = 'تعذّر تأكيد الطلب، يرجى المحاولة مرة أخرى';
      return null;
    } finally {
      _isPlacing = false;
      notifyListeners();
    }
  }
}

final checkoutControllerProvider = Provider.autoDispose<CheckoutController>((
  ref,
) {
  final repo = ref.watch(checkoutRepositoryProvider);
  final controller = CheckoutController(repo);
  ref.onDispose(controller.dispose);
  return controller;
});
