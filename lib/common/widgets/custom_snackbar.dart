import 'package:sixam_mart/common/widgets/coustom_toast.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

void showCustomSnackBar(String? message, {bool isError = true, bool isWarning = false, bool getXSnackBar = false, int? showDuration}) {
  if(message != null && message.isNotEmpty) {
    final int seconds = showDuration ?? (isWarning ? 4 : 2);
    if(getXSnackBar) {
      Get.showSnackbar(GetSnackBar(
        backgroundColor: Colors.transparent,
        messageText: CustomToast(text: message, isError: isError, isWarning: isWarning),
        maxWidth: 500,
        duration: Duration(seconds: seconds),
        snackStyle: SnackStyle.FLOATING,
        margin: const EdgeInsets.only(left: Dimensions.paddingSizeSmall, right:  Dimensions.paddingSizeSmall, bottom:  100),
        borderRadius: 50,
        isDismissible: true,
        dismissDirection: DismissDirection.horizontal,
      ));
    }else {
      ScaffoldMessenger.of(Get.context!).showSnackBar(SnackBar(
        dismissDirection: DismissDirection.endToStart,
        elevation: 0.0,
        backgroundColor: Colors.transparent,
        padding: EdgeInsets.zero,
        content: CustomToast(text: message, isError: isError, isWarning: isWarning),
        duration: Duration(seconds: seconds),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }
}

/// Max stock reached — shows localized copy when `all_we_have_in_stock` is in the locale map
/// (requires full app restart after adding keys); otherwise uses English so the key never appears on screen.
void showAllWeHaveInStockBanner({bool getXSnackBar = false}) {
  const String key = 'all_we_have_in_stock';
  const String english =
      "Sorry, that's all we have in stock at the moment";
  String message = key.tr;
  if (message == key) {
    message = english;
  }
  showCustomSnackBar(message, isError: false, isWarning: true, getXSnackBar: getXSnackBar);
}