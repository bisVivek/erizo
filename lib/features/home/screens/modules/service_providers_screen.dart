import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ServiceProvidersScreen extends StatefulWidget {
  final String categoryName;
  const ServiceProvidersScreen({super.key, required this.categoryName});

  @override
  State<ServiceProvidersScreen> createState() => _ServiceProvidersScreenState();
}

class _ServiceProvidersScreenState extends State<ServiceProvidersScreen> {
  // Mock data states
  final List<bool> _isFavoriteList = [false, false, true, false]; // Pappu is favorite by default
  final List<String> _baseNames = ['Ashok', 'Ganga', 'Pappu', 'Ravi'];

  @override
  Widget build(BuildContext context) {
    // Normalise category name (e.g., "Electricians", "Plumbers")
    String displayCategory = widget.categoryName.isNotEmpty ? widget.categoryName : 'Providers';
    String singularCategory = displayCategory.endsWith('s') 
        ? displayCategory.substring(0, displayCategory.length - 1) 
        : displayCategory;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // sleek grayish background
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
            color: const Color(0xFFF1F5F9), // clean slate gray input bg
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(CupertinoIcons.search, size: 18, color: Colors.grey),
              ),
              Expanded(
                child: Text(
                  '$displayCategory Near You',
                  style: robotoRegular.copyWith(
                    fontSize: Dimensions.fontSizeSmall + 0.5,
                    color: Colors.grey[700],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.tune_rounded, size: 18, color: Color(0xFF1FB86A)),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subtitle Header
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
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeLarge + 1,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Trusted professionals near you',
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).disabledColor,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 14,
                      color: Color(0xFF10B981), // Emerald/Green Check
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Scrollable Provider List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              itemCount: _baseNames.length,
              itemBuilder: (context, index) {
                String fullName = '${_baseNames[index]} $singularCategory';
                bool showDistance = (index == 0 || index == 2); // Ashok and Pappu have distances in the mockup
                
                return _buildProviderCard(
                  context,
                  index: index,
                  name: fullName,
                  rating: '4.8',
                  reviewsCount: '120',
                  experience: '10 years',
                  distance: showDistance ? '1.2 km' : null,
                  isAvailable: true,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProviderCard(
    BuildContext context, {
    required int index,
    required String name,
    required String rating,
    required String reviewsCount,
    required String experience,
    String? distance,
    required bool isAvailable,
  }) {
    bool isFav = _isFavoriteList[index];

    return Container(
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
          // 1. Avatar with Availability Badge
          Stack(
            children: [
              Container(
                height: 64,
                width: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF8B5CF6).withValues(alpha: 0.2),
                      const Color(0xFF8B5CF6).withValues(alpha: 0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  size: 38,
                  color: Color(0xFF8B5CF6),
                ),
              ),
              if (isAvailable)
                Positioned(
                  bottom: 2,
                  right: 2,
                  child: Container(
                    height: 12,
                    width: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981), // Emerald green online dot
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),

          // 2. Center Content Block
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Theme.of(context).textTheme.bodyLarge!.color,
                  ),
                ),
                const SizedBox(height: 4),

                // Star Rating & Badge row
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 14),
                    const SizedBox(width: 2),
                    Text(
                      rating,
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraSmall + 1),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '($reviewsCount reviews)',
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeExtraSmall,
                        color: Theme.of(context).disabledColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5), // Light mint green HSL
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: const Color(0xFF10B981).withValues(alpha: 0.2),
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        'Top Rated',
                        style: robotoBold.copyWith(
                          fontSize: 8.5,
                          color: const Color(0xFF047857), // Green 700
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Specs: Exp, Distance, Available tag
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        'Experience: $experience',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeExtraSmall + 0.5,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                    if (distance != null) ...[
                      const SizedBox(width: 6),
                      Text('•', style: TextStyle(color: Colors.grey[400], fontSize: 10)),
                      const SizedBox(width: 6),
                      Text(
                        'Distance: $distance',
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeExtraSmall + 0.5,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),

                // Availability tag
                Text(
                  'Available Now',
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeExtraSmall + 0.5,
                    color: const Color(0xFF10B981), // green available status
                  ),
                ),
              ],
            ),
          ),

          // 3. Right Block: Favorite & Call actions
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Favorite icon
              InkWell(
                onTap: () {
                  setState(() {
                    _isFavoriteList[index] = !_isFavoriteList[index];
                  });
                },
                borderRadius: BorderRadius.circular(15),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(
                    isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    size: 20,
                    color: isFav ? const Color(0xFFEF4444) : Colors.grey[400],
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Call Button
              ElevatedButton(
                onPressed: () => _showCallConfirmation(context, name),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1FB86A), // Emerald green call button
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  minimumSize: const Size(0, 32),
                  elevation: 0,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.call_rounded, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      'Call',
                      style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeExtraSmall + 1,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCallConfirmation(BuildContext context, String providerName) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 4,
                width: 40,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFF0FDF4),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.call_rounded,
                  size: 40,
                  color: Color(0xFF1FB86A),
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text(
                'Connect with Professional',
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
              ),
              const SizedBox(height: 8),
              Text(
                'Would you like to initiate a secure direct phone call to $providerName?',
                textAlign: TextAlign.center,
                style: robotoRegular.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraLarge),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        side: const BorderSide(color: Colors.grey),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'Cancel',
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: Colors.grey[800],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Get.snackbar(
                          'Calling Professional',
                          'Initiating connection with $providerName...',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: const Color(0xFF1FB86A),
                          colorText: Colors.white,
                          icon: const Icon(Icons.phone_in_talk_rounded, color: Colors.white),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1FB86A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      child: Text(
                        'Call Now',
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}
