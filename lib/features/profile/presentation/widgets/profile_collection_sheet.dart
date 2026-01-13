import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/models/user_profile.dart';
import '../../../../core/theme/app_colors.dart';

class ProfileCollectionSheet extends StatefulWidget {
  final Function(UserProfile) onProfileSaved;
  final UserProfile? existingProfile;
  final bool isEditing;

  const ProfileCollectionSheet({
    super.key,
    required this.onProfileSaved,
    this.existingProfile,
    this.isEditing = false,
  });

  @override
  State<ProfileCollectionSheet> createState() => _ProfileCollectionSheetState();
}

class _ProfileCollectionSheetState extends State<ProfileCollectionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _farmSizeController = TextEditingController();
  final _primaryCropController = TextEditingController();

  String _selectedExperience = '0-2 years';
  final List<String> _experienceOptions = [
    '0-2 years',
    '3-5 years',
    '6-10 years',
    '10+ years',
  ];

  DateTime? _lastSnackbarTime;
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Pre-fill form if editing existing profile
    if (widget.existingProfile != null) {
      _nameController.text = widget.existingProfile!.name;
      _locationController.text = widget.existingProfile!.farmLocation;
      _farmSizeController.text = widget.existingProfile!.farmSize.toString();
      _primaryCropController.text = widget.existingProfile!.primaryCrop;
      _selectedExperience = widget.existingProfile!.farmingExperience;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _farmSizeController.dispose();
    _primaryCropController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _isFormFilled() {
    return _nameController.text.trim().isNotEmpty &&
        _locationController.text.trim().isNotEmpty &&
        _farmSizeController.text.trim().isNotEmpty &&
        _primaryCropController.text.trim().isNotEmpty;
  }

  void _handleBackPress() {
    if (widget.isEditing) {
      Navigator.of(context).pop();
      return;
    }

    final formFilled = _isFormFilled();

    if (!formFilled) {
      final now = DateTime.now();

      if (_lastSnackbarTime == null ||
          now.difference(_lastSnackbarTime!) > const Duration(seconds: 2)) {
        _lastSnackbarTime = now;
        _showWarningOverlay();
      }
    }
  }

  void _showWarningOverlay() {
    final overlay = Overlay.of(context);
    final overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 100.h,
        left: 16.w,
        right: 16.w,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.orange,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.white,
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    'Please complete your profile to continue',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    overlay.insert(overlayEntry);

    // Remove after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      overlayEntry.remove();
    });
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final profile = UserProfile(
        name: _nameController.text.trim(),
        phone: '',
        farmLocation: _locationController.text.trim(),
        farmSize: double.tryParse(_farmSizeController.text) ?? 0,
        primaryCrop: _primaryCropController.text.trim(),
        farmingExperience: _selectedExperience,
      );

      widget.onProfileSaved(profile);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: widget.isEditing, // Allow back navigation when editing
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBackPress();
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        ),
        padding: EdgeInsets.only(
          left: 20.w,
          right: 20.w,
          top: 20.h,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20.h,
        ),
        child: NotificationListener<DraggableScrollableNotification>(
          onNotification: (notification) {
            return false;
          },
          child: GestureDetector(
            onVerticalDragUpdate: (details) {
              if (details.primaryDelta! > 5) {
                final hasClients = _scrollController.hasClients;
                final offset = hasClients ? _scrollController.offset : 0.0;

                if (!hasClients || offset <= 0) {
                  _handleBackPress();
                }
              }
            },
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Title
              Text(
                'Complete Your Profile',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Help us personalize your farming experience',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: AppColors.textLight,
                ),
              ),
              SizedBox(height: 24.h),

              // Name field
              _buildTextField(
                controller: _nameController,
                label: 'Full Name',
                icon: Icons.person_outline,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Farm Location field
              _buildTextField(
                controller: _locationController,
                label: 'Farm Location',
                icon: Icons.location_on_outlined,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your farm location';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Farm Size field
              _buildTextField(
                controller: _farmSizeController,
                label: 'Farm Size (acres)',
                icon: Icons.landscape_outlined,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your farm size';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Primary Crop field
              _buildTextField(
                controller: _primaryCropController,
                label: 'Primary Crop',
                icon: Icons.grass_outlined,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your primary crop';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),

              // Farming Experience dropdown
              Text(
                'Farming Experience',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedExperience,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.trending_up, color: AppColors.primary),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  ),
                  items: _experienceOptions.map((experience) {
                    return DropdownMenuItem(
                      value: experience,
                      child: Text(experience),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _selectedExperience = value;
                      });
                    }
                  },
                ),
              ),
              SizedBox(height: 32.h),

              // Save button
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'Save Profile',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Colors.red),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      ),
    );
  }
}
