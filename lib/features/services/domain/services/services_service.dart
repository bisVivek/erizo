import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_category_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_inquiry_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_review_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_registration_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_model.dart';
import 'package:sixam_mart/features/services/domain/repositories/services_repository_interface.dart';
import 'package:sixam_mart/features/services/domain/services/services_service_interface.dart';

class ServicesService implements ServicesServiceInterface {
  final ServicesRepositoryInterface servicesRepositoryInterface;
  ServicesService({required this.servicesRepositoryInterface});

  @override
  Future<List<ServiceCategoryModel>?> getCategories() {
    return servicesRepositoryInterface.getCategories();
  }

  @override
  Future<List<ServiceVendorModel>?> getTopVendors() {
    return servicesRepositoryInterface.getTopVendors();
  }

  @override
  Future<ResponseModel> submitReview(ServiceReviewBodyModel body) {
    return servicesRepositoryInterface.submitReview(body);
  }

  @override
  Future<ResponseModel> submitInquiry(ServiceInquiryBodyModel body) {
    return servicesRepositoryInterface.submitInquiry(body);
  }

  @override
  Future<ResponseModel> registerServiceVendor(ServiceVendorRegistrationBodyModel body) {
    return servicesRepositoryInterface.registerServiceVendor(body);
  }

  @override
  Future<ServiceVendorListModel?> getVendors({
    required int categoryId,
    String search = '',
    String area = '',
    String sortBy = 'rating',
    required String latitude,
    required String longitude,
    int offset = 1,
  }) {
    return servicesRepositoryInterface.getVendors(
      categoryId: categoryId,
      search: search,
      area: area,
      sortBy: sortBy,
      latitude: latitude,
      longitude: longitude,
      offset: offset,
    );
  }

  @override
  Future<ServiceVendorModel?> getVendorDetails(int vendorId) {
    return servicesRepositoryInterface.getVendorDetails(vendorId);
  }
}
