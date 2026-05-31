import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_loader.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/home/widgets/service_vendor_review_widget.dart';
import 'package:sixam_mart/features/services/controllers/services_controller.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_model.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:url_launcher/url_launcher_string.dart';

class ServiceVendorDetailScreen extends StatefulWidget {
  final int vendorId;
  final int? categoryId;
  final String? categoryName;
  final String? vendorName;

  const ServiceVendorDetailScreen({
    super.key,
    required this.vendorId,
    this.categoryId,
    this.categoryName,
    this.vendorName,
  });

  @override
  State<ServiceVendorDetailScreen> createState() => _ServiceVendorDetailScreenState();
}

class _ServiceVendorDetailScreenState extends State<ServiceVendorDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<ServicesController>().getVendorDetails(widget.vendorId);
    });
  }

  void _openInquiry(ServiceVendorModel vendor) {
    final int? categoryId = widget.categoryId;
    if (categoryId == null || categoryId <= 0) {
      showCustomSnackBar('sorry_something_went_wrong'.tr);
      return;
    }
    Get.toNamed(RouteHelper.getServiceInquiryRoute(
      categoryId: categoryId,
      categoryName: widget.categoryName ?? '',
      vendorId: vendor.id,
      vendorName: vendor.businessName ?? widget.vendorName,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('provider_details'.tr, style: robotoMedium),
        centerTitle: true,
      ),
      body: GetBuilder<ServicesController>(builder: (servicesController) {
        if (servicesController.isLoading) {
          return const Center(child: CustomLoaderWidget());
        }
        if (servicesController.vendorDetails == null) {
          return Center(child: Text('no_data_found'.tr, style: robotoRegular));
        }

        final ServiceVendorModel vendor = servicesController.vendorDetails!;
        final bool canRequestService = widget.categoryId != null && widget.categoryId! > 0;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: vendor.imageUrl != null
                        ? CustomImage(image: vendor.imageUrl!, height: 80, width: 80, fit: BoxFit.cover)
                        : Container(
                            height: 80,
                            width: 80,
                            color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                            child: Icon(Icons.person_rounded, size: 42, color: Theme.of(context).primaryColor),
                          ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(vendor.businessName ?? '', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                        if (vendor.rating != null) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '${vendor.rating!.toStringAsFixed(1)} (${vendor.reviewsCount ?? 0} reviews)',
                                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              if (vendor.description != null && vendor.description!.isNotEmpty) ...[
                const SizedBox(height: Dimensions.paddingSizeLarge),
                Text('description'.tr, style: robotoBold),
                const SizedBox(height: 6),
                Text(vendor.description!, style: robotoRegular),
              ],
              if (vendor.address != null && vendor.address!.isNotEmpty) ...[
                const SizedBox(height: Dimensions.paddingSizeDefault),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_on_outlined, size: 18, color: Theme.of(context).disabledColor),
                    const SizedBox(width: 6),
                    Expanded(child: Text(vendor.address!, style: robotoRegular)),
                  ],
                ),
              ],
              if (vendor.phone != null && vendor.phone!.isNotEmpty || canRequestService) ...[
                const SizedBox(height: Dimensions.paddingSizeLarge),
                Row(
                  children: [
                    if (vendor.phone != null && vendor.phone!.isNotEmpty)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => launchUrlString('tel:${vendor.phone}'),
                          icon: const Icon(Icons.call_rounded, color: Colors.white, size: 18),
                          label: Text('call_now'.tr, style: robotoBold.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1FB86A),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    if (vendor.phone != null && vendor.phone!.isNotEmpty && canRequestService)
                      const SizedBox(width: Dimensions.paddingSizeSmall),
                    if (canRequestService)
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _openInquiry(vendor),
                          icon: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
                          label: Text(
                            'request_service'.tr,
                            style: robotoBold.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF8B5CF6),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: Dimensions.paddingSizeLarge),
              ServiceVendorReviewWidget(vendorId: widget.vendorId),
              if (vendor.products != null && vendor.products!.isNotEmpty) ...[
                const SizedBox(height: Dimensions.paddingSizeLarge),
                Text('Services', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: vendor.products!.length,
                  separatorBuilder: (_, __) => const SizedBox(height: Dimensions.paddingSizeSmall),
                  itemBuilder: (context, index) {
                    final product = vendor.products![index];
                    return Container(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        children: [
                          if (product.imageUrl != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CustomImage(image: product.imageUrl!, height: 56, width: 56, fit: BoxFit.cover),
                            ),
                          const SizedBox(width: Dimensions.paddingSizeSmall),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name ?? '', style: robotoMedium),
                                if (product.description != null && product.description!.isNotEmpty)
                                  Text(
                                    product.description!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: robotoRegular.copyWith(
                                      fontSize: Dimensions.fontSizeSmall,
                                      color: Theme.of(context).disabledColor,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (product.price != null)
                            Text(
                              PriceConverter.convertPrice(product.price),
                              style: robotoBold.copyWith(color: Theme.of(context).primaryColor),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );
      }),
    );
  }
}
