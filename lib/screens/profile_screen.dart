import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../widgets/loading_widget.dart';
import '../utils/ui_utils.dart';
import 'auth/login_screen.dart';

/// Profile screen for viewing and editing user profile
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  bool _isEditing = false;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _loadUserData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user != null) {
      _nameController.text = user.name;
      _bioController.text = user.bio ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? AppConstants.darkBackgroundColor
          : AppConstants.backgroundColor,
      appBar: _buildAppBar(isDarkMode),
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          if (authProvider.currentUser == null) {
            return const Center(
              child: LoadingWidget(message: 'Loading profile...'),
            );
          }

          return LoadingOverlay(
            isLoading: authProvider.isLoading,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),

                    // Profile Picture
                    _buildProfilePicture(authProvider.currentUser!, isDarkMode),

                    const SizedBox(height: 30),

                    // User Info
                    _buildUserInfo(authProvider.currentUser!, isDarkMode),

                    const SizedBox(height: 40),

                    // Edit Form or Display Info
                    if (_isEditing)
                      _buildEditForm()
                    else
                      _buildDisplayInfo(authProvider.currentUser!, isDarkMode),

                    const SizedBox(height: 30),

                    // Action Buttons
                    _buildActionButtons(authProvider),

                    const SizedBox(height: 20),

                    // Error Message
                    if (authProvider.error != null)
                      _buildErrorMessage(authProvider.error!),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isDarkMode) {
    return AppBar(
      backgroundColor: isDarkMode
          ? AppConstants.darkSurfaceColor
          : AppConstants.primaryColor,
      foregroundColor: Colors.white,
      elevation: 0,
      title: Text(_isEditing ? 'Edit Profile' : 'Profile'),
      actions: [
        if (!_isEditing)
          IconButton(
            onPressed: () {
              setState(() {
                _isEditing = true;
              });
            },
            icon: const Icon(Icons.edit),
          ),
        if (_isEditing)
          TextButton(
            onPressed: _cancelEdit,
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white),
            ),
          ),
      ],
    );
  }

  Widget _buildProfilePicture(dynamic user, bool isDarkMode) {
    return Stack(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(60),
            border: Border.all(
              color: AppConstants.primaryColor,
              width: 3,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(57),
            child: _selectedImage != null
                ? Image.file(
                    _selectedImage!,
                    fit: BoxFit.cover,
                  )
                : user.profilePictureUrl != null
                    ? CachedNetworkImage(
                        imageUrl: user.profilePictureUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => const Center(
                          child: SmallLoadingWidget(),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppConstants.primaryColor,
                          child: Center(
                            child: Text(
                              UIUtils.getInitials(user.name),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      )
                    : Container(
                        color: AppConstants.primaryColor,
                        child: Center(
                          child: Text(
                            UIUtils.getInitials(user.name),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
          ),
        ),
        if (_isEditing)
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: _pickProfileImage,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppConstants.accentColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUserInfo(dynamic user, bool isDarkMode) {
    return Column(
      children: [
        Text(
          user.name,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: isDarkMode
                ? AppConstants.textColorDark
                : AppConstants.textColorPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          user.email,
          style: TextStyle(
            fontSize: 16,
            color: isDarkMode
                ? AppConstants.textColorDark.withValues(alpha: 0.7)
                : AppConstants.textColorSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.circle,
              size: 12,
              color: user.isOnline ? Colors.green : Colors.grey,
            ),
            const SizedBox(width: 8),
            Text(
              user.isOnline ? 'Online' : 'Offline',
              style: TextStyle(
                fontSize: 14,
                color: isDarkMode
                    ? AppConstants.textColorDark.withValues(alpha: 0.7)
                    : AppConstants.textColorSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDisplayInfo(dynamic user, bool isDarkMode) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoItem(
          'About',
          user.bio?.isNotEmpty == true ? user.bio! : 'No bio yet',
          Icons.info_outline,
          isDarkMode,
        ),
        const SizedBox(height: 20),
        _buildInfoItem(
          'Member Since',
          _formatDate(user.createdAt),
          Icons.calendar_today,
          isDarkMode,
        ),
        const SizedBox(height: 20),
        _buildInfoItem(
          'Last Seen',
          user.lastSeen != null ? _formatDate(user.lastSeen!) : 'Never',
          Icons.access_time,
          isDarkMode,
        ),
      ],
    );
  }

  Widget _buildInfoItem(
      String title, String value, IconData icon, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode ? AppConstants.darkSurfaceColor : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.grey[700]! : Colors.grey[200]!,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: AppConstants.primaryColor,
            size: 24,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDarkMode
                        ? AppConstants.textColorDark.withValues(alpha: 0.7)
                        : AppConstants.textColorSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    color: isDarkMode
                        ? AppConstants.textColorDark
                        : AppConstants.textColorPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm() {
    return Column(
      children: [
        CustomTextField(
          controller: _nameController,
          hintText: 'Enter your name',
          labelText: 'Name',
          prefixIcon: Icons.person_outline,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter your name';
            }
            if (value.trim().length < 2) {
              return 'Name must be at least 2 characters';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        CustomTextField(
          controller: _bioController,
          hintText: 'Tell us about yourself',
          labelText: 'Bio (Optional)',
          prefixIcon: Icons.info_outline,
          maxLines: 3,
          maxLength: 150,
        ),
      ],
    );
  }

  Widget _buildActionButtons(AuthProvider authProvider) {
    if (_isEditing) {
      return Row(
        children: [
          Expanded(
            child: CustomButton(
              text: 'Cancel',
              onPressed: _cancelEdit,
              isOutlined: true,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: CustomButton(
              text: 'Save',
              onPressed: () => _saveProfile(authProvider),
              isLoading: authProvider.isLoading,
            ),
          ),
        ],
      );
    } else {
      return Column(
        children: [
          CustomButton(
            text: 'Edit Profile',
            onPressed: () {
              setState(() {
                _isEditing = true;
              });
            },
            icon: Icons.edit,
            isExpanded: true,
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Logout',
            onPressed: () => _handleLogout(authProvider),
            backgroundColor: AppConstants.primaryColor,
            icon: Icons.logout,
            isExpanded: true,
          ),
          const SizedBox(height: 16),
          CustomButton(
            text: 'Delete Account',
            onPressed: () => _confirmDeleteAccount(authProvider),
            backgroundColor: Colors.red,
            icon: Icons.delete_forever,
            isExpanded: true,
          ),
        ],
      );
    }
  }

  Widget _buildErrorMessage(String error) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              error,
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
          ),
          IconButton(
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).clearError();
            },
            icon: const Icon(Icons.close, color: Colors.red, size: 20),
          ),
        ],
      ),
    );
  }

  void _pickProfileImage() async {
    final ImageSource? source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      try {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(
          source: source,
          maxWidth: 512,
          maxHeight: 512,
          imageQuality: 80,
        );

        if (pickedFile != null) {
          setState(() {
            _selectedImage = File(pickedFile.path);
          });
        }
      } catch (e) {
        UIUtils.showSnackBar(context, 'Failed to pick image', isError: true);
      }
    }
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
      _selectedImage = null;
    });
    _loadUserData();
  }

  void _saveProfile(AuthProvider authProvider) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await authProvider.updateProfile(
      name: _nameController.text.trim(),
      bio: _bioController.text.trim(),
      profileImage: _selectedImage,
    );

    if (success && mounted) {
      setState(() {
        _isEditing = false;
        _selectedImage = null;
      });
      UIUtils.showSnackBar(context, 'Profile updated successfully!');
    }
  }

  void _handleLogout(AuthProvider authProvider) async {
    final shouldLogout = await UIUtils.showConfirmationDialog(
      context,
      title: 'Logout',
      message: 'Are you sure you want to logout?',
      confirmText: 'Logout',
      cancelText: 'Cancel',
    );

    if (shouldLogout) {
      await authProvider.signOut();

      if (context.mounted) {
        // Navigate to login screen and clear the navigation stack
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (route) => false,
        );
      }
    }
  }

  void _confirmDeleteAccount(AuthProvider authProvider) async {
    final confirmed = await UIUtils.showConfirmationDialog(
      context,
      title: 'Delete Account',
      message:
          'Are you sure you want to delete your account? This action cannot be undone.',
      confirmText: 'Delete',
    );

    if (confirmed) {
      final success = await authProvider.deleteAccount();
      if (success && mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 365) {
      return '${(difference.inDays / 365).floor()} year${(difference.inDays / 365).floor() > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 30) {
      return '${(difference.inDays / 30).floor()} month${(difference.inDays / 30).floor() > 1 ? 's' : ''} ago';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
}
