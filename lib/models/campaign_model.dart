class CampaignModel {
  final int id;
  final int sponsorId;
  final String appName;
  final String appDescription;
  final double budget;
  final String? deadline;
  final int videoAmount;
  final String status;
  final String? companyName; // New field
  final String? companyLogo; // New field

  CampaignModel({
    required this.id,
    required this.sponsorId,
    required this.appName,
    required this.appDescription,
    required this.budget,
    this.deadline,
    this.videoAmount = 1,
    required this.status,
    this.companyName,
    this.companyLogo,
  });

  factory CampaignModel.fromJson(Map<String, dynamic> json) {
    return CampaignModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      sponsorId: int.tryParse(json['sponsor_id'].toString()) ?? 0,
      appName: json['app_name'] ?? '',
      appDescription: json['app_description'] ?? '',
      budget: double.tryParse(json['budget'].toString()) ?? 0.0,
      deadline: json['deadline'],
      videoAmount: int.tryParse(json['video_amount'].toString()) ?? 1,
      status: json['status'] ?? 'open',
      companyName: json['company_name'],
      companyLogo: json['company_logo'],
    );
  }
}
