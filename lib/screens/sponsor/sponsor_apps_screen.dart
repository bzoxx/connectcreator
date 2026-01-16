import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/user_role.dart';
import '../../models/application_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../chat_screen.dart';

class SponsorAppsScreen extends StatefulWidget {
  final UserModel user;
  const SponsorAppsScreen({super.key, required this.user});

  @override
  State<SponsorAppsScreen> createState() => _SponsorAppsScreenState();
}

class _SponsorAppsScreenState extends State<SponsorAppsScreen> {
  bool _isLoading = true;
  List<ApplicationModel> _apps = [];

  @override
  void initState() {
    super.initState();
    _loadApps();
  }

  Future<void> _loadApps() async {
    final result = await ApiService.getApplications(
      userId: widget.user.id,
      role: UserRole.sponsor,
    );
    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['status'] == true) {
          _apps = (result['data'] as List)
              .map((e) => ApplicationModel.fromJson(e))
              .toList();
        }
      });
    }
  }

  Future<void> _startChat(ApplicationModel app) async {
    // Show loading?
    final result = await ApiService.createChat(
      sponsorId: widget.user.id,
      creatorId: app.creatorId,
    );

    if (!mounted) return;

    if (result['status'] == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatId: int.parse(result['id'].toString()),
            otherUserName: app.creatorName ?? app.creatorUsername ?? 'Creator',
            myRole: UserRole.sponsor,
            myId: widget.user.id,
            otherUserId: app.creatorId,
            otherUserImage: app.creatorImage,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Failed to start chat')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Received Applications', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.coralRed))
          : _apps.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _apps.length,
                  itemBuilder: (context, index) {
                    final app = _apps[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.grey[200],
                          backgroundImage: app.creatorImage != null && app.creatorImage!.isNotEmpty 
                            ? NetworkImage('https://dormederes.com/connectcreator/${app.creatorImage}') 
                            : null,
                          child: app.creatorImage == null 
                            ? const Icon(Icons.person, color: Colors.grey) 
                            : null,
                        ),
                        title: Text(
                          app.creatorName ?? app.creatorUsername ?? 'Unknown Creator',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Applied to: ${app.campaignName}'),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Cover Letter:', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 8),
                                Text(app.applicationLetter.isNotEmpty ? app.applicationLetter : 'No letter provided.'),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => _startChat(app), 
                                      child: const Text('Chat'),
                                    ),
                                    const SizedBox(width: 8),
                                    // Placeholder for Accept/Reject actions
                                    ElevatedButton(
                                      onPressed: () {}, 
                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.coralRed),
                                      child: const Text('Review'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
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
          Icon(Icons.inbox_outlined, size: 64, color: AppColors.textSecondary.withAlpha(100)),
          const SizedBox(height: 16),
          const Text(
            'No applications yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          const Text('Wait for creators to apply!', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
