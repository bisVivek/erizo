import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_dropdown.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/common/widgets/footer_view.dart';
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/common/widgets/web_page_title_widget.dart';
import 'package:sixam_mart/features/address/domain/models/address_model.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/location/screens/pick_map_screen.dart';
import 'package:sixam_mart/features/services/controllers/service_vendor_registration_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/validate_check.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ServiceVendorRegistrationScreen extends StatefulWidget {
  const ServiceVendorRegistrationScreen({super.key});

  @override
  State<ServiceVendorRegistrationScreen> createState() => _ServiceVendorRegistrationScreenState();
}

class _ServiceVendorRegistrationScreenState extends State<ServiceVendorRegistrationScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  String? _countryDialCode;

  @override
  void initState() {
    super.initState();
    final splash = Get.find<SplashController>();
    _countryDialCode = CountryCode.fromCountryCode(splash.configModel!.country!).dialCode;
    _countryController.text = splash.configModel!.country ?? '';
    final controller = Get.find<ServiceVendorRegistrationController>();
    controller.loadCategories();
    controller.initLocationFromSavedAddress();
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _ownerNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _aboutController.dispose();
    _experienceController.dispose();
    super.dispose();
  }

  Future<void> _pickLocation(ServiceVendorRegistrationController controller) async {
    await Get.to(() => PickMapScreen(
      fromSignUp: false,
      fromAddAddress: false,
      canRoute: false,
      route: '',
      onPicked: (AddressModel address) {
        final lat = double.tryParse(address.latitude ?? '');
        final lng = double.tryParse(address.longitude ?? '');
        if (lat != null && lng != null) {
          controller.setLocation(lat, lng, address.address ?? '');
          if (address.address != null && address.address!.isNotEmpty && _addressController.text.isEmpty) {
            _addressController.text = address.address!;
          }
        }
        Get.back();
      },
    ));
  }

  Future<void> _submit(ServiceVendorRegistrationController controller) async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (!controller.hasLocation) {
      showCustomSnackBar('please_set_location_on_map'.tr);
      return;
    }

    final experienceYears = int.tryParse(_experienceController.text.trim());
    if (experienceYears == null || experienceYears < 0) {
      showCustomSnackBar('please_enter_valid_experience_years'.tr);
      return;
    }

    final phone = '${_countryDialCode ?? ''}${_phoneController.text.trim()}';

    final result = await controller.registerVendor(
      businessName: _businessNameController.text,
      ownerName: _ownerNameController.text,
      email: _emailController.text,
      phone: phone,
      address: _addressController.text,
      city: _cityController.text,
      state: _stateController.text,
      country: _countryController.text,
      about: _aboutController.text,
      experienceYears: experienceYears,
      latitude: controller.latitude!,
      longitude: controller.longitude!,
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
      backgroundColor: Theme.of(context).cardColor,
      appBar: CustomAppBar(title: 'service_vendor_registration'.tr),
      endDrawer: const MenuDrawer(),
      endDrawerEnableOpenDragGesture: false,
      body: GetBuilder<ServiceVendorRegistrationController>(builder: (controller) {
        final List<DropdownItem<int>> categoryItems = [];
        if (controller.categoryList != null) {
          for (int index = 0; index < controller.categoryList!.length; index++) {
            categoryItems.add(DropdownItem<int>(
              value: index,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(controller.categoryList![index].name ?? ''),
              ),
            ));
          }
        }

        return SafeArea(
          child: Column(
            children: [
              if (ResponsiveHelper.isDesktop(context)) WebScreenTitleWidget(title: 'join_as_service_vendor'.tr),
              if (!ResponsiveHelper.isDesktop(context))
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeLarge,
                    vertical: Dimensions.paddingSizeSmall,
                  ),
                  child: Text(
                    'complete_service_vendor_registration'.tr,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeSmall,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(
                    ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.paddingSizeLarge,
                  ),
                  physics: const BouncingScrollPhysics(),
                  child: FooterView(
                    child: SizedBox(
                      width: Dimensions.webMaxWidth,
                      child: controller.categoryList == null && controller.isLoading
                          ? const Center(child: Padding(
                              padding: EdgeInsets.all(Dimensions.paddingSizeExtraOverLarge),
                              child: CircularProgressIndicator(),
                            ))
                          : Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'service_vendor_info'.tr,
                                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                                  ),
                                  const SizedBox(height: Dimensions.paddingSizeDefault),
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).cardColor,
                                      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                      boxShadow: const [
                                        BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1),
                                      ],
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Dimensions.paddingSizeSmall,
                                      vertical: Dimensions.paddingSizeDefault,
                                    ),
                                    child: Column(
                                      children: [
                                        CustomTextField(
                                          labelText: 'business_name'.tr,
                                          titleText: 'enter_business_name'.tr,
                                          controller: _businessNameController,
                                          inputType: TextInputType.name,
                                          capitalization: TextCapitalization.words,
                                          prefixIcon: Icons.store_outlined,
                                          required: true,
                                          validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        CustomTextField(
                                          labelText: 'owner_name'.tr,
                                          titleText: 'enter_owner_name'.tr,
                                          controller: _ownerNameController,
                                          inputType: TextInputType.name,
                                          capitalization: TextCapitalization.words,
                                          prefixIcon: Icons.person_outline,
                                          required: true,
                                          validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        CustomTextField(
                                          titleText: 'enter_phone_number'.tr,
                                          labelText: 'phone'.tr,
                                          controller: _phoneController,
                                          inputType: TextInputType.phone,
                                          isPhone: true,
                                          onCountryChanged: (CountryCode countryCode) {
                                            _countryDialCode = countryCode.dialCode;
                                          },
                                          countryDialCode: _countryDialCode != null
                                              ? CountryCode.fromCountryCode(
                                                  Get.find<SplashController>().configModel!.country!,
                                                ).code
                                              : Get.find<LocalizationController>().locale.countryCode,
                                          required: true,
                                          validator: (value) => ValidateCheck.validatePhone(value, null),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        CustomTextField(
                                          labelText: '${'email'.tr} (${'optional'.tr})',
                                          titleText: 'enter_email'.tr,
                                          controller: _emailController,
                                          inputType: TextInputType.emailAddress,
                                          prefixIcon: Icons.email_outlined,
                                          validator: (value) => ValidateCheck.validateOptionalEmail(value),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        if (categoryItems.isNotEmpty)
                                          Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                              color: Theme.of(context).cardColor,
                                              border: Border.all(
                                                color: Theme.of(context).primaryColor,
                                                width: 0.3,
                                              ),
                                            ),
                                            child: CustomDropdown<int>(
                                              onChange: (int? value, int index) {
                                                controller.setCategoryIndex(index);
                                              },
                                              dropdownButtonStyle: DropdownButtonStyle(
                                                height: 45,
                                                padding: const EdgeInsets.symmetric(
                                                  vertical: Dimensions.paddingSizeExtraSmall,
                                                  horizontal: Dimensions.paddingSizeExtraSmall,
                                                ),
                                                primaryColor: Theme.of(context).textTheme.bodyLarge!.color,
                                              ),
                                              dropdownStyle: DropdownStyle(
                                                elevation: 10,
                                                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                                padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                                              ),
                                              items: categoryItems,
                                              child: Text('select_service_category'.tr),
                                            ),
                                          ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        CustomTextField(
                                          labelText: 'about'.tr,
                                          titleText: 'describe_your_service'.tr,
                                          controller: _aboutController,
                                          maxLines: 3,
                                          capitalization: TextCapitalization.sentences,
                                          required: true,
                                          validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        CustomTextField(
                                          labelText: 'experience_years'.tr,
                                          titleText: 'enter_experience_years'.tr,
                                          controller: _experienceController,
                                          inputType: TextInputType.number,
                                          prefixIcon: Icons.work_history_outlined,
                                          required: true,
                                          validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        CustomTextField(
                                          labelText: 'address'.tr,
                                          titleText: 'write_address'.tr,
                                          controller: _addressController,
                                          maxLines: 2,
                                          capitalization: TextCapitalization.sentences,
                                          prefixIcon: Icons.location_on_outlined,
                                          required: true,
                                          validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: CustomTextField(
                                                labelText: 'city'.tr,
                                                titleText: 'city'.tr,
                                                controller: _cityController,
                                                capitalization: TextCapitalization.words,
                                                required: true,
                                                validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                              ),
                                            ),
                                            const SizedBox(width: Dimensions.paddingSizeLarge),
                                            Expanded(
                                              child: CustomTextField(
                                                labelText: 'state'.tr,
                                                titleText: 'state'.tr,
                                                controller: _stateController,
                                                capitalization: TextCapitalization.words,
                                                required: true,
                                                validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        CustomTextField(
                                          labelText: 'country'.tr,
                                          titleText: 'country'.tr,
                                          controller: _countryController,
                                          capitalization: TextCapitalization.words,
                                          required: true,
                                          validator: (value) => ValidateCheck.validateEmptyText(value, null),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeExtraLarge),
                                        InkWell(
                                          onTap: controller.isLoading ? null : () => _pickLocation(controller),
                                          child: Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                                              border: Border.all(color: Theme.of(context).primaryColor, width: 0.5),
                                              color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.map_outlined,
                                                  color: Theme.of(context).primaryColor,
                                                ),
                                                const SizedBox(width: Dimensions.paddingSizeSmall),
                                                Expanded(
                                                  child: Text(
                                                    controller.hasLocation
                                                        ? (controller.locationLabel?.isNotEmpty == true
                                                            ? controller.locationLabel!
                                                            : 'location_selected'.tr)
                                                        : 'pick_location'.tr,
                                                    style: robotoRegular.copyWith(
                                                      color: Theme.of(context).textTheme.bodyLarge?.color,
                                                    ),
                                                  ),
                                                ),
                                                Icon(
                                                  Icons.chevron_right,
                                                  color: Theme.of(context).hintColor,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: Dimensions.paddingSizeLarge),
                                        !controller.isLoading
                                            ? CustomButton(
                                                buttonText: 'submit'.tr,
                                                onPressed: () => _submit(controller),
                                              )
                                            : const Center(child: CircularProgressIndicator()),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
