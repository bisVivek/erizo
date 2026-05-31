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
    return getActiveModuleType(module) == AppConstants.services;
  }

  static String? getActiveModuleType([ModuleModel? module]) {
    return module?.moduleType?.toString() ?? getActiveModule()?.moduleType?.toString();
  }

  /// Food/grocery/ecommerce cart APIs — not services or taxi.
  static bool supportsProductCart({ModuleModel? module}) {
    final String? type = getActiveModuleType(module);
    if (type == null) {
      return false;
    }
    return type != AppConstants.taxi && type != AppConstants.services;
  }

  static Module getModuleConfig(String? moduleType) {
    return Get.find<SplashController>().getModuleConfig(moduleType);
  }

}