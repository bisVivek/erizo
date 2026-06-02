import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_category_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_inquiry_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_review_body_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_model.dart';
import 'package:sixam_mart/features/services/domain/services/services_service_interface.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/address_helper.dart';

class ServicesController extends GetxController implements GetxService {
  final ServicesServiceInterface servicesServiceInterface;
  ServicesController({required this.servicesServiceInterface});

  List<ServiceCategoryModel>? _categoryList;
  List<ServiceCategoryModel>? get categoryList => _categoryList;

  List<ServiceVendorModel>? _topVendorList;
  List<ServiceVendorModel>? get topVendorList => _topVendorList;

  List<ServiceCategoryModel>? _areaCategoryList;
  List<ServiceCategoryModel>? get areaCategoryList => _areaCategoryList;

  bool _isAreaSearchActive = false;
  bool get isAreaSearchActive => _isAreaSearchActive;

  bool _isAreaSearchLoading = false;
  bool get isAreaSearchLoading => _isAreaSearchLoading;

  List<ServiceCategoryModel>? get displayedCategoryList {
    if (_isAreaSearchActive) {
      return _areaCategoryList;
    }
    return _categoryList;
  }

  List<ServiceVendorModel>? _vendorList;
  List<ServiceVendorModel>? get vendorList => _vendorList;

  ServiceVendorModel? _vendorDetails;
  ServiceVendorModel? get vendorDetails => _vendorDetails;

  int? _vendorTotalSize;
  int? get vendorTotalSize => _vendorTotalSize;

  int _vendorOffset = 1;
  int get vendorOffset => _vendorOffset;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isVendorLoading = false;
  bool get isVendorLoading => _isVendorLoading;

  String _sortBy = 'rating';
  String get sortBy => _sortBy;

  String _searchArea = '';
  String get searchArea => _searchArea;

  int _reviewRating = 0;
  int get reviewRating => _reviewRating;

  bool _isReviewSubmitting = false;
  bool get isReviewSubmitting => _isReviewSubmitting;

  bool _isInquirySubmitting = false;
  bool get isInquirySubmitting => _isInquirySubmitting;

