import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/user_role.dart';
import '../../models/application_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class CreatorAppsScreen extends StatefulWidget {
  final UserModel user;
  const CreatorAppsScreen({super.key, required this.user});

  @override
  State<CreatorAppsScreen> createState() => _CreatorAppsScreenState();
}

class _CreatorAppsScreenState extends State<CreatorAppsScreen> {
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
      role: UserRole.creator,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Applications', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.tealStart))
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
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: CircleAvatar(
                          backgroundColor: Colors.grey[200],
                          child: const Icon(Icons.business, color: Colors.grey),
                        ),
                        title: Text(
                          app.campaignName ?? 'Unknown Campaign',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(app.companyName ?? 'Unknown Company'),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: _getStatusColor(app.status).withAlpha(25),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                app.status.toUpperCase(),
                                style: TextStyle(
                                  color: _getStatusColor(app.status),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        trailing: Text(
                          '\$${app.campaignBudget ?? 0}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.tealStart),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'approved': return Colors.green;
      case 'rejected': return Colors.red;
      case 'pending': return Colors.orange;
      default: return Colors.grey;
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: AppColors.textSecondary.withAlpha(100)),
          const SizedBox(height: 16),
          const Text(
            'No applications yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          const Text('Apply to campaigns to see them here!', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}
