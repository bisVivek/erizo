class ServiceInquiryBodyModel {
  final String userName;
  final String userPhone;
  final String userEmail;
  final int serviceCategoryId;
  final int? serviceVendorId;
  final String details;
  final String address;
  final double latitude;
  final double longitude;
  final String type;

  ServiceInquiryBodyModel({
    required this.userName,
    required this.userPhone,
    required this.userEmail,
    required this.serviceCategoryId,
    this.serviceVendorId,
    required this.details,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.type = 'inquiry',
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'user_name': userName,
      'user_phone': userPhone,
      'user_email': userEmail,
      'service_category_id': serviceCategoryId,
      'details': details,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'type': type,
    };
    if (serviceVendorId != null && serviceVendorId! > 0) {
      data['service_vendor_id'] = serviceVendorId;
    }
    return data;
  }
}
