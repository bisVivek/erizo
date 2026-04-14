import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/corner_banner/banner.dart';
import 'package:sixam_mart/common/widgets/corner_banner/corner_discount_tag.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/common/widgets/custom_favourite_widget.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/hover/text_hover.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/favourite/controllers/favourite_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/common/models/module_model.dart';
import 'package:sixam_mart/features/store/domain/models/store_model.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/item_stock_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/discount_tag.dart';
import 'package:sixam_mart/common/widgets/item_price_discount_view.dart';
import 'package:sixam_mart/common/widgets/not_available_widget.dart';
import 'package:sixam_mart/common/widgets/out_of_stock_badge.dart';
import 'package:sixam_mart/common/widgets/organic_tag.dart';
import 'package:sixam_mart/features/store/screens/store_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ItemWidget extends StatelessWidget {
  final Item? item;
  final Store? store;
  final bool isStore;
  final int index;
  final int? length;
  final bool inStore;
  final bool isCampaign;
  final bool isFeatured;
  final bool fromCartSuggestion;
  final double? imageHeight;
  final double? imageWidth;
  final bool? isCornerTag;
  const ItemWidget({super.key, required this.item, required this.isStore, required this.store, required this.index,
    required this.length, this.inStore = false, this.isCampaign = false, this.isFeatured = false,
    this.fromCartSuggestion = false, this.imageHeight, this.imageWidth, this.isCornerTag = false});

  @override
  Widget build(BuildContext context) {
    final bool ltr = Get.find<LocalizationController>().isLtr;
    final SplashController splashController = Get.find<SplashController>();
    final configModel = splashController.configModel!;
    bool desktop = ResponsiveHelper.isDesktop(context);
    double? discount;
    String? discountType;
    bool isAvailable;
    String genericName = '';

    if(!isStore && item!.genericName != null && item!.genericName!.isNotEmpty) {
      genericName = item!.genericName!.join();
    }
    if(isStore) {
      discount = store!.discount != null ? store!.discount!.discount : 0;
      discountType = store!.discount != null ? store!.discount!.discountType : 'percent';
      isAvailable = store!.open == 1 && store!.active!;
    }else {
      discount = item!.discount ?? 0;
      discountType = item!.discountType ?? 'percent';
      isAvailable = DateConverter.isAvailable(item!.availableTimeStarts, item!.availableTimeEnds);
    }
    final bool oos = !isStore && item != null && itemIsOutOfStock(item!);

    return Stack(
      children: [
        Opacity(
          opacity: oos ? 0.55 : 1,
          child: Container(
          margin: ResponsiveHelper.isDesktop(context) ? null : const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            color: Theme.of(context).cardColor,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: CustomInkWell(
            onTap: () {
              if(isStore) {
                if(store != null) {
                  if(isFeatured && splashController.moduleList != null) {
                    for(ModuleModel module in splashController.moduleList!) {
                      if(module.id == store!.moduleId) {
                        splashController.setModule(module);
                        break;
                      }
                    }
                  }
                  Get.toNamed(
                    RouteHelper.getStoreRoute(id: store!.id, page: isFeatured ? 'module' : 'item'),
                    arguments: StoreScreen(store: store, fromModule: isFeatured),
                  );
                }
              }else {
                if(isFeatured && splashController.moduleList != null) {
                  for(ModuleModel module in splashController.moduleList!) {
                    if(module.id == item!.moduleId) {
                      splashController.setModule(module);
                      break;
                    }
                  }
                }
                Get.find<ItemController>().navigateToItemPage(item, context, inStore: inStore, isCampaign: isCampaign);
              }
            },
            radius: Dimensions.radiusLarge,
            padding: ResponsiveHelper.isDesktop(context) ? EdgeInsets.all(fromCartSuggestion ? Dimensions.paddingSizeExtraSmall : Dimensions.paddingSizeSmall) : const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
            child: TextHover(
              builder: (hovered) {
                final double basePrice = isStore ? 0 : (item?.price ?? 0);
                final double discountedPrice = (!isStore && discount != null && discountType != null && discount! > 0)
                    ? (PriceConverter.convertWithDiscount(basePrice, discount, discountType) ?? basePrice)
                    : basePrice;
                final double savedAmount = (basePrice - discountedPrice) > 0
                    ? PriceConverter.toFixed(basePrice - discountedPrice)
                    : 0;

                final String discountLabel = (!isStore && discount != null && discountType != null && discount! > 0)
                    ? PriceConverter.percentageCalculation(
                      basePrice.toString(),
                      discount!.toStringAsFixed(0),
                      discountType!,
                    )
                    : '';

                return Column(mainAxisAlignment: MainAxisAlignment.center, children: [

                  Expanded(child: Padding(
                    padding: EdgeInsets.symmetric(vertical: desktop ? 0 : Dimensions.paddingSizeExtraSmall),
                    child: Row(children: [

                      Stack(children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                          child: CustomImage(
                            isHovered: hovered,
                            image: '${isStore ? store != null ? store!.logoFullUrl : '' : item!.imageFullUrl}',
                            height: imageHeight ?? (desktop ? 120 : length == null ? 100 : 90), width: imageWidth ?? (desktop ? 120 : 90), fit: BoxFit.cover,
                          ),
                        ),

                        (isStore || isCornerTag!) ? DiscountTag(
                          discount: discount, discountType: discountType,
                          freeDelivery: isStore ? store!.freeDelivery : false,
                        ) : const SizedBox(),

                        !isStore ? OrganicTag(item: item!, placeInImage: true) : const SizedBox(),

                        isAvailable ? const SizedBox() : NotAvailableWidget(isStore: isStore),

                        if (oos)
                          Positioned(
                            top: 6,
                            right: ltr ? 6 : null,
                            left: ltr ? null : 6,
                            child: const OutOfStockBadge(),
                          ),

                        Positioned(
                          top: 5, left: 5,
                          child: GetBuilder<FavouriteController>(builder: (favouriteController) {
                            bool isWished = isStore ? favouriteController.wishStoreIdList.contains(store!.id) : favouriteController.wishItemIdList.contains(item!.id);
                            return CustomFavouriteWidget(
                              isWished: isWished,
                              isStore: isStore,
                              store: store,
                              item: item,
                            );
                          }),
                        ),
                      ]),
                      const SizedBox(width: Dimensions.paddingSizeSmall),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [

                          Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                            Flexible(
                              child: Text(
                                isStore ? store!.name! : item!.name!,
                                style: robotoBold.copyWith(fontSize: desktop ? Dimensions.fontSizeLarge - 1 : Dimensions.fontSizeDefault - 1),
                                maxLines: 2,
                                softWrap: true,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                            (!isStore && configModel.moduleConfig!.module!.vegNonVeg! && configModel.toggleVegNonVeg!)
                                ? Image.asset(item != null && item!.veg == 0 ? Images.nonVegImage : Images.vegImage,
                                height: 10, width: 10, fit: BoxFit.contain) : const SizedBox(),

                            (!isStore && configModel.moduleConfig!.module!.unit! && item != null && item!.unitType != null) ? Padding(
                              padding: const EdgeInsets.only(left: Dimensions.paddingSizeExtraSmall),
                              child: Text(
                                '(${ item!.unitType ?? ''})',
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ) : const SizedBox(),

                            SizedBox(width: item!.isStoreHalalActive! && item!.isHalalItem! ? Dimensions.paddingSizeExtraSmall : 0),

                            !isStore && item!.isStoreHalalActive! && item!.isHalalItem! ? const CustomAssetImageWidget(
                                Images.halalTag, height: 13, width: 13) : const SizedBox(),

                            SizedBox(width: ResponsiveHelper.isDesktop(context) ? 20 : 0),
                          ]),
                          const SizedBox(height: 3),

                          if(desktop || isStore) ...[
                            inStore ? const SizedBox() : (isStore ? store!.address != null : item!.storeName != null) ? Text(
                              isStore ? store!.address ?? '' : item!.storeName ?? '',
                              style: robotoRegular.copyWith(
                                fontSize: Dimensions.fontSizeExtraSmall,
                                color: Theme.of(context).disabledColor,
                              ),
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                            ) : const SizedBox(),

                            (genericName.isNotEmpty) ? Flexible(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 5.0),
                                child: Text(
                                  genericName,
                                  style: robotoMedium.copyWith(
                                    fontSize: Dimensions.fontSizeSmall,
                                    color: Theme.of(context).disabledColor,
                                  ),
                                  maxLines: 1, overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ) : const SizedBox(),

                            SizedBox(height: ((desktop || isStore) && (isStore ? store!.address != null : item!.storeName != null)) ? 3 : 3),

                            !isStore && (item!.ratingCount! > 0) ? Row(children: [

                              Icon(Icons.star, size: 16, color: Theme.of(context).primaryColor),
                              const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                              Text(
                                item!.avgRating!.toStringAsFixed(1),
                                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
                              ),
                              const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                              Text(
                                '(${item!.ratingCount})',
                                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
                              ),

                            ]) : const SizedBox(),

                            SizedBox(height: (!isStore && desktop) || (!isStore && (item!.ratingCount! > 0)) ? 3 : 0),
                          ],

                          isStore && (store != null && store!.ratingCount! > 0) ? Row(children: [

                            Icon(Icons.star, size: 16, color: Theme.of(context).primaryColor),
                            const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                            Text(
                              store!.avgRating!.toStringAsFixed(1),
                              style: robotoMedium,
                            ),
                            const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                            Text(
                              '(${store!.ratingCount})',
                              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor),
                            ),

                          ]) : ItemPriceDiscountBlock(
                            discountedPriceText: PriceConverter.convertPrice(
                              item!.price,
                              discount: discount,
                              discountType: discountType,
                            ),
                            discountLabel: discountLabel,
                            hasDiscount: discount != null && discountType != null && discount! > 0,
                            density: desktop ? ItemPriceDiscountDensity.standard : ItemPriceDiscountDensity.compact,
                            mrpStrikethroughText: (discount != null && discount! > 0)
                                ? PriceConverter.convertPrice(item!.price)
                                : null,
                            youSaveFullText: (discount != null && discount! > 0 && savedAmount > 0)
                                ? 'You save ${PriceConverter.convertPrice(savedAmount, forDM: true)}'
                                : null,
                          ),

                        ]),
                      ),

                      Column(mainAxisAlignment: isStore ? MainAxisAlignment.center : MainAxisAlignment.spaceBetween, children: [

                        const SizedBox(),

                        if(!isStore)
                          CartCountView(
                            item: item!,
                            index: index,
                            child: Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(horizontal: 18),
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Theme.of(context).primaryColor),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '+ ${'add'.tr}',
                                style: robotoBold.copyWith(
                                  fontSize: Dimensions.fontSizeDefault,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                          ),

                      ]),

                    ]),
                  )),

                ]);
              }
            ),
          ),
        ),
        ),

        (!isStore && isCornerTag! == false && discount != null && discountType != null && discount! > 0) ? Positioned(
          top: 0,
          right: ltr ? 0 : null,
          left: ltr ? null : 0,
          child: _CornerTriangleDiscountBadge(
            text: PriceConverter.percentageCalculation(
              (item?.price ?? 0).toString(),
              discount!.toStringAsFixed(0),
              discountType!,
            ),
          ),
        ) : (!isStore && isCornerTag! == false) ? Positioned(
          right: ltr ? 0 : null, left: ltr ? null : 0,
          child: CornerDiscountTag(
            bannerPosition: ltr ? CornerBannerPosition.topRight : CornerBannerPosition.topLeft,
            elevation: 0,
            discount: discount, discountType: discountType,
            freeDelivery: isStore ? store!.freeDelivery : false,
          ),
        ) : const SizedBox(),

      ],
    );
  }
}

