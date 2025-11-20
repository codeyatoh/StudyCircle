import 'dart:ui';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';

// React exact colors: from-slate-100 to-slate-200
const Color _gradientStart = Color(0xFFF1F5F9); // slate-100
const Color _gradientEnd = Color(0xFFE2E8F0); // slate-200

// Glass card: rgba(255, 255, 255, 0.25) with blur(12px)
const Color _glassCardBg = Color(0x40FFFFFF); // rgba(255, 255, 255, 0.25)
const Color _glassCardBorder = Color(0x66FFFFFF); // rgba(255, 255, 255, 0.4)

// Glass input: rgba(255, 255, 255, 0.35) with blur(8px)
const Color _glassInputBg = Color(0x59FFFFFF); // rgba(255, 255, 255, 0.35)
const Color _glassInputBorder = Color(0x80FFFFFF); // rgba(255, 255, 255, 0.5)
const Color _glassInputFocusBorder = Color(
  0xB3FFFFFF,
); // rgba(255, 255, 255, 0.7)

// Glass button: rgba(94, 173, 175, 0.3)
const Color _glassButtonBg = Color(0x4D5EADAF); // rgba(94, 173, 175, 0.3)
const Color _glassButtonBorder = Color(0x665EADAF); // rgba(94, 173, 175, 0.4)
const Color _glassButtonText = Color(0xFF2C5F5F); // #2c5f5f

// Secondary button: rgba(255, 255, 255, 0.3)
const Color _secondaryButtonBg = Color(0x4DFFFFFF); // rgba(255, 255, 255, 0.3)
const Color _secondaryButtonBorder = Color(
  0x66FFFFFF,
); // rgba(255, 255, 255, 0.4)
const Color _secondaryButtonText = Color(0xFF4A5568); // #4a5568

// Avatar selection
const Color _accentColor = Color(0xFF5EADAF); // #5EADAF
const Color _uploadAvatarBg = Color(0x265EADAF); // rgba(94, 173, 175, 0.15)
const Color _uploadAvatarBorder = Color(0x665EADAF); // rgba(94, 173, 175, 0.4)

// Gender options
const Color _genderBg = Color(0x4DFFFFFF); // rgba(255, 255, 255, 0.3)
const Color _genderBorder = Color(0x80FFFFFF); // rgba(255, 255, 255, 0.5)
const Color _genderSelectedBg = Color(0x4D5EADAF); // rgba(94, 173, 175, 0.3)

// Text colors
const Color _textPrimary = Color(0xFF1F2937); // gray-800
const Color _textSecondary = Color(0xFF4B5563); // gray-600
const Color _placeholderText = Color(0xFF6B7280); // gray-500

class OnboardingProfileData {
  const OnboardingProfileData({
    this.avatar,
    required this.nickname,
    required this.gender,
    required this.bio,
  });

