import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:it_tools_app/core/errors/failure.dart';
import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/addresses/domain/repositories/addresses_repository.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';

const List<Governorate> syrianGovernorates = [
  Governorate(id: 'aleppo', name: 'حلب', shippingFee: 2.50),
  Governorate(id: 'damascus', name: 'دمشق', shippingFee: 4.00),
  Governorate(id: 'rif_dimashq', name: 'ريف دمشق', shippingFee: 4.50),
  Governorate(id: 'homs', name: 'حمص', shippingFee: 3.50),
  Governorate(id: 'hama', name: 'حماة', shippingFee: 3.50),
  Governorate(id: 'latakia', name: 'اللاذقية', shippingFee: 4.00),
  Governorate(id: 'tartus', name: 'طرطوس', shippingFee: 4.00),
  Governorate(id: 'idlib', name: 'إدلب', shippingFee: 3.00),
  Governorate(id: 'deir_ez_zor', name: 'دير الزور', shippingFee: 5.50),
  Governorate(id: 'raqqa', name: 'الرقة', shippingFee: 5.00),
  Governorate(id: 'hasakah', name: 'الحسكة', shippingFee: 6.00),
  Governorate(id: 'daraa', name: 'درعا', shippingFee: 5.00),
  Governorate(id: 'sweida', name: 'السويداء', shippingFee: 5.00),
  Governorate(id: 'quneitra', name: 'القنيطرة', shippingFee: 5.50),
];

String composeAddressDetails(String area, String streetDetails) {
  final cleanArea = area.trim();
  final cleanStreet = streetDetails.trim();
  if (cleanArea.isEmpty) return cleanStreet;
  if (cleanStreet.isEmpty) return cleanArea;
  return '$cleanArea · $cleanStreet';
}

({String area, String streetDetails}) splitAddressDetails(String details) {
  final parts = details.split(' · ');
  if (parts.length < 2) {
    return (area: '', streetDetails: details.trim());
  }
  return (
    area: parts.first.trim(),
    streetDetails: parts.sublist(1).join(' · ').trim(),
  );
}

class FakeAddressesRepository implements AddressesRepository {
  final List<Address> _items = [];
  int _counter = 1;

  Address _copyWithDefault(Address item, bool value) {
    return Address(
      id: item.id,
      label: item.label,
      governorateId: item.governorateId,
      governorateName: item.governorateName,
      details: item.details,
      phone: item.phone,
      isDefault: value,
    );
  }

  @override
  Future<Result<List<Address>>> list() async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    return Success(List<Address>.unmodifiable(_items));
  }

  @override
  Future<Result<Address>> create({
    required String label,
    required Governorate governorate,
    required String area,
    required String streetDetails,
    required String phone,
    required bool isDefault,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final shouldBeDefault = _items.isEmpty || isDefault;
    if (shouldBeDefault) {
      for (var i = 0; i < _items.length; i++) {
        _items[i] = _copyWithDefault(_items[i], false);
      }
    }

    final created = Address(
      id: 'addr-${_counter++}',
      label: label.trim(),
      governorateId: governorate.id,
      governorateName: governorate.name,
      details: composeAddressDetails(area, streetDetails),
      phone: phone.trim(),
      isDefault: shouldBeDefault,
    );
    _items.add(created);
    return Success(created);
  }

  @override
  Future<Result<Address>> update({
    required String id,
    required String label,
    required Governorate governorate,
    required String area,
    required String streetDetails,
    required String phone,
    required bool isDefault,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final index = _items.indexWhere((a) => a.id == id);
    if (index < 0) {
      return const Error(NotFoundFailure(message: 'العنوان غير موجود'));
    }

    final onlyOneItem = _items.length == 1;
    final shouldBeDefault = onlyOneItem || isDefault;
    if (shouldBeDefault) {
      for (var i = 0; i < _items.length; i++) {
        _items[i] = _copyWithDefault(_items[i], false);
      }
    }

    final updated = Address(
      id: id,
      label: label.trim(),
      governorateId: governorate.id,
      governorateName: governorate.name,
      details: composeAddressDetails(area, streetDetails),
      phone: phone.trim(),
      isDefault: shouldBeDefault,
    );
    _items[index] = updated;

    if (_items.every((a) => !a.isDefault)) {
      _items[0] = _copyWithDefault(_items[0], true);
    }
    return Success(_items[index]);
  }

  @override
  Future<Result<void>> delete(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final index = _items.indexWhere((a) => a.id == id);
    if (index < 0) {
      return const Error(NotFoundFailure(message: 'العنوان غير موجود'));
    }
    final wasDefault = _items[index].isDefault;
    _items.removeAt(index);
    if (wasDefault && _items.isNotEmpty) {
      _items[0] = _copyWithDefault(_items[0], true);
    }
    return const Success(null);
  }

  @override
  Future<Result<List<Address>>> setDefault(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final exists = _items.any((a) => a.id == id);
    if (!exists) {
      return const Error(NotFoundFailure(message: 'العنوان غير موجود'));
    }
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _copyWithDefault(_items[i], _items[i].id == id);
    }
    return Success(List<Address>.unmodifiable(_items));
  }
}

final addressesRepositoryProvider = Provider<AddressesRepository>((ref) {
  return FakeAddressesRepository();
});

class AddressesController extends AsyncNotifier<List<Address>> {
  @override
  Future<List<Address>> build() async {
    final result = await ref.read(addressesRepositoryProvider).list();
    return switch (result) {
      Success<List<Address>>(:final data) => data,
      Error() => const [],
    };
  }

  Future<void> reload() async {
    final result = await ref.read(addressesRepositoryProvider).list();
    if (result case Success<List<Address>>(:final data)) {
      state = AsyncData(data);
    }
  }

  Future<void> setDefault(String id) async {
    final result = await ref.read(addressesRepositoryProvider).setDefault(id);
    if (result case Success<List<Address>>(:final data)) {
      state = AsyncData(data);
    }
  }

  Future<void> remove(String id) async {
    final result = await ref.read(addressesRepositoryProvider).delete(id);
    if (result is Success<void>) {
      await reload();
    }
  }
}

final addressesControllerProvider =
    AsyncNotifierProvider<AddressesController, List<Address>>(
      AddressesController.new,
    );
