import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_category_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_registration_body_model.dart';
import 'package:sixam_mart/features/services/controllers/services_controller.dart';
import 'package:sixam_mart/features/services/domain/services/services_service_interface.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';

class ServiceVendorRegistrationController extends GetxController implements GetxService {
  final ServicesServiceInterface servicesServiceInterface;

  ServiceVendorRegistrationController({required this.servicesServiceInterface});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<ServiceCategoryModel>? _categoryList;
  List<ServiceCategoryModel>? get categoryList => _categoryList;

  int? _selectedCategoryIndex;
  int? get selectedCategoryIndex => _selectedCategoryIndex;

  double? _latitude;
  double? _longitude;
  String? _locationLabel;
  double? get latitude => _latitude;
  double? get longitude => _longitude;
  String? get locationLabel => _locationLabel;
  bool get hasLocation => _latitude != null && _longitude != null;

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

  Future<void> loadCategories() async {
    if (_categoryList != null) {
      return;
    }
    _isLoading = true;
    _safeUpdate();
    _categoryList = await servicesServiceInterface.getCategories();
    if (_categoryList != null && _categoryList!.isNotEmpty) {
      _selectedCategoryIndex = 0;
    }
    _isLoading = false;
    _safeUpdate();
  }

  void setCategoryIndex(int? index) {
    _selectedCategoryIndex = index;
    _safeUpdate();
  }

  void setLocation(double latitude, double longitude, String label) {
    _latitude = latitude;
    _longitude = longitude;
    _locationLabel = label;
    _safeUpdate();
  }

  void initLocationFromSavedAddress() {
    if (hasLocation) {
      return;
    }
    final address = Get.find<ServicesController>().getUserAddressText();
    final latLng = Get.find<ServicesController>().getUserLatLngForInquiry();
    final lat = double.tryParse(latLng.$1);
    final lng = double.tryParse(latLng.$2);
    if (lat != null && lng != null) {
      _latitude = lat;
      _longitude = lng;
      _locationLabel = address;
    }
    _safeUpdate();
  }

  Future<ResponseModel> registerVendor({
    required String businessName,
    required String ownerName,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String state,
    required String country,
    required String about,
    required int experienceYears,
    required double latitude,
    required double longitude,
  }) async {
    if (_categoryList == null || _categoryList!.isEmpty || _selectedCategoryIndex == null) {
      return ResponseModel(false, 'no_data_found'.tr);
    }

    _isLoading = true;
    _safeUpdate();

    final ServiceVendorRegistrationBodyModel body = ServiceVendorRegistrationBodyModel(
      businessName: businessName.trim(),
      ownerName: ownerName.trim(),
      email: email.trim(),
      phone: phone.trim(),
      address: address.trim(),
      city: city.trim(),
      state: state.trim(),
      country: country.trim(),
      serviceCategoryId: _categoryList![_selectedCategoryIndex!].id!,
      about: about.trim(),
      experienceYears: experienceYears,
      latitude: latitude,
      longitude: longitude,
    );

    final ResponseModel result = await servicesServiceInterface.registerServiceVendor(body);
    _isLoading = false;
    _safeUpdate();
    return result;
  }

  String defaultCountry() {
    return Get.find<SplashController>().configModel?.country ?? '';
  }
}
