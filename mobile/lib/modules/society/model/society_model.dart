
class SocietyResponse {
  bool? success;
  Society? data;

  SocietyResponse({
    this.success,
    this.data,
  });

  factory SocietyResponse.fromJson(Map<String, dynamic> json) {
    return SocietyResponse(
      success: json['success'],
      data: json['data'] != null
          ? Society.fromJson(
              Map<String, dynamic>.from(json['data']),
            )
          : null,
    );
  }
}

class Society {
  String? id;
  String? name;
  String? address;
  String? city;
  String? pincode;
  String? registrationNumber;

  Society({
    this.id,
    this.name,
    this.address,
    this.city,
    this.pincode,
    this.registrationNumber,
  });

  factory Society.fromJson(Map<String, dynamic> json) {
    return Society(
      id: json['_id']?.toString(),
      name: json['name'],
      address: json['address'],
      city: json['city'],
      pincode: json['pincode'],
      registrationNumber: json['registrationNumber'],
    );
  }
}
