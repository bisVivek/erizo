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

  Future<void> getVendorList({
    required int categoryId,
    String search = '',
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
    final latLng = _getUserLatLng();
    final ServiceVendorListModel? vendorListModel = await servicesServiceInterface.getVendors(
      categoryId: categoryId,
      search: search,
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
      _vendorOffset = (vendorListModel.currentPage ?? _vendorOffset) + 1;
    }
    _isVendorLoading = false;
    _safeUpdate();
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
