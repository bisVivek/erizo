import 'package:get/get.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';

/// True when the module tracks stock and this item has no units left (list / card context).
bool itemIsOutOfStock(Item item) {
  final module = Get.find<SplashController>().configModel?.moduleConfig?.module;
  if (module?.stock != true) return false;
  return (item.stock ?? 0) <= 0;
}