  final String? avatar;
  final String nickname;
  final String gender;
  final String bio;
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, this.onComplete});

  final void Function(OnboardingProfileData profile)? onComplete;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int _currentStep = 1;

  // Preset avatars from React
  static const List<String> _presetAvatars = [
    'https://uploadthingy.s3.us-west-1.amazonaws.com/u5JunrAMeWGKSzmVX5tJfQ/Gemini_Generated_Image_ps5zs3ps5zs3ps5z.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/88MCGtcs2T61u8Quodi7WG/Gemini_Generated_Image_xp388oxp388oxp38.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/9YzBuQ4XLZaR3FqJqCw6nL/Gemini_Generated_Image_prlrp7prlrp7prlr.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/iwukYwGmawUS93v5Vu6ngz/Gemini_Generated_Image_i1iu4yi1iu4yi1iu.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/fmuTQZWfAoMNtUk8YV7NoE/Gemini_Generated_Image_l88s2el88s2el88s.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/3EuciX9fDu1cb5oN41nyVK/Gemini_Generated_Image_27373y27373y2737.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/wT4xpfUqoi6WTpNPBxwB4d/Gemini_Generated_Image_7hayxb7hayxb7hay.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/k7LkK5M6U7LbXo4fHXavcr/Gemini_Generated_Image_l7lrnzl7lrnzl7lr.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/7UuHLCGburA6EXBkpBGcdB/Gemini_Generated_Image_8m0abv8m0abv8m0a.png',
    'https://uploadthingy.s3.us-west-1.amazonaws.com/jAGM5sR6pevREFVPbutMAS/Gemini_Generated_Image_auahxauahxauahxa.png',
  ];

  String _selectedAvatar = '';
  String _uploadedAvatar = '';
  final TextEditingController _nicknameController = TextEditingController();
  String _gender = '';
  final TextEditingController _bioController = TextEditingController();

  @override
  void dispose() {
    _nicknameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  bool get _canProceed {
    if (_currentStep == 1) return _selectedAvatar.isNotEmpty;
    if (_currentStep == 2) {
      return _nicknameController.text.trim().isNotEmpty && _gender.isNotEmpty;
    }
    return true;
  }

  Future<void> _handleAvatarUpload() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      // Validate file size (max 5MB)
      final file = File(image.path);
      final fileSize = await file.length();

      if (fileSize > 5 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Image size should be less than 5MB')),
          );
        }
        return;
      }

      setState(() {
        _uploadedAvatar = image.path;
        _selectedAvatar = image.path;
      });
    }
  }

  void _handleRemoveUpload() {
    setState(() {
      _uploadedAvatar = '';
      _selectedAvatar = '';
    });
  }

  void _handleNext() {
    if (_currentStep == 1 && _canProceed) {
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2 && _canProceed) {
      setState(() => _currentStep = 3);
    }
  }

  void _handleBack() {
    if (_currentStep > 1) {
      setState(() => _currentStep -= 1);
    }
  }

  Future<void> _handleComplete() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userProfileAvatar', _selectedAvatar);
      await prefs.setString(
        'userProfileNickname',
        _nicknameController.text.trim(),
      );
      await prefs.setString('userProfileGender', _gender);
      await prefs.setString('userProfileBio', _bioController.text.trim());

      widget.onComplete?.call(
        OnboardingProfileData(
          avatar: _selectedAvatar.isNotEmpty ? _selectedAvatar : null,
          nickname: _nicknameController.text.trim(),
          gender: _gender,
          bio: _bioController.text.trim(),
        ),
      );
    } catch (error) {
      debugPrint('Error saving profile: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final bool isCompact = screenSize.width < 640;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [_gradientStart, _gradientEnd],
          ),
        ),
        child: Stack(
          children: [
            // Decorative circles - React: blur-3xl
            Positioned(
              top: isCompact ? 40 : 80,
              right: isCompact ? 20 : 40,
              child: _BlurredCircle(size: isCompact ? 192 : 256),
            ),
            Positioned(
              bottom: isCompact ? 40 : 80,
              left: isCompact ? 20 : 40,
              child: _BlurredCircle(size: isCompact ? 224 : 288),
            ),

            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: isCompact ? 16 : 24,
                    vertical: isCompact ? 16 : 24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: screenSize.width >= 1024 ? 512 : 448,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Title - React: cursive-font
                        Text(
                          'Set Up Your Profile',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.pacifico(
                            fontSize: isCompact ? 32 : 40,
                            fontWeight: FontWeight.bold,
                            color: _textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Subtitle
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            _getSubtitle(),
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              color: _textSecondary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Step indicators
                        _StepIndicators(currentStep: _currentStep),
                        const SizedBox(height: 24),

                        // Glass card with steps
                        _GlassCard(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 400),
                            switchInCurve: Curves.easeIn,
                            child: _buildCurrentStep(isCompact),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getSubtitle() {
    if (_currentStep == 1) return 'Choose an avatar that represents you';
    if (_currentStep == 2) return 'Tell us your name and gender';
    return 'Share a little bit about yourself';
  }

  Widget _buildCurrentStep(bool isCompact) {
    return Container(
      key: ValueKey(_currentStep),
      child: _currentStep == 1
          ? _buildStep1(isCompact)
          : _currentStep == 2
          ? _buildStep2(isCompact)
          : _buildStep3(isCompact),
    );
  }

  Widget _buildStep1(bool isCompact) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Choose Your Avatar',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF374151),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),

        // Avatar grid - React: grid-cols-4 sm:grid-cols-5 gap-3
        _AvatarGrid(
          avatars: _presetAvatars,
          selectedAvatar: _selectedAvatar,
          uploadedAvatar: _uploadedAvatar,
          isCompact: isCompact,
          onSelect: (avatar) => setState(() => _selectedAvatar = avatar),
          onUpload: _handleAvatarUpload,
          onRemoveUpload: _handleRemoveUpload,
        ),
        const SizedBox(height: 20),

        // Next button
        SizedBox(
          width: double.infinity,
          child: _PrimaryButton(
            onPressed: _canProceed ? _handleNext : null,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Next',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(LucideIcons.arrowRight, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2(bool isCompact) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Nickname field
        Text(
          'Nickname',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        _GlassInput(
          controller: _nicknameController,
          hintText: 'Enter your nickname',
          maxLength: 20,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),

        // Gender selection
        Text(
          'Gender',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        _GenderSelection(
          selected: _gender,
          onSelect: (gender) => setState(() => _gender = gender),
        ),
        const SizedBox(height: 8),

        // Buttons row
        Row(
          children: [
            Expanded(
              child: _SecondaryButton(
                onPressed: _handleBack,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.arrowLeft, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Back',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PrimaryButton(
                onPressed: _canProceed ? _handleNext : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Next',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(LucideIcons.arrowRight, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStep3(bool isCompact) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Bio field
        Text(
          'Bio (Optional)',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 8),
        _GlassTextArea(
          controller: _bioController,
          hintText: 'Tell us about yourself...',
          maxLength: 150,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            '${_bioController.text.length}/150',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: const Color(0xFF6B7280),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Buttons row
        Row(
          children: [
            Expanded(
              child: _SecondaryButton(
                onPressed: _handleBack,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.arrowLeft, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Back',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PrimaryButton(
                onPressed: _handleComplete,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.check, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      'Complete',
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Decorative blurred circle - React: blur-3xl
class _BlurredCircle extends StatelessWidget {
  const _BlurredCircle({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.1),
        boxShadow: [
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.1),
            blurRadius: 96, // blur-3xl approximation
            spreadRadius: 48,
          ),
        ],
      ),
    );
  }
}

// Step indicators
class _StepIndicators extends StatelessWidget {
  const _StepIndicators({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final step = index + 1;
        final isActive = currentStep == step;
        final isCompleted = currentStep > step;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 10,
          height: 10,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(isActive ? 5 : 999),
            color: isCompleted
                ? const Color(0x805EADAF) // rgba(94, 173, 175, 0.5)
                : isActive
                ? _accentColor
                : const Color(0x4DFFFFFF), // rgba(255, 255, 255, 0.3)
          ),
        );
      }),
    );
  }
}

// Glass card - React: glass-card
class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24), // rounded-3xl
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12), // blur(12px)
        child: Container(
          decoration: BoxDecoration(
            color: _glassCardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _glassCardBorder, width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 25,
                offset: Offset(0, 10),
                spreadRadius: -5,
              ),
            ],
          ),
          padding: const EdgeInsets.all(32), // p-6 sm:p-8
          child: child,
        ),
      ),
    );
  }
}

// Avatar grid
class _AvatarGrid extends StatelessWidget {
  const _AvatarGrid({
    required this.avatars,
    required this.selectedAvatar,
    required this.uploadedAvatar,
    required this.isCompact,
    required this.onSelect,
    required this.onUpload,
    required this.onRemoveUpload,
  });

  final List<String> avatars;
  final String selectedAvatar;
  final String uploadedAvatar;
  final bool isCompact;
  final ValueChanged<String> onSelect;
  final VoidCallback onUpload;
  final VoidCallback onRemoveUpload;

  @override
  Widget build(BuildContext context) {
    final int crossAxisCount = isCompact ? 4 : 5;
    final double spacing = 12; // gap-3

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      mainAxisSpacing: spacing,
      crossAxisSpacing: spacing,
      children: [
        // Upload button or uploaded avatar preview
        _UploadAvatarTile(
          uploadedAvatar: uploadedAvatar,
          selectedAvatar: selectedAvatar,
          onSelect: () => onSelect(uploadedAvatar),
          onUpload: onUpload,
          onRemove: onRemoveUpload,
        ),

        // Preset avatars
        ...avatars.map(
          (url) => _AvatarTile(
            url: url,
            isSelected: selectedAvatar == url,
            onTap: () => onSelect(url),
          ),
        ),
      ],
    );
  }
}

