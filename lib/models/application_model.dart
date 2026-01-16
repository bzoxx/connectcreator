class ApplicationModel {
  final int id;
  final int creatorId;
  final int campaignId;
  final String status; // pending, approved, rejected, withdrawn
  final String applicationLetter;
  final DateTime createdAt;
  
  // Extra fields for display (nullable as they depend on the query)
  final String? campaignName;
  final String? companyName;
  final String? companyLogo;
  final String? creatorName;
  final String? creatorUsername;
  final String? creatorImage;
  final String? tiktokUsername;
  final double? campaignBudget;

  ApplicationModel({
    required this.id,
    required this.creatorId,
    required this.campaignId,
    required this.status,
    this.applicationLetter = '',
    required this.createdAt,
    this.campaignName,
    this.companyName,
    this.companyLogo,
    this.creatorName,
    this.creatorUsername,
    this.creatorImage,
    this.tiktokUsername,
    this.campaignBudget,
  });

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      creatorId: int.tryParse(json['creator_id'].toString()) ?? 0,
      campaignId: int.tryParse(json['campaign_id'].toString()) ?? 0,
      status: json['status'] ?? 'pending',
      applicationLetter: json['application_letter'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now(),
      campaignName: json['app_name'],
      companyName: json['company_name'],
      companyLogo: json['company_logo'],
      creatorName: json['creator_name'],
      creatorUsername: json['creator_username'],
      creatorImage: json['creator_image'],
      tiktokUsername: json['tiktok_username'],
      campaignBudget: double.tryParse(json['campaign_budget'].toString()),
    );
  }
}
