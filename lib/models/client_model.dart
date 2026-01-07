import 'package:cloud_firestore/cloud_firestore.dart';

class ClientModel {
  final String id;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? profilePictureUrl;
  final double? latitude;
  final double? longitude;
  final String? address;
  final DateTime? createdAt;
  final bool pushNotifications;
  final List<String> favoriteProviders;

  ClientModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.profilePictureUrl,
    this.latitude,
    this.longitude,
    this.address,
    this.createdAt,
    this.pushNotifications = true,
    this.favoriteProviders = const [],
  });

  // Factory method to create ClientModel from Firestore document
  factory ClientModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    // Try to get location from GeoPoint first, then fall back to separate lat/lng fields
    double? lat;
    double? lng;

    if (data['location'] is GeoPoint) {
      final geoPoint = data['location'] as GeoPoint;
      lat = geoPoint.latitude;
      lng = geoPoint.longitude;
    } else {
      lat = data['latitude']?.toDouble();
      lng = data['longitude']?.toDouble();
    }

    return ClientModel(
      id: doc.id,
      fullName: data['full_name'] ?? '',
      email: data['email'] ?? '',
      phoneNumber: data['phone_number'],
      profilePictureUrl: data['profile_picture_url'],
      latitude: lat,
      longitude: lng,
      address: data['address'],
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
      pushNotifications: data['push_notifications'] ?? true,
      favoriteProviders: List<String>.from(data['favorite_providers'] ?? []),
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'profile_picture_url': profilePictureUrl,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'created_at': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
      'push_notifications': pushNotifications,
      'favorite_providers': favoriteProviders,
    };
  }

  // Create a copy with modified fields
  ClientModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? profilePictureUrl,
    double? latitude,
    double? longitude,
    String? address,
    DateTime? createdAt,
    bool? pushNotifications,
    List<String>? favoriteProviders,
  }) {
    return ClientModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      favoriteProviders: favoriteProviders ?? this.favoriteProviders,
    );
  }
}
