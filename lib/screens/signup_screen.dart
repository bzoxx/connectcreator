import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/gradient_button.dart';
import '../widgets/custom_text_field.dart';
import '../models/user_role.dart';
import '../services/api_service.dart';

class SignupScreen extends StatefulWidget {
  final UserRole role;

  const SignupScreen({
    super.key,
    required this.role,
  });

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  // Controllers
  final _fullNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _tiktokController = TextEditingController();
  final _followersController = TextEditingController();
  final _companyNameController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _tiktokController.dispose();
    _followersController.dispose();
    _companyNameController.dispose();
    super.dispose();
  }

  bool _isLoading = false;

  void _handleSignup() async {
    setState(() => _isLoading = true);
    
    final Map<String, dynamic> fields = {};
    
    if (widget.role == UserRole.creator) {
      if (_phoneController.text.isEmpty || _passwordController.text.isEmpty || _usernameController.text.isEmpty) {
         _showError('Please fill required fields');
         setState(() => _isLoading = false);
         return;
      }
      fields['phone'] = _phoneController.text.trim();
      fields['password'] = _passwordController.text.trim();
      fields['username'] = _usernameController.text.trim();
      fields['full_name'] = _fullNameController.text.trim();
      fields['tiktok_username'] = _tiktokController.text.trim();
      fields['followers_estimate'] = _followersController.text.trim();
    } else {
       if (_phoneController.text.isEmpty || _passwordController.text.isEmpty || _usernameController.text.isEmpty || _companyNameController.text.isEmpty) {
         _showError('Please fill required fields');
         setState(() => _isLoading = false);
         return;
      }
      fields['phone'] = _phoneController.text.trim();
      fields['password'] = _passwordController.text.trim();
      fields['username'] = _usernameController.text.trim();
      fields['company_name'] = _companyNameController.text.trim();
      fields['tiktok_username'] = _tiktokController.text.trim(); // Optional for sponsor in UI but passed
    }

    final result = await ApiService.signup(role: widget.role, fields: fields);

    setState(() => _isLoading = false);

    if (result['status'] == true) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Signup successful')),
      );
      Navigator.pop(context); // Go back to login
    } else {
      if (!mounted) return;
      _showError(result['message'] ?? 'Signup failed');
    }
  }

  void _showError(String message) {
     ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Center(
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Image.asset(
                      'assets/logo.png',
                      color: Colors.white,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.connect_without_contact,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Create Account',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Join as a ${widget.role == UserRole.creator ? "Creator" : "Sponsor"}',
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),

              if (widget.role == UserRole.creator) ...[
                // CREATOR FIELDS
                CustomTextField(
                  controller: _fullNameController,
                  hintText: 'Full Name',
                  prefixIcon: const Icon(Icons.person_outline, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _usernameController,
                  hintText: 'Username',
                  prefixIcon: const Icon(Icons.alternate_email, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _phoneController,
                  hintText: 'Phone',
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  hintText: 'Password',
                  isPassword: true,
                  prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _tiktokController,
                  hintText: 'TikTok Username',
                  prefixIcon: const Icon(Icons.video_camera_front_outlined, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _followersController,
                  hintText: 'Followers Estimate',
                  keyboardType: TextInputType.number,
                  prefixIcon: const Icon(Icons.group_outlined, color: AppColors.textSecondary),
                ),
              ] else ...[
                // SPONSOR FIELDS
                CustomTextField(
                  controller: _companyNameController,
                  hintText: 'Company Name',
                  prefixIcon: const Icon(Icons.business, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _usernameController,
                  hintText: 'Username',
                  prefixIcon: const Icon(Icons.alternate_email, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _phoneController,
                  hintText: 'Phone',
                  keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _passwordController,
                  hintText: 'Password',
                  isPassword: true,
                  prefixIcon: const Icon(Icons.lock_outline, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  controller: _tiktokController,
                  hintText: 'TikTok Username (Optional)',
                  prefixIcon: const Icon(Icons.video_camera_front_outlined, color: AppColors.textSecondary),
                ),
              ],

              const SizedBox(height: 40),
              GradientButton(
                text: widget.role == UserRole.creator ? 'Create Creator Account' : 'Create Sponsor Account',
                onPressed: _handleSignup,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
