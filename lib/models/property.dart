import 'dart:convert';

Property propertyFromJson(String str) =>
    Property.fromJson(json.decode(str)['data']);

String propertyToJson(Property data) =>
    json.encode(data.toJson());

// Individual property
class Property {
  final int id;
  final int ownerId;
  final String title;
  final String type;
  final String description;
  final String price;
  final String currency;
  final String address;
  final double? latitude;
  final double? longitude;
  final String status;
  final List<PropertyImage> images;
  final String? ownerName;
  final String? ownerPhone;
  final String? createdAt;
  final String? updatedAt;

  Property({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.type,
    required this.description,
    required this.price,
    required this.currency,
    required this.address,
    this.latitude,
    this.longitude,
    required this.status,
    this.images = const [],
    this.ownerName,
    this.ownerPhone,
    this.createdAt,
    this.updatedAt,
  });

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'],
      ownerId: json['owner_id'],
      title: json['title'] ?? '',
      type: json['type'] ?? 'house',
      description: json['description'] ?? '',
      price: json['price'].toString(),
      currency: json['currency'] ?? 'KHR',
      address: json['address'] ?? '',
      latitude: json['latitude'] == null
          ? null
          : double.parse(json['latitude'].toString()),
      longitude: json['longitude'] == null
          ? null
          : double.parse(json['longitude'].toString()),
      status: json['status'] ?? 'available',
      images: json['images'] == null
          ? []
          : (json['images'] as List)
              .map((image) => PropertyImage.fromJson(image))
              .toList(),
      ownerName: json['user']?['name'],
      ownerPhone: json['user']?['phone'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'title': title,
      'type': type,
      'description': description,
      'price': price,
      'currency': currency,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
      'images': images.map((image) => image.toJson()).toList(),
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}

// Property image
class PropertyImage {
  final int id;
  final int propertyId;
  final String imagePath;
  final bool isPrimary;

  PropertyImage({
    required this.id,
    required this.propertyId,
    required this.imagePath,
    required this.isPrimary,
  });

  factory PropertyImage.fromJson(Map<String, dynamic> json) {
    return PropertyImage(
      id: json['id'],
      propertyId: json['property_id'],
      imagePath: json['image_path'] ?? '',
      isPrimary: json['is_primary'] == true ||
          json['is_primary'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'property_id': propertyId,
      'image_path': imagePath,
      'is_primary': isPrimary,
    };
  }
}

// Paginated property list
class PropertyListResponse {
  final String message;
  final List<Property> properties;
  final int currentPage;
  final int lastPage;
  final int total;

  PropertyListResponse({
    required this.message,
    required this.properties,
    required this.currentPage,
    required this.lastPage,
    required this.total,
  });

  factory PropertyListResponse.fromJson(
      Map<String, dynamic> json) {
    final pagination = json['data'];

    return PropertyListResponse(
      message: json['message'] ?? '',
      properties: (pagination['data'] as List)
          .map((item) => Property.fromJson(item))
          .toList(),
      currentPage: pagination['current_page'] ?? 1,
      lastPage: pagination['last_page'] ?? 1,
      total: pagination['total'] ?? 0,
    );
  }
}