  void _safeUpdate() {
    if (isClosed) {
      return;
    }
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      update();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (!isClosed) {
          update();
        }
      });
    }
  }

  Future<void> loadHomeData(bool reload) async {
    if (!reload && _categoryList != null) {
      return;
    }
    _isLoading = true;
    _safeUpdate();
    await Future.wait([
      getCategories(notify: false),
      getTopVendors(notify: false),
    ]);
    _isLoading = false;
    _safeUpdate();
  }

  Future<void> getCategories({bool notify = true}) async {
    final List<ServiceCategoryModel>? categories = await servicesServiceInterface.getCategories();
    if (categories != null) {
      _categoryList = categories;
      if (notify) {
        _safeUpdate();
      }
    }
  }

  Future<void> getTopVendors({bool notify = true}) async {
    final List<ServiceVendorModel>? vendors = await servicesServiceInterface.getTopVendors();
    if (vendors != null) {
      _topVendorList = vendors;
      if (notify) {
        _safeUpdate();
      }
    }
  }

  void clearAreaSearch() {
    _isAreaSearchActive = false;
    _areaCategoryList = null;
    _searchArea = '';
    _isAreaSearchLoading = false;
    _safeUpdate();
  }

  Future<void> searchByArea(String area) async {
    final String areaQuery = area.trim();
    if (areaQuery.isEmpty) {
      clearAreaSearch();
      return;
    }

    if (_categoryList == null) {
      await getCategories(notify: false);
    }

    _searchArea = areaQuery;
    _isAreaSearchActive = true;
    _isAreaSearchLoading = true;
    _areaCategoryList = null;
    _safeUpdate();

    final latLng = _getUserLatLng();
    final ServiceVendorListModel? vendorListModel = await servicesServiceInterface.getVendors(
      categoryId: 0,
      area: areaQuery,
      sortBy: 'rating',
      latitude: latLng.$1,
      longitude: latLng.$2,
      offset: 1,
    );

    _areaCategoryList = _categoriesAvailableInArea(vendorListModel?.vendors ?? []);
    _isAreaSearchLoading = false;
    _safeUpdate();
  }

  List<ServiceCategoryModel> _categoriesAvailableInArea(List<ServiceVendorModel> vendors) {
    final Map<int, ServiceCategoryModel> categoryMap = {};
    for (final ServiceVendorModel vendor in vendors) {
      final int? categoryId = vendor.categoryId;
      if (categoryId == null || categoryMap.containsKey(categoryId)) {
        continue;
      }
      ServiceCategoryModel? fromMaster;
      if (_categoryList != null) {
        for (final ServiceCategoryModel category in _categoryList!) {
          if (category.id == categoryId) {
            fromMaster = category;
            break;
          }
        }
      }
      categoryMap[categoryId] = fromMaster ?? ServiceCategoryModel(
        id: categoryId,
        name: vendor.categoryName,
        vendorCount: 1,
      );
    }
    return categoryMap.values.toList();
  }

  Future<void> getVendorList({
    required int categoryId,
    String search = '',
    String? area,
    bool reload = true,
    String? sortBy,
  }) async {
    if (sortBy != null) {
      _sortBy = sortBy;
    }
    if (reload) {
      _vendorOffset = 1;
      _vendorList = null;
      _isVendorLoading = true;
      _safeUpdate();
    }

    final String areaParam = (area ?? '').trim();

    final latLng = _getUserLatLng();
    final ServiceVendorListModel? vendorListModel = await servicesServiceInterface.getVendors(
      categoryId: categoryId,
      search: areaParam.isNotEmpty ? '' : search,
      area: areaParam,
      sortBy: _sortBy,
      latitude: latLng.$1,
      longitude: latLng.$2,
      offset: _vendorOffset,
    );
    if (vendorListModel != null) {
      if (reload || _vendorList == null) {
        _vendorList = [];
      }
      _vendorList!.addAll(vendorListModel.vendors ?? []);
      _vendorTotalSize = vendorListModel.total;
      final int? lastPage = vendorListModel.lastPage;
      final int? currentPage = vendorListModel.currentPage;
      if (lastPage != null && currentPage != null && currentPage < lastPage) {
        _vendorOffset = currentPage + 1;
      } else {
        _vendorOffset = (currentPage ?? _vendorOffset) + 1;
      }
    }
    _isVendorLoading = false;
    _safeUpdate();
  }

  static String? extractAreaFromAddress(String? address) {
    if (address == null || address.trim().isEmpty) {
      return null;
    }
    final List<String> parts = address
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    return parts.isNotEmpty ? parts.first : address.trim();
  }

  void setReviewRating(int rating) {
    _reviewRating = rating;
    _safeUpdate();
  }

  void resetReviewForm() {
    _reviewRating = 0;
    _isReviewSubmitting = false;
  }

  Future<ResponseModel> submitServiceReview({
    required int serviceVendorId,
    required String comment,
    required String reviewerName,
    required String reviewerEmail,
  }) async {
    if (_reviewRating == 0) {
      return ResponseModel(false, 'give_a_rating'.tr);
    }
    if (comment.trim().isEmpty) {
      return ResponseModel(false, 'write_a_review'.tr);
    }
    if (reviewerName.trim().isEmpty) {
      return ResponseModel(false, 'enter_your_name'.tr);
    }
    if (reviewerEmail.trim().isEmpty) {
      return ResponseModel(false, 'enter_email_address'.tr);
    }

    _isReviewSubmitting = true;
    _safeUpdate();

    final ServiceReviewBodyModel body = ServiceReviewBodyModel(
      serviceVendorId: serviceVendorId,
      rating: _reviewRating,
      comment: comment.trim(),
      reviewerName: reviewerName.trim(),
      reviewerEmail: reviewerEmail.trim(),
    );

    final ResponseModel result = await servicesServiceInterface.submitReview(body);

    if (result.isSuccess) {
      _reviewRating = 0;
    }
    _isReviewSubmitting = false;
    _safeUpdate();
    return result;
  }

  Future<void> getVendorDetails(int vendorId, {bool reload = true}) async {
    if (!reload && _vendorDetails != null && _vendorDetails!.id == vendorId) {
      return;
    }
    resetReviewForm();
    _isLoading = true;
    _vendorDetails = null;
    _safeUpdate();
    _vendorDetails = await servicesServiceInterface.getVendorDetails(vendorId);
    _isLoading = false;
    _safeUpdate();
  }

  void setSortBy(String value) {
    _sortBy = value;
  }

  Future<ResponseModel> submitServiceInquiry({
    required int serviceCategoryId,
    int? serviceVendorId,
    required String userName,
    required String userPhone,
    required String userEmail,
    required String details,
    required String address,
    String? latitude,
    String? longitude,
  }) async {
    if (userName.trim().isEmpty) {
      return ResponseModel(false, 'enter_your_name'.tr);
    }
    if (userPhone.trim().isEmpty) {
      return ResponseModel(false, 'please_enter_phone_number'.tr);
    }
    if (userEmail.trim().isEmpty) {
      return ResponseModel(false, 'enter_email_address'.tr);
    }
    if (details.trim().isEmpty) {
      return ResponseModel(false, '${'details'.tr} ${'required'.tr}');
    }
    if (address.trim().isEmpty) {
      return ResponseModel(false, 'please_enter_the_delivery_address'.tr);
    }

    _isInquirySubmitting = true;
    _safeUpdate();

    final latLng = _getUserLatLng();
    final double lat = double.tryParse(latitude ?? latLng.$1) ?? 0;
    final double lng = double.tryParse(longitude ?? latLng.$2) ?? 0;

    final ServiceInquiryBodyModel body = ServiceInquiryBodyModel(
      userName: userName.trim(),
      userPhone: userPhone.trim(),
      userEmail: userEmail.trim(),
      serviceCategoryId: serviceCategoryId,
      serviceVendorId: serviceVendorId,
      details: details.trim(),
      address: address.trim(),
      latitude: lat,
      longitude: lng,
    );

    final ResponseModel result = await servicesServiceInterface.submitInquiry(body);
    _isInquirySubmitting = false;
    _safeUpdate();
    return result;
  }

  String? getUserAddressText() {
    return AddressHelper.getUserAddressFromSharedPref()?.address;
  }

  (String, String) getUserLatLngForInquiry() => _getUserLatLng();

  (String, String) _getUserLatLng() {
    final address = AddressHelper.getUserAddressFromSharedPref();
    if (address?.latitude != null && address?.longitude != null) {
      return (address!.latitude!, address.longitude!);
    }
    final defaultLocation = Get.find<SplashController>().configModel?.defaultLocation;
    return (
      defaultLocation?.lat ?? '28.6139',
      defaultLocation?.lng ?? '77.2090',
    );
  }
}
