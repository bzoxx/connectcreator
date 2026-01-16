import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../models/package_model.dart';

class PackageManagerScreen extends StatefulWidget {
  final UserModel user;
  const PackageManagerScreen({super.key, required this.user});

  @override
  State<PackageManagerScreen> createState() => _PackageManagerScreenState();
}

class _PackageManagerScreenState extends State<PackageManagerScreen> {
  bool _isLoading = true;
  List<PackageModel> _packages = [];

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  Future<void> _loadPackages() async {
    final result = await ApiService.getPackages(widget.user.id);
    if (!mounted) return;
    
    setState(() {
      _isLoading = false;
      if (result['status'] == true) {
        _packages = (result['data'] as List)
            .map((e) => PackageModel.fromJson(e))
            .toList();
      }
    });
  }

  Future<void> _deletePackage(int id) async {
    final confirm = await showDialog<bool>(
      context: context, 
      builder: (context) => AlertDialog(
        title: const Text('Delete Package?'),
        content: const Text('Are you sure you want to delete this package?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Delete', style: TextStyle(color: Colors.red))
          ),
        ],
      )
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);
    final result = await ApiService.deletePackage(id);
    if (result['status'] == true) {
      _loadPackages();
    } else {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
    }
  }

  void _showPackageDialog({PackageModel? package}) {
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
        child: PackageForm(
          creatorId: widget.user.id,
          package: package,
          onSuccess: () {
            Navigator.pop(context);
            _loadPackages();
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
          'Manage Packages',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.tealStart))
          : _packages.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _packages.length,
                  itemBuilder: (context, index) {
                    final pkg = _packages[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    pkg.packageName,
                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                                  ),
                                ),
                                Text(
                                  '\$${pkg.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: AppColors.tealStart,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(pkg.offerDescription, style: const TextStyle(color: AppColors.textSecondary)),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 8),
                            _buildDetailRow(Icons.timer_outlined, '${pkg.durationDays} Days Delivery'),
                            _buildDetailRow(Icons.video_collection_outlined, '${pkg.videoAmount} Video(s) (${pkg.videoDuration})'),
                            _buildDetailRow(Icons.refresh, '${pkg.revisions} Revisions'),
                            _buildDetailRow(Icons.alternate_email, '${pkg.extraMentions} Extra Mentions'),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _showPackageDialog(package: pkg),
                                  icon: const Icon(Icons.edit, size: 18),
                                  label: const Text('Edit'),
                                  style: TextButton.styleFrom(iconColor: AppColors.tealStart, foregroundColor: AppColors.tealStart),
                                ),
                                TextButton.icon(
                                  onPressed: () => _deletePackage(pkg.id),
                                  icon: const Icon(Icons.delete_outline, size: 18),
                                  label: const Text('Delete'),
                                  style: TextButton.styleFrom(iconColor: Colors.red, foregroundColor: Colors.red),
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showPackageDialog(),
        backgroundColor: AppColors.tealStart,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: AppColors.textSecondary.withAlpha(100)),
          const SizedBox(height: 16),
          const Text(
            'No packages created',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          const Text('Define your rates to get hired!', style: TextStyle(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

class PackageForm extends StatefulWidget {
  final int creatorId;
  final PackageModel? package;
  final VoidCallback onSuccess;

  const PackageForm({super.key, required this.creatorId, this.package, required this.onSuccess});

  @override
  State<PackageForm> createState() => _PackageFormState();
}

class _PackageFormState extends State<PackageForm> {
  final _nameController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _videoController = TextEditingController();
  final _daysController = TextEditingController();
  final _revisionsController = TextEditingController();
  final _mentionsController = TextEditingController();
  final _durationController = TextEditingController(text: "60 sec");
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.package != null) {
      _nameController.text = widget.package!.packageName;
      _descController.text = widget.package!.offerDescription;
      _priceController.text = widget.package!.price.toStringAsFixed(0);
      _videoController.text = widget.package!.videoAmount.toString();
      _daysController.text = widget.package!.durationDays.toString();
      _revisionsController.text = widget.package!.revisions.toString();
      _mentionsController.text = widget.package!.extraMentions.toString();
      _durationController.text = widget.package!.videoDuration;
    }
  }

  void _save() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill required fields')));
      return;
    }

    setState(() => _isLoading = true);

    final data = {
      'creator_id': widget.creatorId,
      'package_name': _nameController.text,
      'price': _priceController.text,
      'offer_description': _descController.text,
      'video_amount': _videoController.text,
      'duration_days': _daysController.text,
      'revisions': _revisionsController.text,
      'extra_mentions': _mentionsController.text,
      'video_duration': _durationController.text,
    };

    final Map<String, dynamic> result;
    if (widget.package == null) {
      result = await ApiService.createPackage(data);
    } else {
      data['id'] = widget.package!.id;
      result = await ApiService.updatePackage(data);
    }

    setState(() => _isLoading = false);

    if (result['status'] == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(widget.package == null ? 'Package Created!' : 'Package Updated!')));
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
          Text(widget.package == null ? 'New Package' : 'Edit Package', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          CustomTextField(hintText: 'Package Name (e.g. Basic)', controller: _nameController),
          const SizedBox(height: 12),
          CustomTextField(hintText: 'Description', controller: _descController, maxLines: 3),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: CustomTextField(hintText: 'Price (\$)', controller: _priceController, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(hintText: 'Videos', controller: _videoController, keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: CustomTextField(hintText: 'Duration (e.g. 60s)', controller: _durationController)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(hintText: 'Delivery Days', controller: _daysController, keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: CustomTextField(hintText: 'Revisions', controller: _revisionsController, keyboardType: TextInputType.number)),
              const SizedBox(width: 12),
              Expanded(child: CustomTextField(hintText: 'Extra Mentions', controller: _mentionsController, keyboardType: TextInputType.number)),
            ],
          ),
          const SizedBox(height: 24),
          GradientButton(
            text: 'Save Package',
            onPressed: _save,
            isLoading: _isLoading,
            color: AppColors.tealStart,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
