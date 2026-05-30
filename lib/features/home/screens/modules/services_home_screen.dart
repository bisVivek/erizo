import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ServicesHomeScreen extends StatelessWidget {
  const ServicesHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Promotional Banner Widget
        _buildPromoBanner(context),

        // 2. Top Local Services Header
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeDefault,
            Dimensions.paddingSizeExtraSmall,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Top Local Services',
                style: robotoBold.copyWith(
                  fontSize: Dimensions.fontSizeLarge + 2,
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                ),
              ),
              InkWell(
                onTap: () {},
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    children: [
                      Text(
                        'View all',
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: const Color(0xFF1FB86A), // Emerald green
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 11,
                        color: Color(0xFF1FB86A),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // 3. Local Services Category Grid
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeExtraSmall,
          ),
          child: GridView.count(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            crossAxisCount: 2,
            childAspectRatio: 1.15,
            mainAxisSpacing: Dimensions.paddingSizeSmall,
            crossAxisSpacing: Dimensions.paddingSizeSmall,
            children: [
              _buildCategoryCard(
                context,
                title: 'Electrician',
                subtitle: 'Get instant help',
                rating: '4.8',
                icon: Icons.electrical_services_rounded,
                baseColor: const Color(0xFFFEF9C3), // soft yellow HSL
                accentColor: const Color(0xFFCA8A04),
              ),
              _buildCategoryCard(
                context,
                title: 'Plumber',
                subtitle: 'Quick & reliable',
                rating: '4.7',
                icon: Icons.plumbing_rounded,
                baseColor: const Color(0xFFDBEAFE), // soft blue HSL
                accentColor: const Color(0xFF2563EB),
              ),
              _buildCategoryCard(
                context,
                title: 'Washing Machine',
                subtitle: 'Expert care',
                rating: '4.6',
                icon: Icons.local_laundry_service_rounded,
                baseColor: const Color(0xFFD1FAE5), // soft green HSL
                accentColor: const Color(0xFF059669),
              ),
              _buildCategoryCard(
                context,
                title: 'Refrigerator',
                subtitle: 'Doorstep service',
                rating: '4.7',
                icon: Icons.kitchen_rounded,
                baseColor: const Color(0xFFE0E7FF), // soft indigo HSL
                accentColor: const Color(0xFF4F46E5),
              ),
              _buildCategoryCard(
                context,
                title: 'Tent Services',
                subtitle: 'For all occasions',
                rating: '4.6',
                icon: Icons.holiday_village_rounded,
                baseColor: const Color(0xFFFFEDD5), // soft orange HSL
                accentColor: const Color(0xFFEA580C),
              ),
              _buildCategoryCard(
                context,
                title: 'Catering Services',
                subtitle: 'Delicious & hygienic',
                rating: '4.8',
                icon: Icons.restaurant_rounded,
                baseColor: const Color(0xFFFCE7F3), // soft pink HSL
                accentColor: const Color(0xFFDB2777),
              ),
            ],
          ),
        ),

        const SizedBox(height: Dimensions.paddingSizeLarge),
      ],
    );
  }

  Widget _buildPromoBanner(BuildContext context) {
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
          colors: [
            Color(0xFFF0FDF4), // light mint green
            Color(0xFFDCFCE7), // solid soft green HSL
          ],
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
                    color: const Color(0xFF14532D), // Deep dark green
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Book trusted professionals\nat your doorstep',
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall + 0.5,
                    color: const Color(0xFF166534), // Mid green
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                ElevatedButton(
                  onPressed: () {
                    Get.toNamed(RouteHelper.getServiceProvidersRoute('Electricians'));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1FB86A), // Emerald Green
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    elevation: 1.5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Book Now',
                        style: robotoBold.copyWith(
                          color: Colors.white,
                          fontSize: Dimensions.fontSizeSmall,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 4,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  height: 90,
                  width: 90,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.6),
                    shape: BoxShape.circle,
                  ),
                ),
                const Icon(
                  Icons.handyman_rounded,
                  size: 58,
                  color: Color(0xFF1FB86A),
                ),
                Positioned(
                  bottom: 0,
                  right: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 22,
                      color: Color(0xFF10B981),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String rating,
    required IconData icon,
    required Color baseColor,
    required Color accentColor,
  }) {
    return InkWell(
      onTap: () {
        Get.toNamed(RouteHelper.getServiceProvidersRoute('${title}s'));
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: Theme.of(context).cardColor,
          border: Border.all(
            color: accentColor.withValues(alpha: 0.12),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: baseColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: accentColor,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB), // light rating yellow
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFFCD34D).withValues(alpha: 0.5),
                      width: 0.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 13),
                      const SizedBox(width: 2),
                      Text(
                        rating,
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeExtraSmall,
                          color: const Color(0xFFB45309), // Amber 700
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault - 0.5,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeExtraSmall + 0.5,
                    color: Theme.of(context).disabledColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
