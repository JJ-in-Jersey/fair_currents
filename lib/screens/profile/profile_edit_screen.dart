
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../models/user_profile.dart';
import '../../services/profile_service.dart';
import '../../services/image_upload_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_panel_style.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/app_page_layout.dart';
import '../../widgets/app_message.dart';
import '../../widgets/navigation_panel.dart';

enum _ImageSourceChoice {
  photos,
  files,
}

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imageUploadService = ImageUploadService();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _boatNameController = TextEditingController();
  final _boatYearController = TextEditingController();
  final _boatMakeModelController = TextEditingController();
  final _homeportController = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();

  UserProfile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;

  File? _pendingAvatarImage;
  File? _pendingBoatImage;

  bool _removeAvatarPhoto = false;
  bool _removeBoatPhoto = false;

  int? _expandedSection;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await ProfileService().getProfile();
      final email = FirebaseAuth.instance.currentUser?.email ?? '';

      if (!mounted) return;

      _profile = profile;

      _firstNameController.text = profile?.firstName ?? '';
      _lastNameController.text = profile?.lastName ?? '';
      _emailController.text = email;
      _boatNameController.text = profile?.boatName ?? '';
      _boatYearController.text = profile?.boatYear?.toString() ?? '';
      _boatMakeModelController.text = profile?.boatMakeModel ?? '';
      _homeportController.text = profile?.homeport ?? '';
      _latitudeController.text = profile?.latitude?.toString() ?? '';
      _longitudeController.text = profile?.longitude?.toString() ?? '';

      setState(() => _isLoading = false);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoading = false);

      AppMessage.show(context, 'Unable to load profile.');
    }
  }

  Future<void> _selectImage({
    required bool isAvatar,
  }) async {
    final choice = await showModalBottomSheet<_ImageSourceChoice>(
      context: context,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      builder: (sheetContext) {
        return Container(
          decoration: AppPanelStyle.bottomSheet,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.photo_library_outlined,
                      color: AppColors.navy,
                    ),
                    title: const Text(
                      'Choose from Photos',
                      style: AppTextStyles.standard,
                    ),
                    onTap: () {
                      Navigator.pop(
                        sheetContext,
                        _ImageSourceChoice.photos,
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.folder_open_outlined,
                      color: AppColors.navy,
                    ),
                    title: const Text(
                      'Browse Files',
                      style: AppTextStyles.standard,
                    ),
                    onTap: () {
                      Navigator.pop(
                        sheetContext,
                        _ImageSourceChoice.files,
                      );
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.close,
                      color: AppColors.navy,
                    ),
                    title: const Text(
                      'Cancel',
                      style: AppTextStyles.standard,
                    ),
                    onTap: () => Navigator.pop(sheetContext),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (choice == null || !mounted) return;

    try {
      final title = isAvatar ? 'Crop Profile Photo' : 'Crop Boat Photo';

      final image = choice == _ImageSourceChoice.photos
          ? await _imageUploadService.pickFromPhotos(title: title)
          : await _imageUploadService.pickFromFiles(title: title);

      if (image == null || !mounted) return;

      setState(() {
        if (isAvatar) {
          _pendingAvatarImage = image;
          _removeAvatarPhoto = false;
        } else {
          _pendingBoatImage = image;
          _removeBoatPhoto = false;
        }
      });
    } catch (error) {
      if (!mounted) return;

      AppMessage.show(
        context,
        'Unable to select that image. Please try again.',
      );
    }
  }

  Widget _buildImagePicker({
    required String label,
    required File? pendingImage,
    required String? existingImageUrl,
    required String fallbackAsset,
    required VoidCallback onTap,
    required bool isRemoved,
    required VoidCallback onRemove,
  }) {
    final hasImage = pendingImage != null ||
        (existingImageUrl != null && existingImageUrl.isNotEmpty);

    Widget image;

    if (isRemoved) {
      image = Image.asset(fallbackAsset, fit: BoxFit.cover);
    } else if (pendingImage != null) {
      image = Image.file(
        pendingImage,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(fallbackAsset, fit: BoxFit.cover);
        },
      );
    } else if (existingImageUrl != null &&
        existingImageUrl.isNotEmpty) {
      image = Image.network(
        existingImageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Image.asset(fallbackAsset, fit: BoxFit.cover);
        },
      );
    } else {
      image = Image.asset(fallbackAsset, fit: BoxFit.cover);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.navy,
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(7),
              child: image,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _isSaving ? null : onTap,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(
                    hasImage && !isRemoved
                        ? 'Change Photo'
                        : 'Choose Photo',
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    side: const BorderSide(color: AppColors.navy),
                  ),
                ),
                if (hasImage && !isRemoved)
                  TextButton(
                    onPressed: _isSaving ? null : onRemove,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.red.shade700,
                      padding: const EdgeInsets.only(left: 38, top: 4),
                      alignment: Alignment.centerLeft,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    child: const Text('Remove Photo'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final boatYearText = _boatYearController.text.trim();
    final latitudeText = _latitudeController.text.trim();
    final longitudeText = _longitudeController.text.trim();

    final boatYear =
        boatYearText.isEmpty ? null : int.tryParse(boatYearText);
    final latitude =
        latitudeText.isEmpty ? null : double.tryParse(latitudeText);
    final longitude =
        longitudeText.isEmpty ? null : double.tryParse(longitudeText);

    if ((boatYearText.isNotEmpty && boatYear == null) ||
        (latitudeText.isNotEmpty && latitude == null) ||
        (longitudeText.isNotEmpty && longitude == null)) {
      AppMessage.show(context, 'Please check the numeric fields.');
      return;
    }

    if ((latitude != null && (latitude < -90 || latitude > 90)) ||
        (longitude != null && (longitude < -180 || longitude > 180))) {
      AppMessage.show(context, 'Please check the coordinates.');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => _isSaving = true);

    try {
      final boatName = _boatNameController.text.trim();

      var avatarUrl = _profile?.avatarImageUrl;
      var boatImageUrl = _profile?.boatImageUrl;

      if (_removeAvatarPhoto) {
        avatarUrl = null;
      } else if (_pendingAvatarImage != null) {
        avatarUrl = await _imageUploadService.uploadImage(
          image: _pendingAvatarImage!,
          imageType: 'avatar',
        );
      }

      if (_removeBoatPhoto || boatName.isEmpty) {
        boatImageUrl = null;
      } else if (_pendingBoatImage != null) {
        boatImageUrl = await _imageUploadService.uploadImage(
          image: _pendingBoatImage!,
          imageType: 'boat',
        );
      }

      final updatedProfile = UserProfile(
        uid: user.uid,
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        email: user.email ?? '',
        boatName: boatName.isEmpty ? null : boatName,
        boatYear: boatYear,
        boatMakeModel: _boatMakeModelController.text.trim().isEmpty
            ? null
            : _boatMakeModelController.text.trim(),
        homeport: _homeportController.text.trim().isEmpty
            ? null
            : _homeportController.text.trim(),
        latitude: latitude,
        longitude: longitude,
        avatarImageUrl: avatarUrl,
        boatImageUrl: boatImageUrl,
      );

      await ProfileService().saveProfile(updatedProfile);

      if (!mounted) return;

      bool cleanupFailed = false;

      try {
        if (_removeAvatarPhoto) {
          await _imageUploadService.deleteImage(
            imageType: 'avatar',
          );
        }

        if (_removeBoatPhoto || boatName.isEmpty) {
          await _imageUploadService.deleteImage(
            imageType: 'boat',
          );
        }
      } catch (error) {
        cleanupFailed = true;
      }

      if (!mounted) return;

      if (cleanupFailed) {
        AppMessage.show(
          context,
          'Profile saved, but an old photo could not be deleted.',
        );
      }

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _isSaving = false);

      AppMessage.show(
        context,
        'Unable to save profile. Please try again.',
      );
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _boatNameController.dispose();
    _boatYearController.dispose();
    _boatMakeModelController.dispose();
    _homeportController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    super.dispose();
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        readOnly: readOnly,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(
              color: AppColors.navy.withValues(alpha: 0.25),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: AppColors.navy,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required int index,
    required String title,
    required List<Widget> fields,
  }) {
    final isExpanded = _expandedSection == index;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: AppPanelStyle.standard,
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              setState(() {
                _expandedSection = isExpanded ? null : index;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.navy,
                    size: 28,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                children: fields,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPageLayout(
      showBackButton: true,
      bottomNavigation: NavigationPanel(
        items: [
          NavigationItem(
            label: _isSaving ? 'Saving...' : 'Save',
            icon: Icon(
              _isSaving ? Icons.hourglass_top : Icons.save,
              color: AppColors.navy,
              size: 42,
            ),
            onTap: _isSaving ? () {} : _saveProfile,
          ),
        ],
      ),
      child: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      _buildSection(
                        index: 0,
                        title: 'Personal Information',
                        fields: [
                          _buildImagePicker(
                            label: 'Profile Photo',
                            pendingImage: _pendingAvatarImage,
                            existingImageUrl: _profile?.avatarImageUrl,
                            fallbackAsset:
                                'assets/images/generic avatar.png',
                            onTap: () => _selectImage(isAvatar: true),
                            isRemoved: _removeAvatarPhoto,
                            onRemove: () {
                              setState(() {
                                _pendingAvatarImage = null;
                                _removeAvatarPhoto = true;
                              });
                            },
                          ),
                          _buildField(
                            label: 'First Name',
                            controller: _firstNameController,
                          ),
                          _buildField(
                            label: 'Last Name',
                            controller: _lastNameController,
                          ),
                          _buildField(
                            label: 'Email Address',
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            readOnly: true,
                          ),
                        ],
                      ),
                      _buildSection(
                        index: 1,
                        title: 'Boat Information',
                        fields: [
                          _buildImagePicker(
                            label: 'Boat Photo',
                            pendingImage: _pendingBoatImage,
                            existingImageUrl: _profile?.boatImageUrl,
                            fallbackAsset:
                                'assets/images/generic sailboat.png',
                            onTap: () => _selectImage(isAvatar: false),
                            isRemoved: _removeBoatPhoto,
                            onRemove: () {
                              setState(() {
                                _pendingBoatImage = null;
                                _removeBoatPhoto = true;
                              });
                            },
                          ),
                          _buildField(
                            label: 'Boat Name',
                            controller: _boatNameController,
                          ),
                          _buildField(
                            label: 'Year',
                            controller: _boatYearController,
                            keyboardType: TextInputType.number,
                          ),
                          _buildField(
                            label: 'Make / Model',
                            controller: _boatMakeModelController,
                          ),
                        ],
                      ),
                      _buildSection(
                        index: 2,
                        title: 'Homeport',
                        fields: [
                          _buildField(
                            label: 'Homeport',
                            controller: _homeportController,
                          ),
                          _buildField(
                            label: 'Latitude',
                            controller: _latitudeController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                          ),
                          _buildField(
                            label: 'Longitude',
                            controller: _longitudeController,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