// Avatar tile
class _AvatarTile extends StatelessWidget {
  const _AvatarTile({
    required this.url,
    required this.isSelected,
    required this.onTap,
  });

  final String url;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? _accentColor : Colors.transparent,
            width: 2,
          ),
          boxShadow: isSelected
              ? const [
                  BoxShadow(
                    color: Color(0x665EADAF), // rgba(94, 173, 175, 0.4)
                    blurRadius: 15,
                    spreadRadius: 0,
                  ),
                ]
              : null,
        ),
        child: ClipOval(
          child: Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => Container(
              color: Colors.grey[300],
              child: const Icon(LucideIcons.user, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }
}

// Upload avatar tile
class _UploadAvatarTile extends StatelessWidget {
  const _UploadAvatarTile({
    required this.uploadedAvatar,
    required this.selectedAvatar,
    required this.onSelect,
    required this.onUpload,
    required this.onRemove,
  });

  final String uploadedAvatar;
  final String selectedAvatar;
  final VoidCallback onSelect;
  final VoidCallback onUpload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    if (uploadedAvatar.isNotEmpty) {
      // Show uploaded avatar with X button
      final bool isSelected = selectedAvatar == uploadedAvatar;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          GestureDetector(
            onTap: onSelect,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? _accentColor : Colors.transparent,
                  width: 2,
                ),
                boxShadow: isSelected
                    ? const [
                        BoxShadow(color: Color(0x665EADAF), blurRadius: 15),
                      ]
                    : null,
              ),
              child: ClipOval(
                child: uploadedAvatar.startsWith('http')
                    ? Image.network(uploadedAvatar, fit: BoxFit.cover)
                    : Image.file(File(uploadedAvatar), fit: BoxFit.cover),
              ),
            ),
          ),
          Positioned(
            top: -4,
            right: -4,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444), // red-500
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(LucideIcons.x, size: 14, color: Colors.white),
              ),
            ),
          ),
        ],
      );
    }

    // Show upload button
    return GestureDetector(
      onTap: onUpload,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: _uploadAvatarBg,
          border: Border.all(
            color: _uploadAvatarBorder,
            width: 2,
            style: BorderStyle.solid, // dashed border simulation
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.upload,
              size: 20,
              color: Color(0xFF0D9488), // teal-600
            ),
            const SizedBox(height: 2),
            Text(
              'Upload',
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F766E), // teal-700
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

// Gender selection
class _GenderSelection extends StatelessWidget {
  const _GenderSelection({required this.selected, required this.onSelect});

  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    const options = ['Male', 'Female', 'Other'];

    return Row(
      children: options.map((option) {
        final isSelected = selected == option;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4), // gap-2
            child: GestureDetector(
              onTap: () => onSelect(option),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(vertical: 12), // py-3
                decoration: BoxDecoration(
                  color: isSelected ? _genderSelectedBg : _genderBg,
                  borderRadius: BorderRadius.circular(999), // rounded-full
                  border: Border.all(
                    color: isSelected ? _accentColor : _genderBorder,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    option,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? _textPrimary : _textSecondary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

// Glass input field
class _GlassInput extends StatelessWidget {
  const _GlassInput({
    required this.controller,
    required this.hintText,
    this.maxLength,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999), // rounded-full
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), // blur(8px)
        child: TextField(
          controller: controller,
          maxLength: maxLength,
          onChanged: onChanged,
          style: GoogleFonts.poppins(fontSize: 14, color: _textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.poppins(
              fontSize: 14,
              color: _placeholderText,
            ),
            filled: true,
            fillColor: _glassInputBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: const BorderSide(color: _glassInputBorder, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: const BorderSide(color: _glassInputBorder, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(999),
              borderSide: const BorderSide(
                color: _glassInputFocusBorder,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, // px-4
              vertical: 12, // py-3
            ),
            counterText: '', // Hide character counter
          ),
        ),
      ),
    );
  }
}

// Glass textarea
class _GlassTextArea extends StatelessWidget {
  const _GlassTextArea({
    required this.controller,
    required this.hintText,
    this.maxLength,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hintText;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24), // rounded-3xl
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), // blur(8px)
        child: TextField(
          controller: controller,
          maxLength: maxLength,
          maxLines: 4,
          onChanged: onChanged,
          style: GoogleFonts.poppins(fontSize: 14, color: _textPrimary),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: GoogleFonts.poppins(
              fontSize: 14,
              color: _placeholderText,
            ),
            filled: true,
            fillColor: _glassInputBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: _glassInputBorder, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(color: _glassInputBorder, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(24),
              borderSide: const BorderSide(
                color: Color(0x805EADAF), // focus ring color
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16, // px-4
              vertical: 12, // py-3
            ),
            counterText: '', // Hide character counter
          ),
        ),
      ),
    );
  }
}

// Primary button (glass-button)
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.child, this.onPressed});

  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999), // rounded-full
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // blur(10px)
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(vertical: 16), // py-4
              decoration: BoxDecoration(
                color: onPressed != null
                    ? _glassButtonBg
                    : _glassButtonBg.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: onPressed != null
                      ? _glassButtonBorder
                      : _glassButtonBorder.withValues(alpha: 0.5),
                  width: 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 25,
                    offset: Offset(0, 10),
                    spreadRadius: -5,
                  ),
                ],
              ),
              child: DefaultTextStyle(
                style: GoogleFonts.poppins(
                  color: onPressed != null
                      ? _glassButtonText
                      : _glassButtonText.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w600,
                ),
                child: IconTheme(
                  data: IconThemeData(
                    color: onPressed != null
                        ? _glassButtonText
                        : _glassButtonText.withValues(alpha: 0.5),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Secondary button (glass-button-secondary)
class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({required this.child, this.onPressed});

  final Widget child;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999), // rounded-full
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10), // blur(10px)
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(vertical: 16), // py-4
              decoration: BoxDecoration(
                color: _secondaryButtonBg,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: _secondaryButtonBorder, width: 1),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x1A000000),
                    blurRadius: 25,
                    offset: Offset(0, 10),
                    spreadRadius: -5,
                  ),
                ],
              ),
              child: DefaultTextStyle(
                style: GoogleFonts.poppins(
                  color: _secondaryButtonText,
                  fontWeight: FontWeight.w600,
                ),
                child: IconTheme(
                  data: const IconThemeData(color: _secondaryButtonText),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
