import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../models/user_role.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../theme/app_colors.dart';
import '../welcome_screen.dart';

class SponsorProfileScreen extends StatefulWidget {
  final UserModel user;
  const SponsorProfileScreen({super.key, required this.user});

  @override
  State<SponsorProfileScreen> createState() => _SponsorProfileScreenState();
}

class _SponsorProfileScreenState extends State<SponsorProfileScreen> {
  UserModel? _fullProfile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final result = await ApiService.getProfile(
      userId: widget.user.id,
      role: widget.user.role,
    );

    if (mounted) {
      setState(() {
        _isLoading = false;
        if (result['status'] == true) {
          _fullProfile = UserModel.fromJson(result['data']);
        }
      });
    }
  }

  void _logout(BuildContext context) async {
    await SessionService.clearSession();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _fullProfile ?? widget.user;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Company Profile',
          style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textSecondary),
            onPressed: () {
              setState(() => _isLoading = true);
              _fetchProfile();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.coralRed),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.coralRed))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                   Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.coralRed,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.coralRed.withAlpha(50),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                     child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        backgroundImage: user.profileImage != null && user.profileImage!.isNotEmpty
                             ? NetworkImage(user.profileImage!)
                             : null,
                        child: (user.profileImage == null || user.profileImage!.isEmpty)
                            ? const Icon(Icons.business, size: 50, color: AppColors.coralRed)
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    user.companyName ?? user.username,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  if (user.website != null && user.website!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      user.website!,
                      style: const TextStyle(color: Colors.blue, fontSize: 16, decoration: TextDecoration.underline),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.coralRed.withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Sponsor',
                      style: const TextStyle(
                        color: AppColors.coralRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Info Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFEEEEEE)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Company Overview',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user.companyDescription ?? 'No description added yet.',
                          style: const TextStyle(color: AppColors.textSecondary, height: 1.5),
                        ),
                        const SizedBox(height: 20),
                         const Text(
                          'Contact Info',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                         Row(
                           children: [
                             const Icon(Icons.phone_outlined, size: 18, color: AppColors.textSecondary),
                             const SizedBox(width: 8),
                             Text(user.phone, style: const TextStyle(color: AppColors.textSecondary)),
                           ],
                         ),
                         if (user.tiktokUsername != null)
                           Padding(
                             padding: const EdgeInsets.only(top: 8.0),
                             child: Row(
                               children: [
                                 const Icon(Icons.video_library_outlined, size: 18, color: AppColors.textSecondary),
                                 const SizedBox(width: 8),
                                 Text('@${user.tiktokUsername}', style: const TextStyle(color: AppColors.textSecondary)),
                               ],
                             ),
                           ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
