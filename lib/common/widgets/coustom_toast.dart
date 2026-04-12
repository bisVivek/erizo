import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class CustomToast extends StatelessWidget {
  final String text;
  final bool isError;
  /// Amber/orange “inventory limit” banner (e.g. max stock reached).
  final bool isWarning;
  final Color textColor;
  final double borderRadius;
  final EdgeInsets padding;

  const CustomToast({
    super.key,
    required this.text,
    this.textColor = Colors.white,
    this.borderRadius = 30,
    this.padding = const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
    this.isError = true,
    this.isWarning = false,
  });

  static const Color _warningBg = Color(0xFFFFF9E6);
  static const Color _warningBorder = Color(0xFFFF9800);
  static const Color _warningForeground = Color(0xFFE65100);

  @override
  Widget build(BuildContext context) {
    final bool warning = isWarning;
    final EdgeInsets horizontalMargin = EdgeInsets.only(
      right: ResponsiveHelper.isDesktop(Get.context) ? Get.context!.width * 0.7 : Dimensions.paddingSizeLarge,
      left: Dimensions.paddingSizeLarge,
    );

    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 40.0),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: horizontalMargin,
            child: warning
                ? Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: _warningBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _warningBorder, width: 1),
                    ),
                    padding: padding,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: _warningForeground, size: 22),
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                        Expanded(
                          child: Text(
                            text,
                            style: robotoRegular.copyWith(color: _warningForeground, fontSize: Dimensions.fontSizeDefault),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  )
                : Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF334257),
                      borderRadius: BorderRadius.circular(borderRadius),
                    ),
                    padding: padding,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(isError ? CupertinoIcons.multiply_circle_fill : Icons.check_circle, color: isError ? const Color(0xffFF9090).withValues(alpha: 0.5) : AppConstants.defaultLightPrimary, size: 20),
                      const SizedBox(width: Dimensions.paddingSizeSmall),

                      Flexible(child: Text(text, style: robotoRegular.copyWith(color: textColor), maxLines: 3, overflow: TextOverflow.ellipsis)),
                    ]),
                  ),
          ),
        ),
      ),
    );
  }
}