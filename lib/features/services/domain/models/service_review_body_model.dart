class ServiceReviewBodyModel {
  final int serviceVendorId;
  final int rating;
  final String comment;
  final String reviewerName;
  final String reviewerEmail;

  ServiceReviewBodyModel({
    required this.serviceVendorId,
    required this.rating,
    required this.comment,
    required this.reviewerName,
    required this.reviewerEmail,
  });

  Map<String, dynamic> toJson() {
    return {
      'service_vendor_id': serviceVendorId,
      'rating': rating,
      'comment': comment,
      'reviewer_name': reviewerName,
      'reviewer_email': reviewerEmail,
    };
  }

  factory ServiceReviewBodyModel.fromJson(Map<String, dynamic> json) {
    return ServiceReviewBodyModel(
      serviceVendorId: json['service_vendor_id'],
      rating: json['rating'],
      comment: json['comment'] ?? '',
      reviewerName: json['reviewer_name'] ?? '',
      reviewerEmail: json['reviewer_email'] ?? '',
    );
  }
}
