import 'package:sixam_mart/util/app_constants.dart';

class ServiceCategoryModel {
  int? id;
  String? name;
  String? description;
  String? image;
  int? vendorCount;

  String? get imageUrl {
    if (image == null || image!.isEmpty) {
      return null;
    }
    if (image!.startsWith('http')) {
      return image;
    }
    return '${AppConstants.baseUrl}/storage/app/public/$image';
  }

  ServiceCategoryModel({
    this.id,
    this.name,
    this.description,
    this.image,
    this.vendorCount,
  });

  ServiceCategoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    image = json['image'];
    vendorCount = json['vendor_count'];
  }
}
