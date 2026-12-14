import 'package:it_tools_app/core/utils/result.dart';
import 'package:it_tools_app/features/checkout/domain/entities/checkout_entities.dart';

abstract class AddressesRepository {
  Future<Result<List<Address>>> list();

  Future<Result<Address>> create({
    required String label,
    required Governorate governorate,
    required String area,
    required String streetDetails,
    required String phone,
    required bool isDefault,
  });

  Future<Result<Address>> update({
    required String id,
    required String label,
    required Governorate governorate,
    required String area,
    required String streetDetails,
    required String phone,
    required bool isDefault,
  });

  Future<Result<void>> delete(String id);

  Future<Result<List<Address>>> setDefault(String id);
}
