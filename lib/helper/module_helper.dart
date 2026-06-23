import 'package:get/get.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/common/models/module_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/util/app_constants.dart';

class ModuleHelper {

  static ModuleModel? getModule() {
    return Get.find<SplashController>().module;
  }

  static ModuleModel? getCacheModule() {
    return Get.find<SplashController>().cacheModule;
  }

  static ModuleModel? getActiveModule() {
    return getModule() ?? getCacheModule();
  }

  static bool isServicesModule({ModuleModel? module}) {
    final ModuleModel? target = module ?? getActiveModule();
    return target?.moduleType == AppConstants.services;
  }

  static bool hasServicesModule() {
    final List<ModuleModel>? modules = Get.find<SplashController>().moduleList;
    if (modules == null) {
      return false;
    }
    return modules.any((m) => m.moduleType == AppConstants.services);
  }

  static String? getActiveModuleType([ModuleModel? module]) {
    if (module != null) {
      return module.moduleType;
    }
    return getActiveModule()?.moduleType;
  }

  static bool isProductModuleType(String? type) {
    if (type == null) {
      return false;
    }
    return type != AppConstants.taxi
        && type != AppConstants.services
        && type != AppConstants.parcel;
  }

  /// Headers with grocery/food moduleId for cart, wishlist, coupon, etc.
  static Map<String, String>? productModuleHeaders(Map<String, String> baseHeaders) {
    final int? moduleId = getCartModule()?.id;
    if (moduleId == null) {
      return null;
    }
    final Map<String, String> headers = Map<String, String>.from(baseHeaders);
    headers[AppConstants.moduleId] = '$moduleId';
    return headers;
  }

  /// Module id for food/grocery cart APIs (not the services module id).
  static ModuleModel? getCartModule() {
    final ModuleModel? active = getActiveModule();
    if (active != null && isProductModuleType(active.moduleType)) {
      return active;
    }
    try {
      final ModuleModel? stored = Get.find<SplashController>().productCartModule;
      if (stored != null && isProductModuleType(stored.moduleType)) {
        return stored;
      }
    } catch (_) {}
    final List<ModuleModel>? list = Get.find<SplashController>().moduleList;
    if (list != null) {
      for (final ModuleModel m in list) {
        if (isProductModuleType(m.moduleType)) {
          return m;
        }
      }
    }
    return null;
  }

  static bool canFetchOnlineCart() => getCartModule() != null;

  /// Cart button / screen — all modules except taxi.
  static bool supportsProductCart({ModuleModel? module}) {
    final String? type = getActiveModuleType(module);
    if (type == null) {
      return canFetchOnlineCart();
    }
    return type != AppConstants.taxi;
  }

  /// Suppress API error snackbars when browsing services but calling product-module APIs.
  static bool muteCartApiErrors() => isServicesModule(module: getModule());

  static bool shouldLoadProductCatalogApis({ModuleModel? module}) {
    return !isServicesModule(module: module ?? getModule());
  }

  static Module getModuleConfig(String? moduleType) {
    return Get.find<SplashController>().getModuleConfig(moduleType);
  }

}
