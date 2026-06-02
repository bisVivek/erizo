import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_loader.dart';
import 'package:sixam_mart/features/services/controllers/services_controller.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_model.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:url_launcher/url_launcher_string.dart';

class ServiceProvidersScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  const ServiceProvidersScreen({super.key, required this.categoryId, required this.categoryName});

  @override
  State<ServiceProvidersScreen> createState() => _ServiceProvidersScreenState();
}

class _ServiceProvidersScreenState extends State<ServiceProvidersScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ServicesController servicesController = Get.find<ServicesController>();
      if (servicesController.isAreaSearchActive && servicesController.searchArea.isNotEmpty) {
        servicesController.getVendorList(
          categoryId: widget.categoryId,
          area: servicesController.searchArea,
          reload: true,
        );
      } else {
        servicesController.getVendorList(categoryId: widget.categoryId, reload: true);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String displayCategory = widget.categoryName.isNotEmpty ? widget.categoryName : 'Providers';
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(RouteHelper.getServiceInquiryRoute(
          categoryId: widget.categoryId,
          categoryName: displayCategory,
        )),
        backgroundColor: const Color(0xFF8B5CF6),
        icon: const Icon(Icons.send_rounded, color: Colors.white),
        label: Text('request_service'.tr, style: robotoBold.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall)),
      ),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: Theme.of(context).textTheme.bodyLarge!.color, size: 20),
          onPressed: () => Get.back(),
        ),
        titleSpacing: 0,
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _searchController,
            onSubmitted: (_) => _onSearch(),
            decoration: InputDecoration(
              hintText: '$displayCategory Near You',
              hintStyle: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall + 0.5, color: Colors.grey[700]),
              border: InputBorder.none,
              prefixIcon: const Icon(CupertinoIcons.search, size: 18, color: Colors.grey),
              suffixIcon: IconButton(
                onPressed: _onSearch,
                icon: const Icon(Icons.search_rounded, size: 20, color: Color(0xFF1FB86A)),
              ),
            ),
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.tune_rounded, color: Color(0xFF1FB86A)),
            onSelected: (value) {
              Get.find<ServicesController>().getVendorList(
                categoryId: widget.categoryId,
                search: _searchController.text.trim(),
                reload: true,
                sortBy: value,
              );
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'rating', child: Text('Sort by rating')),
              PopupMenuItem(value: 'newest', child: Text('Sort by newest')),
              PopupMenuItem(value: 'distance', child: Text('Sort by distance')),
            ],
          ),
        ],
      ),
      body: GetBuilder<ServicesController>(builder: (servicesController) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeDefault,
                Dimensions.paddingSizeExtraSmall,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$displayCategory Near You',
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge + 1),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    servicesController.isAreaSearchActive && servicesController.searchArea.isNotEmpty
                        ? 'Showing services in ${servicesController.searchArea}'
                        : 'Trusted professionals near you',
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).disabledColor,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: servicesController.isVendorLoading && servicesController.vendorList == null
                  ? const Center(child: CustomLoaderWidget())
                  : servicesController.vendorList != null && servicesController.vendorList!.isNotEmpty
                      ? ListView.builder(
                          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                          itemCount: servicesController.vendorList!.length,
                          itemBuilder: (context, index) {
                            return _buildProviderCard(context, servicesController.vendorList![index]);
                          },
                        )
                      : Center(
                          child: Text(
                            'no_data_found'.tr,
                            style: robotoRegular.copyWith(color: Theme.of(context).disabledColor),
                          ),
                        ),
            ),
          ],
        );
      }),
    );
  }

  void _onSearch() {
    Get.find<ServicesController>().getVendorList(
      categoryId: widget.categoryId,
      search: _searchController.text.trim(),
      reload: true,
    );
  }

  Widget _buildProviderCard(BuildContext context, ServiceVendorModel vendor) {
    return InkWell(
      onTap: () => Get.toNamed(RouteHelper.getServiceVendorDetailRoute(
        vendor.id!,
        categoryId: widget.categoryId,
        categoryName: widget.categoryName,
        vendorName: vendor.businessName,
      )),
      child: Container(
        margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
        padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: vendor.imageUrl != null
                  ? CustomImage(image: vendor.imageUrl!, height: 64, width: 64, fit: BoxFit.cover)
                  : Container(
                      height: 64,
                      width: 64,
                      color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                      child: const Icon(Icons.person_rounded, size: 38, color: Color(0xFF8B5CF6)),
                    ),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(vendor.businessName ?? '', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
                  const SizedBox(height: 4),
                  if (vendor.rating != null)
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                        const SizedBox(width: 2),
                        Text(
                          vendor.rating!.toStringAsFixed(1),
                          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraSmall + 1),
                        ),
                        if (vendor.reviewsCount != null) ...[
                          const SizedBox(width: 4),
                          Text(
                            '(${vendor.reviewsCount} reviews)',
                            style: robotoRegular.copyWith(
                              fontSize: Dimensions.fontSizeExtraSmall,
                              color: Theme.of(context).disabledColor,
                            ),
                          ),
                        ],
                      ],
                    ),
                  if (vendor.experience != null && vendor.experience!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text('Experience: ${vendor.experience}', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall)),
                  ],
                  if (vendor.distance != null && vendor.distance!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text('Distance: ${vendor.distance}', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall)),
                  ],
                  if (vendor.isAvailable == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Available Now',
                        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: const Color(0xFF10B981)),
                      ),
                    ),
                ],
              ),
            ),
            if (vendor.phone != null && vendor.phone!.isNotEmpty)
              ElevatedButton(
                onPressed: () => _callVendor(vendor.phone!),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1FB86A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: const Size(0, 32),
                  elevation: 0,
                ),
                child: const Icon(Icons.call_rounded, size: 14, color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _callVendor(String phone) async {
    final String uri = 'tel:$phone';
    if (await canLaunchUrlString(uri)) {
      await launchUrlString(uri);
    }
  }
}
