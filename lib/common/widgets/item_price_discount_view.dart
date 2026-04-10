import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

/// Two-segment pill: discounted price + "% OFF" / amount OFF (matches product card style).
class DiscountPricePill extends StatelessWidget {
  final String discountedPriceText;
  final String discountLabel;
  final bool isDiscounted;
  final double priceFontSize;
  final double discountFontSize;
  final EdgeInsets segmentPadding;
  final double borderRadius;

  const DiscountPricePill({
    super.key,
    required this.discountedPriceText,
    required this.discountLabel,
    required this.isDiscounted,
    this.priceFontSize = 17,
    this.discountFontSize = 14,
    this.segmentPadding = const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    this.borderRadius = 6,
  });

  @override
  Widget build(BuildContext context) {
    final Color base = Theme.of(context).primaryColor;
    final Color dark = Color.alphaBlend(Colors.black.withValues(alpha: 0.14), base);
    final Color light = Color.alphaBlend(Colors.white.withValues(alpha: 0.08), base);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: IntrinsicHeight(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: dark,
              padding: segmentPadding,
              alignment: Alignment.center,
              child: Text(
                discountedPriceText,
                style: robotoBold.copyWith(
                  fontSize: priceFontSize,
                  color: Colors.white,
                  height: 1,
                ),
                textDirection: TextDirection.ltr,
              ),
            ),
            if (isDiscounted && discountLabel.isNotEmpty)
              Container(
                color: light,
                padding: segmentPadding,
                alignment: Alignment.center,
                child: Text(
                  discountLabel,
                  style: robotoBold.copyWith(
                    fontSize: discountFontSize,
                    color: Colors.white.withValues(alpha: 0.95),
                    height: 1,
                  ),
                  textDirection: TextDirection.ltr,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum ItemPriceDiscountDensity { compact, standard, prominent }

/// Discount pill, optional MRP strikethrough row, optional "You save" line.
class ItemPriceDiscountBlock extends StatelessWidget {
  final String discountedPriceText;
  final String discountLabel;
  final bool hasDiscount;
  final String? mrpStrikethroughText;
  final String? youSaveFullText;
  final ItemPriceDiscountDensity density;
  final CrossAxisAlignment crossAxisAlignment;
  final TextAlign? youSaveTextAlign;

  const ItemPriceDiscountBlock({
    super.key,
    required this.discountedPriceText,
    required this.discountLabel,
    required this.hasDiscount,
    this.mrpStrikethroughText,
    this.youSaveFullText,
    this.density = ItemPriceDiscountDensity.standard,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.youSaveTextAlign,
  });

  @override
  Widget build(BuildContext context) {
    final _DensitySizes s = _DensitySizes.from(density);

    if (!hasDiscount) {
      return Text(
        discountedPriceText,
        textAlign: youSaveTextAlign,
        style: robotoMedium.copyWith(fontSize: s.plainPriceFontSize),
        textDirection: TextDirection.ltr,
      );
    }

    final Color saveColor = Color.alphaBlend(
      Colors.white.withValues(alpha: 0.18),
      Theme.of(context).primaryColor,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isHeightConstrained = constraints.maxHeight.isFinite;
        final bool tightCompact = density == ItemPriceDiscountDensity.compact
            && isHeightConstrained
            && constraints.maxHeight <= 48;
        final bool veryTightCompact = density == ItemPriceDiscountDensity.compact
            && isHeightConstrained
            && constraints.maxHeight <= 34;

        final bool showMrp = !veryTightCompact
            && mrpStrikethroughText != null
            && mrpStrikethroughText!.isNotEmpty;
        final bool showYouSave = !tightCompact
            && youSaveFullText != null
            && youSaveFullText!.isNotEmpty;

        return Column(
          crossAxisAlignment: crossAxisAlignment,
          mainAxisSize: MainAxisSize.min,
          children: [
            DiscountPricePill(
              discountedPriceText: discountedPriceText,
              discountLabel: discountLabel,
              isDiscounted: true,
              priceFontSize: s.pillPriceFontSize,
              discountFontSize: s.pillDiscountFontSize,
              segmentPadding: s.segmentPadding,
              borderRadius: s.pillRadius,
            ),
            if (showMrp) ...[
              SizedBox(height: s.afterPillGap),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${'mrp'.tr.toUpperCase()}:',
                    style: robotoBold.copyWith(
                      fontSize: s.mrpLabelFontSize,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    textDirection: TextDirection.ltr,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      mrpStrikethroughText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: robotoBold.copyWith(
                        fontSize: s.mrpPriceFontSize,
                        color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.72) ??
                            Theme.of(context).disabledColor,
                        decoration: TextDecoration.lineThrough,
                        decorationThickness: 2,
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ],
              ),
            ],
            if (showYouSave) ...[
              SizedBox(height: s.afterMrpGap),
              Text(
                youSaveFullText!,
                style: robotoBold.copyWith(
                  fontSize: s.saveFontSize,
                  color: saveColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                textAlign: youSaveTextAlign,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _DensitySizes {
  final double plainPriceFontSize;
  final double pillPriceFontSize;
  final double pillDiscountFontSize;
  final double mrpLabelFontSize;
  final double mrpPriceFontSize;
  final double saveFontSize;
  final double afterPillGap;
  final double afterMrpGap;
  final EdgeInsets segmentPadding;
  final double pillRadius;

  _DensitySizes({
    required this.plainPriceFontSize,
    required this.pillPriceFontSize,
    required this.pillDiscountFontSize,
    required this.mrpLabelFontSize,
    required this.mrpPriceFontSize,
    required this.saveFontSize,
    required this.afterPillGap,
    required this.afterMrpGap,
    required this.segmentPadding,
    required this.pillRadius,
  });

  factory _DensitySizes.from(ItemPriceDiscountDensity density) {
    switch (density) {
      case ItemPriceDiscountDensity.compact:
        return _DensitySizes(
          plainPriceFontSize: Dimensions.fontSizeSmall,
          pillPriceFontSize: Dimensions.fontSizeSmall,
          pillDiscountFontSize: Dimensions.fontSizeExtraSmall,
          mrpLabelFontSize: Dimensions.fontSizeExtraSmall,
          mrpPriceFontSize: Dimensions.fontSizeExtraSmall,
          saveFontSize: Dimensions.fontSizeExtraSmall,
          afterPillGap: 1,
          afterMrpGap: 1,
          segmentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          pillRadius: 5,
        );
      case ItemPriceDiscountDensity.standard:
        return _DensitySizes(
          plainPriceFontSize: Dimensions.fontSizeDefault,
          pillPriceFontSize: Dimensions.fontSizeLarge + 1,
          pillDiscountFontSize: Dimensions.fontSizeDefault,
          mrpLabelFontSize: Dimensions.fontSizeDefault,
          mrpPriceFontSize: Dimensions.fontSizeDefault,
          saveFontSize: Dimensions.fontSizeSmall + 1,
          afterPillGap: 1,
          afterMrpGap: 1,
          segmentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          pillRadius: 6,
        );
      case ItemPriceDiscountDensity.prominent:
        return _DensitySizes(
          plainPriceFontSize: Dimensions.fontSizeLarge,
          pillPriceFontSize: Dimensions.fontSizeLarge + 1,
          pillDiscountFontSize: Dimensions.fontSizeDefault,
          mrpLabelFontSize: Dimensions.fontSizeLarge,
          mrpPriceFontSize: Dimensions.fontSizeLarge,
          saveFontSize: Dimensions.fontSizeDefault,
          afterPillGap: 2,
          afterMrpGap: 2,
          segmentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          pillRadius: 6,
        );
    }
  }
}
