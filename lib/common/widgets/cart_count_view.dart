import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/cart/controllers/cart_controller.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/item_stock_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
class CartCountView extends StatelessWidget {
  final Item item;
  final Widget? child;
  final int? index;
  const CartCountView({super.key, required this.item, this.child, this.index = -1});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CartController>(builder: (cartController) {
      int cartQty = cartController.cartQuantity(item.id!);
      int cartIndex = cartController.isExistInCart(item.id, cartController.cartVariant(item.id!), false, null);
      final bool listOutOfStock = itemIsOutOfStock(item);
      final bool moduleStock = Get.find<SplashController>().configModel!.moduleConfig!.module!.stock!;

      return cartQty != 0 ? Center(
        child: Container(
          width: 100,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
          ),
          child: Builder(builder: (context) {
            final int lineQty = cartController.cartList[cartIndex].quantity!;
            final int? lineStock = cartController.cartList[cartIndex].stock;
            final int? qLim = cartController.cartList[cartIndex].quantityLimit;
            final bool atMaxStock = moduleStock && (lineStock ?? 0) <= lineQty;
            final bool atMaxLimit = qLim != null && qLim != 0 && lineQty >= qLim;
            final Color primary = Theme.of(context).primaryColor;
            return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            InkWell(
              onTap: cartController.isLoading ? null : () {
                Get.find<ItemController>().markCartActionTap();
                if (cartController.cartList[cartIndex].quantity! > 1) {
                  cartController.setDirectlyAddToCartIndex(index);
                  cartController.setQuantity(false, cartIndex, cartController.cartList[cartIndex].stock, cartController.cartList[cartIndex].item!.quantityLimit);
                }else {
                  cartController.removeFromCart(cartIndex);
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: primary),
                ),
                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                child: Icon(
                  Icons.remove, size: 16, color: primary,
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
              child: cartController.isLoading && cartController.directAddCartItemIndex == index
                  ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Theme.of(context).cardColor))
                  : Text(cartQty.toString(),
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).cardColor),
              ) ,
            ),

            InkWell(
              onTap: cartController.isLoading ? null : () {
                Get.find<ItemController>().markCartActionTap();
                if (atMaxStock) {
                  showAllWeHaveInStockBanner();
                  return;
                }
                if (atMaxLimit) {
                  showCustomSnackBar('${'maximum_quantity_limit'.tr} $qLim', isError: false, isWarning: true);
                  return;
                }
                cartController.setDirectlyAddToCartIndex(index);
                cartController.setQuantity(true, cartIndex, cartController.cartList[cartIndex].stock, cartController.cartList[cartIndex].quantityLimit);
              },
              child: Opacity(
                opacity: cartController.isLoading ? 0.45 : 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: primary),
                  ),
                  padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                  child: Icon(
                    Icons.add, size: 16, color: primary,
                  ),
                ),
              ),
            ),
          ]);
          }),
        ),
      ) : InkWell(
        onTap: listOutOfStock
            ? () => showCustomSnackBar('item_currently_out_of_stock'.tr)
            : () {
                Get.find<ItemController>().markCartActionTap();
                Get.find<ItemController>().itemDirectlyAddToCart(item, context);
              },
        child: Opacity(
          opacity: listOutOfStock ? 0.55 : 1,
          child: child ?? Container(
            height: 25, width: 25,
            decoration: BoxDecoration(
              shape: BoxShape.circle, color: Theme.of(context).cardColor,
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)],
            ),
            child: Icon(Icons.add, size: 20, color: Theme.of(context).primaryColor),
          ),
        ),
      );
    });
  }
}
