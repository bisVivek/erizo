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

class ServiceVendorReviewWidget extends StatefulWidget {
  final int vendorId;
  const ServiceVendorReviewWidget({super.key, required this.vendorId});

  @override
  State<ServiceVendorReviewWidget> createState() => _ServiceVendorReviewWidgetState();
}

class _ServiceVendorReviewWidgetState extends State<ServiceVendorReviewWidget> {
  final TextEditingController _commentController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _prefillReviewerInfo();
  }

  void _prefillReviewerInfo() {
    if (AuthHelper.isLoggedIn()) {
      final ProfileController profileController = Get.find<ProfileController>();
      final user = profileController.userInfoModel;
      if (user != null) {
        _nameController.text = '${user.fName ?? ''} ${user.lName ?? ''}'.trim();
        _emailController.text = user.email ?? '';
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ServicesController>(builder: (servicesController) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('write_a_review'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              'share_your_opinion'.tr,
              style: robotoRegular.copyWith(color: Theme.of(context).disabledColor),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            SizedBox(
              height: 32,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () => servicesController.setReviewRating(index + 1),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(
                        servicesController.reviewRating < (index + 1) ? Icons.star_border : Icons.star,
                        size: 28,
                        color: servicesController.reviewRating < (index + 1)
                            ? Theme.of(context).disabledColor
                            : const Color(0xFFF59E0B),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            MyTextField(
              controller: _commentController,
              hintText: 'write_your_review_here'.tr,
              maxLines: 4,
              capitalization: TextCapitalization.sentences,
              fillColor: Theme.of(context).disabledColor.withValues(alpha: 0.05),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            MyTextField(
              controller: _nameController,
              hintText: 'enter_your_name'.tr,
              capitalization: TextCapitalization.words,
              fillColor: Theme.of(context).disabledColor.withValues(alpha: 0.05),
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            MyTextField(
              controller: _emailController,
              hintText: 'enter_email_address'.tr,
              inputType: TextInputType.emailAddress,
              fillColor: Theme.of(context).disabledColor.withValues(alpha: 0.05),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            !servicesController.isReviewSubmitting
                ? CustomButton(
                    buttonText: 'submit'.tr,
                    onPressed: () async {
                      FocusScope.of(context).unfocus();
                      final result = await servicesController.submitServiceReview(
                        serviceVendorId: widget.vendorId,
                        comment: _commentController.text,
                        reviewerName: _nameController.text,
                        reviewerEmail: _emailController.text,
                      );
                      if (result.isSuccess) {
                        showCustomSnackBar(result.message, isError: false);
                        _commentController.clear();
                        if (!AuthHelper.isLoggedIn()) {
                          _nameController.clear();
                          _emailController.clear();
                        }
                      } else {
                        showCustomSnackBar(result.message);
                      }
                    },
                  )
                : const Center(child: CircularProgressIndicator()),
          ],
        ),
      );
    });
  }
}
