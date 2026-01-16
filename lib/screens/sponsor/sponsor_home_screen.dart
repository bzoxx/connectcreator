import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../models/campaign_model.dart';

class SponsorHomeScreen extends StatefulWidget {
  final UserModel user;
  const SponsorHomeScreen({super.key, required this.user});

  @override
  State<SponsorHomeScreen> createState() => _SponsorHomeScreenState();
}

class _SponsorHomeScreenState extends State<SponsorHomeScreen> {
  bool _isLoading = true;
  List<CampaignModel> _campaigns = [];

  @override
  void initState() {
    super.initState();
    _loadCampaigns();
  }

  Future<void> _loadCampaigns() async {
    final result = await ApiService.getCampaigns(widget.user.id);
    if (!mounted) return;
    
    setState(() {
      _isLoading = false;
      if (result['status'] == true) {
        _campaigns = (result['data'] as List)
            .map((e) => CampaignModel.fromJson(e))
            .toList();
      }
    });
  }

  void _showCreateCampaignDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: CreateCampaignForm(
          sponsorId: widget.user.id,
          onSuccess: () {
            Navigator.pop(context);
            _loadCampaigns();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Campaigns',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.coralRed))
          : _campaigns.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _campaigns.length,
                  itemBuilder: (context, index) {
                    final campaign = _campaigns[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  campaign.appName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: campaign.status == 'open' 
                                        ? Colors.green.withAlpha(25) 
                                        : Colors.grey.withAlpha(25),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    campaign.status.toUpperCase(),
                                    style: TextStyle(
                                      color: campaign.status == 'open' ? Colors.green : Colors.grey,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              campaign.appDescription,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AppColors.textSecondary),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.attach_money, size: 16, color: AppColors.coralRed),
                                Text(
                                  '${campaign.budget}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.coralRed,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(Icons.video_library_outlined, size: 16, color: AppColors.textSecondary),
                                const SizedBox(width: 4),
                                Text('${campaign.videoAmount} Videos'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateCampaignDialog,
        backgroundColor: AppColors.coralRed,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.campaign_outlined, size: 64, color: AppColors.textSecondary.withAlpha(100)),
          const SizedBox(height: 16),
          const Text(
            'No campaigns yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          const Text('Create your first campaign to start!', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class CreateCampaignForm extends StatefulWidget {
  final int sponsorId;
  final VoidCallback onSuccess;

  const CreateCampaignForm({super.key, required this.sponsorId, required this.onSuccess});

  @override
  State<CreateCampaignForm> createState() => _CreateCampaignFormState();
}

class _CreateCampaignFormState extends State<CreateCampaignForm> {
  final _appNameController = TextEditingController();
  final _descController = TextEditingController();
  final _budgetController = TextEditingController();
  final _videoAmountController = TextEditingController();
  bool _isLoading = false;

  void _create() async {
    if (_appNameController.text.isEmpty || _budgetController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill required fields')));
      return;
    }

    setState(() => _isLoading = true);

    final result = await ApiService.createCampaign({
      'sponsor_id': widget.sponsorId,
      'app_name': _appNameController.text,
      'app_description': _descController.text,
      'budget': _budgetController.text,
      'video_amount': _videoAmountController.text,
    });

    setState(() => _isLoading = false);

    if (result['status'] == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Campaign Created!')));
      widget.onSuccess();
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'] ?? 'Failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('New Campaign', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          CustomTextField(hintText: 'App Name', controller: _appNameController),
          const SizedBox(height: 12),
          CustomTextField(hintText: 'Description', controller: _descController, maxLines: 3),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: CustomTextField(hintText: 'Budget (\$)', controller: _budgetController, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(hintText: 'Video Count', controller: _videoAmountController, keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 24),
          GradientButton(
            text: 'Create Campaign',
            onPressed: _create,
            isLoading: _isLoading,
            color: AppColors.coralRed,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