class _CornerTriangleDiscountBadge extends StatelessWidget {
  final String text;
  const _CornerTriangleDiscountBadge({required this.text});

  @override
  Widget build(BuildContext context) {
    final RegExpMatch? m = RegExp(r'^(\d+%)(?:\s+)?(.*)$').firstMatch(text.trim());
    final String top = m?.group(1) ?? text.trim();
    final String bottom = (m?.group(2) ?? '').trim().isEmpty ? 'OFF' : (m?.group(2) ?? '').trim();

    return ClipPath(
      clipper: _TopRightTriangleClipper(),
      child: Container(
        width: 82,
        height: 66,
        color: Theme.of(context).colorScheme.error,
        child: Padding(
          // Push text inside the triangle so it's never clipped.
          padding: const EdgeInsets.only(top: 6, right: 12),
          child: Align(
            alignment: Alignment.topRight,
            child: SizedBox(
              width: 56,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      top,
                      style: robotoBold.copyWith(
                        color: Colors.white,
                        fontSize: Dimensions.fontSizeDefault + 2,
                        height: 1.0,
                      ),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      bottom.toUpperCase(),
                      style: robotoBold.copyWith(
                        color: Colors.white,
                        fontSize: Dimensions.fontSizeSmall + 1,
                        height: 1.0,
                      ),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopRightTriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    const double cornerRadius = 10;
    const double innerRadius = 16;
    final Path p = Path();

    // Top edge to rounded top-right corner.
    p.moveTo(size.width - cornerRadius, 0);
    p.quadraticBezierTo(size.width, 0, size.width, cornerRadius);

    // Right edge to rounded bottom-right corner.
    p.lineTo(size.width, size.height - cornerRadius);
    p.quadraticBezierTo(size.width, size.height, size.width - cornerRadius, size.height);

    // Curved inner edge instead of pointed triangle tip.
    p.quadraticBezierTo(
      size.width * 0.50,
      size.height * 0.80,
      innerRadius,
      innerRadius,
    );

    // Smoothly return to the top edge.
    p.quadraticBezierTo(0, 0, innerRadius, 0);

    p.close();
    return p;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
