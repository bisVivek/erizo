import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_loader.dart';
import 'package:sixam_mart/features/services/controllers/services_controller.dart';
import 'package:sixam_mart/features/services/domain/models/service_category_model.dart';
import 'package:sixam_mart/features/services/domain/models/service_vendor_model.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ServicesHomeScreen extends StatefulWidget {
  const ServicesHomeScreen({super.key});

  @override
  State<ServicesHomeScreen> createState() => _ServicesHomeScreenState();
}

class _ServicesHomeScreenState extends State<ServicesHomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ServicesController controller = Get.find<ServicesController>();
      if (controller.categoryList == null) {
        controller.loadHomeData(true);
      }
      final String? area = ServicesController.extractAreaFromAddress(controller.getUserAddressText());
      if (area != null && area.isNotEmpty) {
        _searchController.text = area;
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onAreaSearch() {
    final String area = _searchController.text.trim();
    if (area.isEmpty) {
      Get.find<ServicesController>().clearAreaSearch();
      return;
    }
    Get.find<ServicesController>().searchByArea(area);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ServicesController>(builder: (servicesController) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPromoBanner(context, servicesController),
          _buildSearchBar(context),
          if (!servicesController.isAreaSearchActive &&
              servicesController.topVendorList != null &&
              servicesController.topVendorList!.isNotEmpty)
            _buildTopVendorsSection(context, servicesController),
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
                  servicesController.isAreaSearchActive
                      ? 'Services in ${servicesController.searchArea}'
                      : 'Local Services',
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeLarge + 2,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
                if (servicesController.isAreaSearchActive) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Categories available in this area',
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).disabledColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (servicesController.isAreaSearchLoading ||
              (servicesController.isLoading && servicesController.categoryList == null))
            const Padding(
              padding: EdgeInsets.all(Dimensions.paddingSizeLarge),
              child: Center(child: CustomLoaderWidget()),
            )
          else if (servicesController.displayedCategoryList != null &&
              servicesController.displayedCategoryList!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
                vertical: Dimensions.paddingSizeExtraSmall,
              ),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.92,
                  mainAxisSpacing: Dimensions.paddingSizeDefault,
                  crossAxisSpacing: Dimensions.paddingSizeDefault,
                ),
                itemCount: servicesController.displayedCategoryList!.length,
                itemBuilder: (context, index) {
                  return _buildCategoryCard(
                    context,
                    servicesController,
                    servicesController.displayedCategoryList![index],
                    index,
                  );
                },
              ),
            )
          else if (!servicesController.isLoading && !servicesController.isAreaSearchLoading)
            Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Text(
                'no_data_found'.tr,
                style: robotoRegular.copyWith(color: Theme.of(context).disabledColor),
              ),
            ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
        ],
      );
    });
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
        Dimensions.paddingSizeDefault,
        Dimensions.paddingSizeSmall,
      ),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.35), width: 1),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.12),
              blurRadius: 8,
              spreadRadius: 0.5,
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          onSubmitted: (_) => _onAreaSearch(),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search area (e.g. Dehradun)',
            hintStyle: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).hintColor,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
            prefixIcon: Icon(
              CupertinoIcons.search,
              size: 22,
              color: Theme.of(context).primaryColor,
            ),
            suffixIcon: IconButton(
              onPressed: _onAreaSearch,
              icon: Icon(Icons.search_rounded, color: Theme.of(context).primaryColor, size: 22),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPromoBanner(BuildContext context, ServicesController servicesController) {
    final ServiceCategoryModel? firstCategory =
        servicesController.categoryList != null && servicesController.categoryList!.isNotEmpty
            ? servicesController.categoryList!.first
            : null;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFF0FDF4), Color(0xFFDCFCE7)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF15803D).withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Services, Anytime!',
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeLarge + 1,
                    color: const Color(0xFF14532D),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Book trusted professionals\nat your doorstep',
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall + 0.5,
                    color: const Color(0xFF166534),
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                if (firstCategory != null)
                  ElevatedButton(
                    onPressed: () {
                      Get.toNamed(RouteHelper.getServiceInquiryRoute(
                        categoryId: firstCategory.id!,
                        categoryName: firstCategory.name ?? '',
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1FB86A),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      elevation: 1.5,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'request_service'.tr,
                          style: robotoBold.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeSmall),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const Expanded(
            flex: 4,
            child: Icon(Icons.handyman_rounded, size: 58, color: Color(0xFF1FB86A)),
          ),
        ],
      ),
    );
  }

  Widget _buildTopVendorsSection(BuildContext context, ServicesController servicesController) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeSmall,
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeExtraSmall,
          ),
          child: Text(
            'Top Rated Professionals',
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),
        ),
        SizedBox(
          height: 118,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            itemCount: servicesController.topVendorList!.length,
            itemBuilder: (context, index) {
              final ServiceVendorModel vendor = servicesController.topVendorList![index];
              return InkWell(
                onTap: () => Get.toNamed(RouteHelper.getServiceVendorDetailRoute(vendor.id!)),
                child: Container(
                  width: 92,
                  margin: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.12)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: vendor.imageUrl != null
                            ? CustomImage(image: vendor.imageUrl!, height: 48, width: 48, fit: BoxFit.cover)
                            : Container(
                                height: 48,
                                width: 48,
                                color: const Color(0xFF8B5CF6).withValues(alpha: 0.12),
                                child: const Icon(Icons.person_rounded, color: Color(0xFF8B5CF6)),
                              ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        vendor.businessName ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    ServicesController servicesController,
    ServiceCategoryModel category,
    int index,
  ) {
    final _CategoryStyle style = _categoryStyle(index);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Get.toNamed(RouteHelper.getServiceProvidersRoute(
            categoryId: category.id!,
            categoryName: category.name ?? '',
          ));
        },
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Center(
                    child: category.imageUrl != null
                        ? CustomImage(
                            image: category.imageUrl!,
                            height: double.infinity,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          )
                        : Icon(style.icon, size: 56, color: style.accentColor.withValues(alpha: 0.85)),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  category.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Colors.black,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryStyle {
  final Color baseColor;
  final Color accentColor;
  final IconData icon;
  const _CategoryStyle(this.baseColor, this.accentColor, this.icon);
}

_CategoryStyle _categoryStyle(int index) {
  const styles = [
    _CategoryStyle(Color(0xFFFEF9C3), Color(0xFFCA8A04), Icons.electrical_services_rounded),
    _CategoryStyle(Color(0xFFDBEAFE), Color(0xFF2563EB), Icons.plumbing_rounded),
    _CategoryStyle(Color(0xFFD1FAE5), Color(0xFF059669), Icons.local_laundry_service_rounded),
    _CategoryStyle(Color(0xFFE0E7FF), Color(0xFF4F46E5), Icons.kitchen_rounded),
    _CategoryStyle(Color(0xFFFFEDD5), Color(0xFFEA580C), Icons.holiday_village_rounded),
    _CategoryStyle(Color(0xFFFCE7F3), Color(0xFFDB2777), Icons.restaurant_rounded),
  ];
  return styles[index % styles.length];
}
