
class ServiceProviderModel {
  final String? id;
  final String? societyId;
  final String? personId;
  final String? personName;
  final String? contactNumber;
  final num? overallRating;
  final int? numberOfReviews;
  final num? basePrice;
  final List<ProviderServiceModel>? services;
  final List<ProviderRatingModel>? ratings;

  ServiceProviderModel({
    this.id,
    this.societyId,
    this.personId,
    this.personName,
    this.contactNumber,
    this.overallRating,
    this.numberOfReviews,
    this.basePrice,
    this.services,
    this.ratings,
  });

  factory ServiceProviderModel.fromJson(Map<String, dynamic> json) {
    return ServiceProviderModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      societyId: json['societyId']?.toString(),
      personId: json['personId']?.toString(),
      personName: json['personName']?.toString(),
      contactNumber: json['contactNumber']?.toString(),
      overallRating: _toNum(json['overallRating']),
      numberOfReviews: _toInt(json['numberOfReviews']),
      basePrice: _toNum(json['basePrice']),
      services: (json['services'] as List<dynamic>?)
          ?.map(
            (item) => ProviderServiceModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
      ratings: (json['ratings'] as List<dynamic>?)
          ?.map(
            (item) => ProviderRatingModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  num? priceForService(String serviceId) {
    final matchingService = services?.where(
      (item) => item.serviceId == serviceId,
    );

    if (matchingService != null && matchingService.isNotEmpty) {
      return matchingService.first.basePrice;
    }

    return basePrice;
  }

  static num? _toNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '');
  }

  static int? _toInt(dynamic value) {
    if (value is int) return value;
    return int.tryParse(value?.toString() ?? '');
  }
}

class ProviderServiceModel {
  final String? serviceId;
  final String? serviceTitle;
  final String? serviceDescription;
  final num? basePrice;

  ProviderServiceModel({
    this.serviceId,
    this.serviceTitle,
    this.serviceDescription,
    this.basePrice,
  });

  factory ProviderServiceModel.fromJson(Map<String, dynamic> json) {
    return ProviderServiceModel(
      serviceId: json['serviceId']?.toString(),
      serviceTitle: json['serviceTitle']?.toString(),
      serviceDescription: json['serviceDescription']?.toString(),
      basePrice: ServiceProviderModel._toNum(json['basePrice']),
    );
  }
}

class ProviderRatingModel {
  final String? id;
  final String? flatId;
  final num? rating;
  final String? review;
  final DateTime? createdAt;

  ProviderRatingModel({
    this.id,
    this.flatId,
    this.rating,
    this.review,
    this.createdAt,
  });

  factory ProviderRatingModel.fromJson(Map<String, dynamic> json) {
    return ProviderRatingModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      flatId: json['flatId']?.toString(),
      rating: ServiceProviderModel._toNum(json['rating']),
      review: json['review']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
