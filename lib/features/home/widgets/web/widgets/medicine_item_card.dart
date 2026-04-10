import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/hover/text_hover.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/common/widgets/out_of_stock_badge.dart';
import 'package:sixam_mart/helper/item_stock_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/add_favourite_view.dart';
import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/discount_tag.dart';
import 'package:sixam_mart/common/widgets/hover/on_hover.dart';
import 'package:sixam_mart/common/widgets/item_price_discount_view.dart';
import 'package:sixam_mart/common/widgets/organic_tag.dart';

class MedicineItemCard extends StatelessWidget {
  final Item item;
  const MedicineItemCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    bool isShop = Get.find<SplashController>().module != null && Get.find<SplashController>().module!.moduleType.toString() == AppConstants.ecommerce;
    double? discount = item.discount;
    String? discountType = item.discountType;
    final double basePrice = Get.find<ItemController>().getStartingPrice(item) ?? 0;
    final double discountedPrice = (discount != null && discountType != null && discount > 0)
        ? (PriceConverter.convertWithDiscount(basePrice, discount, discountType) ?? basePrice)
        : basePrice;
    final double savedAmount = (basePrice - discountedPrice) > 0 ? PriceConverter.toFixed(basePrice - discountedPrice) : 0;
    final String medicineDiscLabel = (discount != null && discountType != null && discount! > 0)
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
        width: ResponsiveHelper.isDesktop(context) ? 230 : isShop ? 200 : 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          color: Theme.of(context).cardColor,
        ),
        child: CustomInkWell(
          onTap: () => Get.find<ItemController>().navigateToItemPage(item, context),
          radius: Dimensions.radiusDefault,
          child: TextHover(
            builder: (hovered) {
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                Expanded(
                  flex: 5,
                  child: Stack(children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(Dimensions.radiusDefault),
                        topRight: Radius.circular(Dimensions.radiusDefault),
                      ),
                      child: CustomImage(
                        isHovered: hovered,
                        placeholder: Images.placeholder,
                        image: '${item.imageFullUrl}',
                        fit: BoxFit.cover, width: double.infinity, height: double.infinity,
                      ),
                    ),

                    AddFavouriteView(
                      item: item,
                    ),

                    DiscountTag(
                      discount: discount,
                      discountType: discountType,
                      freeDelivery: false,
                    ),

                    OrganicTag(item: item, placeInImage: false),

                    if (oos)
                      const Positioned(
                        top: 8,
                        left: 8,
                        right: 8,
                        child: Center(child: OutOfStockBadge()),
                      ),

                    isShop ? const SizedBox() : Positioned(
                      bottom: 10, right: 10,
                      child: CartCountView(
                        item: item,
                        child: Container(
                          height: 25, width: 25,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).primaryColor),
                          child: Icon(Icons.add, size: 20, color: Theme.of(context).cardColor),
                        ),
                      ),
                    ),
                  ]),
                ),

                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: Column(
                      crossAxisAlignment: isShop ? CrossAxisAlignment.center : CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [

                      Text(
                        item.storeName ?? '',
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall),
                      ),

                      Text(item.name ?? '', style: robotoBold,
                        maxLines: 1, overflow: TextOverflow.ellipsis,
                      ),

                      if(item.genericName != null && item.genericName!.isNotEmpty)
                        Wrap(
                          children: List.generate(item.genericName!.length, (index) {
                            return Text(
                              '${item.genericName![index]}${item.genericName!.length-1 == index ? '.' : ', '}',
                              style: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge!.color?.withValues(alpha: 0.5), fontSize: Dimensions.fontSizeSmall),
                              maxLines: 1, overflow: TextOverflow.ellipsis,
                            );
                          }),
                        ),

                      if(isShop)
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.star, size: 15, color: Theme.of(context).primaryColor),
                          const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                          Text(item.avgRating.toString(), style: robotoRegular),
                          const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                          Text("(${item.ratingCount})", style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),

                        ]),

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: ItemPriceDiscountBlock(
                              discountedPriceText: PriceConverter.convertPrice(
                                Get.find<ItemController>().getStartingPrice(item),
                                discount: item.discount,
                                discountType: item.discountType,
                              ),
                              discountLabel: medicineDiscLabel,
                              hasDiscount: item.discount != null && item.discount! > 0,
                              mrpStrikethroughText: (item.discount != null && item.discount! > 0)
                                  ? PriceConverter.convertPrice(Get.find<ItemController>().getStartingPrice(item))
                                  : null,
                              youSaveFullText: (item.discount != null && item.discount! > 0 && savedAmount > 0)
                                  ? 'You save ${PriceConverter.convertPrice(savedAmount, forDM: true)}'
                                  : null,
                              density: ItemPriceDiscountDensity.compact,
                              crossAxisAlignment: isShop ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                              youSaveTextAlign: isShop ? TextAlign.center : null,
                            ),
                          ),
                          if (Get.find<SplashController>().configModel!.moduleConfig!.module!.unit! && item.unitType != null)
                            Padding(
                              padding: const EdgeInsets.only(left: Dimensions.paddingSizeExtraSmall, bottom: 2),
                              child: Text(
                                '/ ${item.unitType ?? ''}',
                                style: robotoRegular.copyWith(
                                  fontSize: Dimensions.fontSizeSmall,
                                  color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    ),
                  ),
                ),
              ],
              );
            }
          ),
        ),
        ),
      ),
    );
  }
}