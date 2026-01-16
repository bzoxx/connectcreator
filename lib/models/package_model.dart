class PackageModel {
  final int id;
  final int creatorId;
  final String packageName;
  final double price;
  final String offerDescription;
  final int videoAmount;
  final int durationDays;
  final int revisions;
  final int extraMentions;
  final String videoDuration;

  PackageModel({
    required this.id,
    required this.creatorId,
    required this.packageName,
    required this.price,
    required this.offerDescription,
    required this.videoAmount,
    required this.durationDays,
    required this.revisions,
    required this.extraMentions,
    required this.videoDuration,
  });

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    return PackageModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      creatorId: int.tryParse(json['creator_id'].toString()) ?? 0,
      packageName: json['package_name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      offerDescription: json['offer_description'] ?? '',
      videoAmount: int.tryParse(json['video_amount'].toString()) ?? 1,
      durationDays: int.tryParse(json['duration_days'].toString()) ?? 7,
      revisions: int.tryParse(json['revisions'].toString()) ?? 0,
      extraMentions: int.tryParse(json['extra_mentions'].toString()) ?? 0,
      videoDuration: json['video_duration'] ?? '60 sec',
    );
  }
}
