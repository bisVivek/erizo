import 'package:sixam_mart/features/services/domain/models/service_category_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_model.dart';

abstract class ServicesServiceInterface {
  Future<List<ServiceCategoryModel>?> getCategories();
  Future<List<ServiceVendorModel>?> getTopVendors();
  Future<ServiceVendorListModel?> getVendors({
    required int categoryId,
    String search,
    String sortBy,
    required String latitude,
    required String longitude,
    int offset,
  });
  Future<ServiceVendorModel?> getVendorDetails(int vendorId);
}
