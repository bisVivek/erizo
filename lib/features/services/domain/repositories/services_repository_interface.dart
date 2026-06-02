import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_category_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_inquiry_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_review_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_registration_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_model.dart';
import 'package:sixam_mart/interfaces/repository_interface.dart';

abstract class ServicesRepositoryInterface extends RepositoryInterface {
  Future<List<ServiceCategoryModel>?> getCategories();
  Future<List<ServiceVendorModel>?> getTopVendors();
  Future<ServiceVendorListModel?> getVendors({
    required int categoryId,
    String search,
    String area,
    String sortBy,
    required String latitude,
    required String longitude,
    int offset,
  });
  Future<ServiceVendorModel?> getVendorDetails(int vendorId);
  Future<ResponseModel> submitReview(ServiceReviewBodyModel body);
  Future<ResponseModel> submitInquiry(ServiceInquiryBodyModel body);
  Future<ResponseModel> registerServiceVendor(ServiceVendorRegistrationBodyModel body);
}
