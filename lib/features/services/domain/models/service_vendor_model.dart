import 'package:sixam_mart/util/app_constants.dart';

class ServiceVendorModel {
  int? id;
  String? businessName;
  String? ownerName;
  String? phone;
  String? email;
  String? image;
  String? address;
  String? description;
  int? categoryId;
  String? categoryName;
  double? rating;
  int? reviewsCount;
  String? experience;
  String? distance;
  bool? isAvailable;
  String? availabilityLabel;
  List<ServiceProductModel>? products;

  ServiceVendorModel({
    this.id,
    this.businessName,
    this.ownerName,
    this.phone,
    this.email,
    this.image,
    this.address,
    this.description,
    this.categoryId,
    this.categoryName,
    this.rating,
    this.reviewsCount,
    this.experience,
    this.distance,
    this.isAvailable,
    this.availabilityLabel,
    this.products,
  });

  String? get imageUrl {
    if (image == null || image!.isEmpty) {
      return null;
    }
    if (image!.startsWith('http')) {
      return image;
    }
    return '${AppConstants.baseUrl}/storage/app/public/$image';
  }

  ServiceVendorModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    businessName = json['business_name'] ?? json['name'] ?? json['store_name'];
    ownerName = json['owner_name'];
    phone = json['phone'] ?? json['contact_number'] ?? json['mobile'];
    email = json['email'];
    image = json['image'] ?? json['logo'] ?? json['profile_image'] ?? json['cover_photo'];
    address = json['address'];
    description = json['about'] ?? json['description'];
    if (json['category'] is Map) {
      final Map category = json['category'] as Map;
      categoryId = _toInt(category['id']);
      categoryName = category['name']?.toString();
    }
    rating = _toDouble(json['rating'] ?? json['avg_rating']);
    reviewsCount = _toInt(json['reviews_count'] ?? json['total_reviews'] ?? json['rating_count']);
    experience = json['experience']?.toString() ?? json['experience_years']?.toString();
    distance = json['distance']?.toString() ?? json['distance_text']?.toString();
    final dynamic available = json['is_available'] ?? json['available'];
    if (available is String) {
      availabilityLabel = available;
      isAvailable = available.toLowerCase().contains('available');
    } else {
      isAvailable = available == 1 || available == true;
    }
    if (json['products'] != null) {
      products = <ServiceProductModel>[];
      json['products'].forEach((v) => products!.add(ServiceProductModel.fromJson(v)));
    }
  }

  static double? _toDouble(dynamic value) {
    if (value == null) {
      return null;
    }
    return double.tryParse(value.toString());
  }

  static int? _toInt(dynamic value) {
    if (value == null) {
      return null;
    }
    return int.tryParse(value.toString());
  }
}

class ServiceProductModel {
  int? id;
  String? name;
  String? description;
  double? price;
  String? image;

  ServiceProductModel({this.id, this.name, this.description, this.price, this.image});

  String? get imageUrl {
    if (image == null || image!.isEmpty) {
      return null;
    }
    if (image!.startsWith('http')) {
      return image;
    }
    return '${AppConstants.baseUrl}/storage/app/public/$image';
  }

  ServiceProductModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'] ?? json['title'];
    description = json['description'];
    price = ServiceVendorModel._toDouble(json['price'] ?? json['unit_price']);
    image = json['image'] ?? json['thumbnail'];
  }
}

class ServiceVendorListModel {
  List<ServiceVendorModel>? vendors;
  List<ServiceProductModel>? products;
  int? total;
  int? currentPage;
  int? lastPage;

  ServiceVendorListModel({
    this.vendors,
    this.products,
    this.total,
    this.currentPage,
    this.lastPage,
  });

  ServiceVendorListModel.fromJson(Map<String, dynamic> json) {
    vendors = <ServiceVendorModel>[];
    if (json['vendors'] != null) {
      json['vendors'].forEach((v) => vendors!.add(ServiceVendorModel.fromJson(v)));
    }
    products = <ServiceProductModel>[];
    if (json['products'] != null) {
      json['products'].forEach((v) => products!.add(ServiceProductModel.fromJson(v)));
    }
    total = json['total'];
    currentPage = json['current_page'];
    lastPage = json['last_page'];
  }
}
