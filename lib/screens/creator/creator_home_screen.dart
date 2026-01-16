import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/campaign_model.dart';
import '../../models/user_role.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/gradient_button.dart';
import '../chat_screen.dart';

class CreatorHomeScreen extends StatefulWidget {
  final UserModel user;
  const CreatorHomeScreen({super.key, required this.user});

  @override
  State<CreatorHomeScreen> createState() => _CreatorHomeScreenState();
}

class _CreatorHomeScreenState extends State<CreatorHomeScreen> {
  bool _isLoading = true;
  List<CampaignModel> _feed = [];

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    final result = await ApiService.getFeed();
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['status'] == true) {
          _feed = (result['data'] as List)
              .map((e) => CampaignModel.fromJson(e))
              .toList();
        }
      });
    }
  }

  Future<void> _startChat(CampaignModel campaign) async {
    final result = await ApiService.createChat(
      sponsorId: campaign.sponsorId,
      creatorId: widget.user.id,
    );

    if (!mounted) return;

    if (result['status'] == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatId: int.parse(result['id'].toString()),
            otherUserName: campaign.companyName ?? 'Sponsor',
            myRole: UserRole.creator,
            myId: widget.user.id,
            otherUserId: campaign.sponsorId,
            otherUserImage: campaign.companyLogo,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Failed to start chat')),
      );
    }
  }

  void _showApplyDialog(CampaignModel campaign) {
    final letterController = TextEditingController();
    bool isApplying = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Apply to ${campaign.appName}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Budget: \$${campaign.budget}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextField(
                controller: letterController,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Why are you a good fit?',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            isApplying
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: () async {
                      setState(() => isApplying = true);
                      
                      final result = await ApiService.applyToCampaign({
                        'creator_id': widget.user.id,
                        'campaign_id': campaign.id,
                        'application_letter': letterController.text,
                      });

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(result['message'] ?? 'Applied!')),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.tealStart),
                    child: const Text('Send Application'),
                  ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Find Campaigns', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadFeed();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.tealStart))
          : _feed.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _feed.length,
                  itemBuilder: (context, index) {
                    final campaign = _feed[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.grey[200],
                                  backgroundImage: campaign.companyLogo != null && campaign.companyLogo!.isNotEmpty 
                                    ? NetworkImage('https://dormederes.com/connectcreator/${campaign.companyLogo}') 
                                    : null,
                                  child: campaign.companyLogo == null 
                                    ? const Icon(Icons.business, color: Colors.grey) 
                                    : null,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        campaign.appName,
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                      if (campaign.companyName != null)
                                        Text(
                                          campaign.companyName!,
                                          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                                        ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.tealStart.withAlpha(25),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '\$${campaign.budget}',
                                    style: const TextStyle(
                                      color: AppColors.tealStart,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(campaign.appDescription, style: const TextStyle(color: AppColors.textSecondary)),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.video_library_outlined, size: 16, color: AppColors.textSecondary),
                                    const SizedBox(width: 4),
                                    Text('${campaign.videoAmount} Videos'),
                                  ],
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: () => _startChat(campaign), 
                                      icon: const Icon(Icons.chat_bubble_outline, color: AppColors.tealStart),
                                      tooltip: 'Message Sponsor',
                                    ),
                                    const SizedBox(width: 8),
                                    GradientButton(
                                      text: 'Apply Now',
                                      onPressed: () => _showApplyDialog(campaign),
                                      width: 120,
                                      height: 36,
                                      color: AppColors.coralRed,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off, size: 64, color: AppColors.textSecondary.withAlpha(100)),
          const SizedBox(height: 16),
          const Text(
            'No campaigns found',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          const Text('Check back later for new opportunities!', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
