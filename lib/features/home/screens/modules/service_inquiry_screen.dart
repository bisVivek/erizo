import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/my_text_field.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/services/controllers/services_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ServiceInquiryScreen extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final int? vendorId;
  final String? vendorName;

  const ServiceInquiryScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    this.vendorId,
    this.vendorName,
  });

  @override
  State<ServiceInquiryScreen> createState() => _ServiceInquiryScreenState();
}

class _ServiceInquiryScreenState extends State<ServiceInquiryScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _detailsController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillForm();
  }

  void _prefillForm() {
    final ServicesController servicesController = Get.find<ServicesController>();
    final address = servicesController.getUserAddressText();
    if (address != null && address.isNotEmpty) {
      _addressController.text = address;
    }

    if (AuthHelper.isLoggedIn()) {
      final user = Get.find<ProfileController>().userInfoModel;
      if (user != null) {
        _nameController.text = '${user.fName ?? ''} ${user.lName ?? ''}'.trim();
        _emailController.text = user.email ?? '';
        _phoneController.text = user.phone ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _detailsController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final ServicesController controller = Get.find<ServicesController>();
    final latLng = controller.getUserLatLngForInquiry();

    final result = await controller.submitServiceInquiry(
      serviceCategoryId: widget.categoryId,
      serviceVendorId: widget.vendorId,
      userName: _nameController.text,
      userPhone: _phoneController.text,
      userEmail: _emailController.text,
      details: _detailsController.text,
      address: _addressController.text,
      latitude: latLng.$1,
      longitude: latLng.$2,
    );

    if (result.isSuccess) {
      showCustomSnackBar(result.message, isError: false);
      Get.back();
    } else {
      showCustomSnackBar(result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('service_inquiry'.tr, style: robotoMedium),
        centerTitle: true,
      ),
      body: GetBuilder<ServicesController>(builder: (servicesController) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                  border: Border.all(color: const Color(0xFF1FB86A).withValues(alpha: 0.2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('request_service'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.category_outlined, size: 18, color: Color(0xFF1FB86A)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.categoryName,
                            style: robotoMedium,
                          ),
                        ),
                      ],
                    ),
                    if (widget.vendorName != null && widget.vendorName!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 18, color: Color(0xFF8B5CF6)),
                          const SizedBox(width: 6),
                          Expanded(child: Text(widget.vendorName!, style: robotoRegular)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              MyTextField(
                controller: _nameController,
                hintText: 'enter_your_name'.tr,
                capitalization: TextCapitalization.words,
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              MyTextField(
                controller: _phoneController,
                hintText: 'enter_phone_number'.tr,
                inputType: TextInputType.phone,
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              MyTextField(
                controller: _emailController,
                hintText: 'enter_email_address'.tr,
                inputType: TextInputType.emailAddress,
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              MyTextField(
                controller: _detailsController,
                hintText: 'describe_your_requirement'.tr,
                maxLines: 4,
                capitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              MyTextField(
                controller: _addressController,
                hintText: 'address'.tr,
                maxLines: 2,
                capitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              !servicesController.isInquirySubmitting
                  ? CustomButton(buttonText: 'submit'.tr, onPressed: _submit)
                  : const Center(child: CircularProgressIndicator()),
            ],
          ),
        );
      }),
    );
  }
}
