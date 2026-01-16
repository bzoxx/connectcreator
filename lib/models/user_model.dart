import 'user_role.dart';

class UserModel {
  final int id;
  final String username;
  final String phone;
  final UserRole role;
  final bool isVerified;
  final String? fullName;
  final String? tiktokUsername;
  final int? followersEstimate;
  final String? bio;
  final String? profileImage;
  final String? companyName;
  final String? companyDescription;
  final String? website;

  UserModel({
    required this.id,
    required this.username,
    required this.phone,
    required this.role,
    required this.isVerified,
    this.fullName,
    this.tiktokUsername,
    this.followersEstimate,
    this.bio,
    this.profileImage,
    this.companyName,
    this.companyDescription,
    this.website,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      username: json['username'],
      phone: json['phone'] ?? '',
      role: json['role'] == 'sponsor' ? UserRole.sponsor : UserRole.creator,
      isVerified: json['is_verified'] == 1 || 
                  json['is_verified'] == true || 
                  json['is_verified'] == '1',
      fullName: json['full_name'],
      tiktokUsername: json['tiktok_username'],
      followersEstimate: int.tryParse(json['followers_estimate']?.toString() ?? '0'),
      bio: json['bio'],
      profileImage: json['profile_image'],
      companyName: json['company_name'],
      companyDescription: json['company_description'],
      website: json['website'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'phone': phone,
      'role': role == UserRole.sponsor ? 'sponsor' : 'creator',
      'is_verified': isVerified,
      'full_name': fullName,
      'tiktok_username': tiktokUsername,
      'followers_estimate': followersEstimate,
      'bio': bio,
      'profile_image': profileImage,
      'company_name': companyName,
      'company_description': companyDescription,
      'website': website,
    };
  }
}

