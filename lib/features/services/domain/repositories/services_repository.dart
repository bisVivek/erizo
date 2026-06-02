import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_category_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_inquiry_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_review_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_registration_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_model.dart';
import 'package:sixam_mart/features/services/domain/repositories/services_repository_interface.dart';
import 'package:sixam_mart/util/app_constants.dart';

class ServicesRepository implements ServicesRepositoryInterface {
  final ApiClient apiClient;
  ServicesRepository({required this.apiClient});

  @override
  Future<List<ServiceCategoryModel>?> getCategories() async {
    List<ServiceCategoryModel>? categories;
    Response response = await apiClient.getData(AppConstants.servicesCategoriesUri);
    if (response.statusCode == 200 && response.body['status'] == true) {
      categories = [];
      if (response.body['categories'] != null) {
        response.body['categories'].forEach((category) {
          categories!.add(ServiceCategoryModel.fromJson(category));
        });
      }
    }
    return categories;
  }

  @override
  Future<List<ServiceVendorModel>?> getTopVendors() async {
    List<ServiceVendorModel>? vendors;
    Response response = await apiClient.getData(AppConstants.servicesTopUri);
    if (response.statusCode == 200 && response.body['status'] == true) {
      vendors = [];
      if (response.body['vendors'] != null) {
        response.body['vendors'].forEach((vendor) {
          vendors!.add(ServiceVendorModel.fromJson(vendor));
        });
      }
    }
    return vendors;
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
  }) async {
    ServiceVendorListModel? vendorList;
    final String uri = area.trim().isNotEmpty
        ? _buildAreaVendorsUri(
            area: area.trim(),
            categoryId: categoryId,
            sortBy: sortBy,
            offset: offset,
          )
        : '${AppConstants.servicesVendorsUri}?category_id=$categoryId&search=${Uri.encodeQueryComponent(search)}&sort_by=$sortBy&latitude=$latitude&longitude=$longitude&offset=$offset';
    Response response = await apiClient.getData(uri, handleError: false);
    if (response.statusCode == 200 && response.body is Map && response.body['status'] == true) {
      vendorList = ServiceVendorListModel.fromJson(response.body);
      if (categoryId > 0 && vendorList.vendors != null && area.trim().isNotEmpty) {
        vendorList.vendors = vendorList.vendors!
            .where((vendor) => vendor.categoryId == null || vendor.categoryId == categoryId)
            .toList();
        vendorList.total = vendorList.vendors!.length;
      }
    }
    return vendorList;
  }

  String _buildAreaVendorsUri({
    required String area,
    required int categoryId,
    required String sortBy,
    required int offset,
  }) {
    final buffer = StringBuffer('${AppConstants.servicesVendorsUri}?area=${Uri.encodeQueryComponent(area)}');
    if (categoryId > 0) {
      buffer.write('&category_id=$categoryId');
    }
    if (sortBy.isNotEmpty) {
      buffer.write('&sort_by=$sortBy');
    }
    if (offset > 1) {
      buffer.write('&page=$offset');
    }
    return buffer.toString();
  }

  @override
  Future<ServiceVendorModel?> getVendorDetails(int vendorId) async {
    ServiceVendorModel? vendor;
    Response response = await apiClient.getData('${AppConstants.servicesVendorDetailsUri}/$vendorId');
    if (response.statusCode == 200 && response.body['status'] == true) {
      if (response.body['vendor'] != null) {
        vendor = ServiceVendorModel.fromJson(response.body['vendor']);
        if (response.body['products'] != null && (vendor.products == null || vendor.products!.isEmpty)) {
          vendor.products = [];
          response.body['products'].forEach((product) {
            vendor!.products!.add(ServiceProductModel.fromJson(product));
          });
        }
      } else if (response.body['data'] != null) {
        vendor = ServiceVendorModel.fromJson(response.body['data']);
      }
    }
    return vendor;
  }
  @override
  Future<ResponseModel> submitReview(ServiceReviewBodyModel body) async {
    Response response = await apiClient.postData(
      AppConstants.servicesReviewUri,
      body.toJson(),
      handleError: false,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.body is Map && response.body['status'] == false) {
        return ResponseModel(false, _parseErrorMessage(response));
      }
      String message = 'review_submitted_successfully'.tr;
      if (response.body is Map && response.body['message'] != null) {
        message = response.body['message'].toString();
      }
      return ResponseModel(true, message);
    }
    return ResponseModel(false, _parseErrorMessage(response));
  }

  @override
  Future<ResponseModel> registerServiceVendor(ServiceVendorRegistrationBodyModel body) async {
    Response response = await apiClient.postData(
      AppConstants.servicesRegisterVendorUri,
      body.toJson(),
      handleError: false,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.body is Map && response.body['status'] == false) {
        return ResponseModel(false, _parseErrorMessage(response));
      }
      String message = 'registration_successful'.tr;
      if (response.body is Map && response.body['message'] != null) {
        message = response.body['message'].toString();
      }
      return ResponseModel(true, message);
    }
    return ResponseModel(false, _parseErrorMessage(response));
  }

  @override
  Future<ResponseModel> submitInquiry(ServiceInquiryBodyModel body) async {
    Response response = await apiClient.postData(
      AppConstants.servicesInquiryUri,
      body.toJson(),
      handleError: false,
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      if (response.body is Map && response.body['status'] == false) {
        return ResponseModel(false, _parseErrorMessage(response));
      }
      String message = 'inquiry_submitted_successfully'.tr;
      if (response.body is Map && response.body['message'] != null) {
        message = response.body['message'].toString();
      }
      return ResponseModel(true, message);
    }
    return ResponseModel(false, _parseErrorMessage(response));
  }

  String _parseErrorMessage(Response response) {
    if (response.body is Map) {
      final Map body = response.body as Map;
      if (body['message'] != null) {
        return body['message'].toString();
      }
      if (body['errors'] is Map) {
        final Map errors = body['errors'] as Map;
        if (errors.isNotEmpty) {
          final dynamic first = errors.values.first;
          if (first is List && first.isNotEmpty) {
            return first.first.toString();
          }
          return first.toString();
        }
      }
    }
    return response.statusText ?? 'sorry_something_went_wrong'.tr;
  }
  @override
  Future add(value) {
    throw UnimplementedError();
  }

  @override
  Future delete(int? id) {
    throw UnimplementedError();
  }

  @override
  Future get(String? id) {
    throw UnimplementedError();
  }

  @override
  Future getList({int? offset}) {
    throw UnimplementedError();
  }

  @override
  Future update(Map<String, dynamic> body, int? id) {
    throw UnimplementedError();
  }
}
