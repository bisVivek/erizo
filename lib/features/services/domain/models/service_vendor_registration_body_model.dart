class ServiceVendorRegistrationBodyModel {
  final String businessName;
  final String ownerName;
  final String email;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String country;
  final int serviceCategoryId;
  final String about;
  final int experienceYears;
  final double latitude;
  final double longitude;

  ServiceVendorRegistrationBodyModel({
    required this.businessName,
    required this.ownerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.serviceCategoryId,
    required this.about,
    required this.experienceYears,
    required this.latitude,
    required this.longitude,
  });

  Map<String, dynamic> toJson() {
    return {
      'business_name': businessName,
      'owner_name': ownerName,
      'email': email,
      'phone': phone,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'service_category_id': serviceCategoryId,
      'about': about,
      'experience_years': experienceYears,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
