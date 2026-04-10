import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/hover/text_hover.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/helper/item_stock_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/add_favourite_view.dart';
import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/discount_tag.dart';
import 'package:sixam_mart/common/widgets/hover/on_hover.dart';
import 'package:sixam_mart/common/widgets/item_price_discount_view.dart';
import 'package:sixam_mart/common/widgets/not_available_widget.dart';
import 'package:sixam_mart/common/widgets/out_of_stock_badge.dart';

class ItemThatYouLoveCard extends StatelessWidget {
  final Item item;
  final int? index;
  const ItemThatYouLoveCard({super.key, required this.item, this.index});

  @override
  Widget build(BuildContext context) {
    double? discount = item.storeDiscount == 0 ? item.discount : item.storeDiscount;
    String? discountType = item.storeDiscount == 0 ? item.discountType : 'percent';
    final double basePrice = Get.find<ItemController>().getStartingPrice(item) ?? 0;
    final double discountedPrice = (discount != null && discountType != null && discount > 0)
        ? (PriceConverter.convertWithDiscount(basePrice, discount, discountType) ?? basePrice)
        : basePrice;
    final double savedAmount = (basePrice - discountedPrice) > 0 ? PriceConverter.toFixed(basePrice - discountedPrice) : 0;
    final String loveDiscountLabel = (discount != null && discountType != null && discount! > 0)
        ? PriceConverter.percentageCalculation(
            basePrice.toString(),
            discount!.toStringAsFixed(0),
            discountType!,
          )
        : '';
    final bool oos = itemIsOutOfStock(item);

    return OnHover(
      isItem: true,
      child: Opacity(
        opacity: oos ? 0.55 : 1,
        child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          color: Theme.of(context).cardColor,
          boxShadow: ResponsiveHelper.isMobile(context) ? [BoxShadow(color: Colors.grey.withValues(alpha: 0.1), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, 1))] : null,
        ),
        child: CustomInkWell(
          onTap: () => Get.find<ItemController>().navigateToItemPage(item, context),
          radius: Dimensions.radiusDefault,
          child: TextHover(
            builder: (hovered) {
              return Column(children: [

                Expanded(
                  flex: 7,
                  child: Stack(clipBehavior: Clip.none, children: [

                    Padding(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                        child: CustomImage(
                          isHovered: hovered,
                          image: '${item.imageFullUrl}',
                          fit: BoxFit.cover, width: double.infinity, height: double.infinity,
                        ),
                      ),
                    ),

                    DiscountTag(
                      discount: discount,
                      discountType: discountType,
                      freeDelivery: false,
                    ),

                    item.isStoreHalalActive! && item.isHalalItem! ? const Positioned(
                      top: 40, right: 15,
                      child: CustomAssetImageWidget(
                        Images.halalTag,
                        height: 20, width: 20,
                      ),
                    ) : const SizedBox(),

                    AddFavouriteView(
                      item: item,
                    ),

                    Get.find<ItemController>().isAvailable(item) ? const SizedBox() : const NotAvailableWidget(),

                    if (oos)
                      const Positioned(
                        top: 8,
                        left: 8,
                        right: 8,
                        child: Center(child: OutOfStockBadge()),
                      ),

                    Positioned(
                      bottom: -10, left: 0, right: 0,
                      child: CartCountView(
                        item: item,
                        index: index,
                        child: Center(
                          child: Container(
                            alignment: Alignment.center,
                            width: 65, height: 30,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(112),
                              color: Theme.of(context).primaryColor,
                              boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha: 0.1), spreadRadius: 1, blurRadius: 5, offset: const Offset(0, 1))],
                            ),
                            child: Text("add".tr, style: robotoBold.copyWith(color: Theme.of(context).cardColor)),
                          ),
                        ),
                      ),
                    ),
                  ]),
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                Expanded(
                  flex: Get.find<LocalizationController>().isLtr ? 3 : 4,
                  child: Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final bool compact = constraints.maxHeight < 80;

                        Widget priceRow() {
                          return ItemPriceDiscountBlock(
                            discountedPriceText: PriceConverter.convertPrice(
                              Get.find<ItemController>().getStartingPrice(item),
                              discount: discount,
                              discountType: discountType,
                            ),
                            discountLabel: loveDiscountLabel,
                            hasDiscount: discount != null && discount! > 0,
                            mrpStrikethroughText: (discount != null && discount! > 0)
                                ? PriceConverter.convertPrice(Get.find<ItemController>().getStartingPrice(item))
                                : null,
                            youSaveFullText: (discount != null && discount! > 0 && savedAmount > 0)
                                ? 'You save ${PriceConverter.convertPrice(savedAmount, forDM: true)}'
                                : null,
                            density: ItemPriceDiscountDensity.compact,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            youSaveTextAlign: TextAlign.center,
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Text(
                              item.name ?? '',
                              style: robotoBold,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),

                            if(!compact) ...[
                              const SizedBox(height: 4),
                              if(item.ratingCount! > 0)
                                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                                  Icon(Icons.star, size: 15, color: Theme.of(context).primaryColor),
                                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                                  Text(item.avgRating!.toStringAsFixed(1), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                                  Text("(${item.ratingCount})", style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: Theme.of(context).disabledColor)),
                                ]),

                              (Get.find<SplashController>().configModel!.moduleConfig!.module!.unit! && item.unitType != null) ? Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  item.unitType ?? '',
                                  style: robotoRegular.copyWith(
                                    color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
                                    fontSize: Dimensions.fontSizeSmall,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ) : const SizedBox(),
                            ],

                            const SizedBox(height: 2),
                            Expanded(
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: priceRow(),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ]);
            }
          ),
        ),
        ),
      ),
    );
  }
}