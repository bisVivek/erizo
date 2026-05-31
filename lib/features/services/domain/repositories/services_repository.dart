import 'package:get/get.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/features/services/domain/models/service_category_model.dart';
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
    String sortBy = 'rating',
    required String latitude,
    required String longitude,
    int offset = 1,
  }) async {
    ServiceVendorListModel? vendorList;
    final String uri =
        '${AppConstants.servicesVendorsUri}?category_id=$categoryId&search=$search&sort_by=$sortBy&latitude=$latitude&longitude=$longitude&offset=$offset';
    Response response = await apiClient.getData(uri);
    if (response.statusCode == 200 && response.body['status'] == true) {
      vendorList = ServiceVendorListModel.fromJson(response.body);
    }
    return vendorList;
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
