import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/address_widget.dart';
import 'package:sixam_mart/features/banner/controllers/banner_controller.dart';
import 'package:sixam_mart/features/location/controllers/location_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/address/controllers/address_controller.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_loader.dart';
import 'package:sixam_mart/common/widgets/title_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/home/widgets/banner_view.dart';
import 'package:sixam_mart/features/home/widgets/popular_store_view.dart';

class ModuleView extends StatelessWidget {
  final SplashController splashController;
  const ModuleView({super.key, required this.splashController});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      GetBuilder<BannerController>(builder: (bannerController) {
        final bool hasFeaturedBanner = bannerController.featuredBannerList != null && bannerController.featuredBannerList!.isNotEmpty;
        final bool hasRegularBanner = bannerController.bannerImageList != null && bannerController.bannerImageList!.isNotEmpty;
        if(hasFeaturedBanner) {
          return const BannerView(isFeatured: true);
        } else if(hasRegularBanner) {
          return const BannerView(isFeatured: false);
        }
        return const SizedBox();
      }),

      splashController.moduleList != null ? splashController.moduleList!.isNotEmpty ? SizedBox(
        height: 122,
        child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall,
          Dimensions.paddingSizeSmall, Dimensions.paddingSizeExtraSmall,
        ),
        scrollDirection: Axis.horizontal,
        itemCount: splashController.moduleList!.length,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () => splashController.switchModule(index, true),
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
            child: Container(
            width: 90,
            margin: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeExtraSmall,
              vertical: Dimensions.paddingSizeSmall,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
              color: Theme.of(context).cardColor,
              border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.2), width: 1),
              boxShadow: [BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha: 0.08), spreadRadius: 1, blurRadius: 6)],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

              Container(
                height: 52, width: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.08),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: _moduleIconWidget(splashController.moduleList![index].moduleType, splashController.moduleList![index].iconFullUrl),
                  ),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),

              Text(
                splashController.moduleList![index].moduleName ?? '',
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall),
              ),

            ]),
          ),
          );
        },
      )) : Center(child: Padding(
        padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall), child: Text('no_module_found'.tr),
      )) : ModuleShimmer(isEnabled: splashController.moduleList == null),

      GetBuilder<AddressController>(builder: (locationController) {
        List<AddressModel?> addressList = [];
        if(AuthHelper.isLoggedIn() && locationController.addressList != null) {
          bool contain = false;
          if(AddressHelper.getUserAddressFromSharedPref()!.id != null) {
            for(int index=0; index<locationController.addressList!.length; index++) {
              if(locationController.addressList![index].id == AddressHelper.getUserAddressFromSharedPref()!.id) {
                contain = true;
                break;
              }
            }
          }
          if(!contain) {
            addressList.add(AddressHelper.getUserAddressFromSharedPref());
          }
          addressList.addAll(locationController.addressList!);
        } else {
          addressList.add(AddressHelper.getUserAddressFromSharedPref());
        }

        return (!AuthHelper.isLoggedIn() || locationController.addressList != null) ? Column(
          children: [
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
              child: TitleWidget(title: 'deliver_to'.tr),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
              child: _DeliverToCard(address: addressList.isNotEmpty ? addressList.first : null),
            ),
          ],
        ) : AddressShimmer(isEnabled: AuthHelper.isLoggedIn() && locationController.addressList == null);
      }),

      const PopularStoreView(isPopular: false, isFeatured: true),

      const SizedBox(height: 120),

    ]);
  }
}

class _DeliverToCard extends StatelessWidget {
  final AddressModel? address;
  const _DeliverToCard({required this.address});

  @override
  Widget build(BuildContext context) {
    final String title = address?.addressType?.tr ?? 'others'.tr;
    final String subtitle = address?.address ?? 'select_location'.tr;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.12)),
      ),
      child: InkWell(
        onTap: () => Get.find<LocationController>().navigateToLocationScreen('home'),
        child: Row(
          children: [
            Icon(Icons.grid_view_rounded, color: Theme.of(context).primaryColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: robotoRegular.copyWith(color: Theme.of(context).disabledColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _moduleIconWidget(String? moduleType, String? iconFullUrl) {
  final String normalizedType = (moduleType ?? '').toLowerCase();

  if(normalizedType == 'food') {
    return Image.asset(Images.iconBurger, fit: BoxFit.contain);
  } else if(normalizedType == 'grocery') {
    return Image.asset(Images.iconGrocery, fit: BoxFit.contain);
  } else if(normalizedType == 'services') {
    return const Icon(Icons.home_repair_service_rounded, size: 28, color: Color(0xFF8B5CF6));
  }

  return CustomImage(image: '$iconFullUrl', fit: BoxFit.contain);
}

class ModuleShimmer extends StatelessWidget {
  final bool isEnabled;
  const ModuleShimmer({super.key, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 122,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
          Dimensions.paddingSizeSmall, Dimensions.paddingSizeSmall,
          Dimensions.paddingSizeSmall, Dimensions.paddingSizeExtraSmall,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            width: 90,
            margin: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeExtraSmall,
              vertical: Dimensions.paddingSizeSmall,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
              color: Theme.of(context).cardColor,
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)],
            ),
            child: Shimmer(
              duration: const Duration(seconds: 2),
              enabled: isEnabled,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  height: 52, width: 52,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey[300]),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Container(height: 12, width: 60, color: Colors.grey[300]),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class AddressShimmer extends StatelessWidget {
  final bool isEnabled;
  const AddressShimmer({super.key, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: Dimensions.paddingSizeLarge),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
          child: TitleWidget(title: 'deliver_to'.tr),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        SizedBox(
          height: 70,
          child: ListView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: 5,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
            itemBuilder: (context, index) {
              return Container(
                width: 300,
                padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                child: Container(
                  padding: EdgeInsets.all(ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeDefault
                      : Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                    boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)],
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(
                      Icons.location_on,
                      size: ResponsiveHelper.isDesktop(context) ? 50 : 40, color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      child: Shimmer(
                        duration: const Duration(seconds: 2),
                        enabled: isEnabled,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                          Container(height: 15, width: 100, color: Colors.grey[300]),
                          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                          Container(height: 10, width: 150, color: Colors.grey[300]),
                        ]),
                      ),
                    ),
                  ]),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}


