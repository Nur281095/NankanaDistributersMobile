import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../app/app_routes.dart';
import '../../core/auth/session_controller.dart';
import '../../core/models/user.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../auth/data/auth_controller.dart';
import '../auth/widgets/auth_text_field.dart';
import 'models/account_models.dart';
import 'widgets/customer_area_field.dart';
import 'widgets/profile_avatar.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  factory EditProfileScreen.fromArgs(Object? args) => const EditProfileScreen();

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _shopName;
  String? _area;
  String? _savedArea;
  String _savedShopName = '';
  String? _areaError;

  bool _nameError = false;
  bool _phoneError = false;
  bool _emailError = false;
  bool _saving = false;
  bool _loading = true;
  bool _pickingPhoto = false;
  ({Uint8List bytes, String filename})? _selectedPhoto;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _phone = TextEditingController();
    _email = TextEditingController();
    _shopName = TextEditingController();
    // ignore: discarded_futures
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final cached = ref.read(sessionControllerProvider).user;
    if (cached != null) {
      _applyProfile(cached);
    }

    try {
      final user = await ref.read(authControllerProvider).refreshProfile();
      if (!mounted) return;
      _applyProfile(user);
    } catch (_) {
      // Keep cached fields if refresh fails.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyProfile(User user) {
    _name.text = user.name;
    _phone.text = user.phone;
    _email.text = user.email ?? '';
    _savedShopName = user.shopName ?? '';
    _shopName.text = _savedShopName;
    _savedArea = user.area;
    _area = _savedArea;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _shopName.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    setState(() => _pickingPhoto = true);
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 82,
        requestFullMetadata: false,
      );
      if (!mounted || photo == null) return;
      final size = await photo.length();
      if (!mounted) return;
      if (size == 0 || size > 2 * 1024 * 1024) {
        AppToast.error(
          context,
          title: 'Choose another photo',
          message: 'Choose a photo smaller than 2 MB.',
        );
        return;
      }

      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedPhoto = (bytes: bytes, filename: photo.name);
      });
    } catch (_) {
      if (!mounted) return;
      AppToast.error(
        context,
        title: 'Could not open photo',
        message: 'Please try again or choose another image.',
      );
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  bool _validate() {
    final nameInvalid = _name.text.trim().isEmpty;
    final phoneInvalid = _phone.text.trim().length < 10;
    final emailInvalid =
        _email.text.trim().isNotEmpty && !_email.text.contains('@');

    setState(() {
      _nameError = nameInvalid;
      _phoneError = phoneInvalid;
      _emailError = emailInvalid;
    });

    return !nameInvalid && !phoneInvalid && !emailInvalid;
  }

  Future<void> _save() async {
    if (!_validate()) {
      AppToast.error(
        context,
        title: 'Check your details',
        message: 'Please fix the highlighted fields and try again.',
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final shopName = _shopName.text.trim();
      final user = await ref
          .read(authControllerProvider)
          .updateProfile(
            name: _name.text.trim(),
            phone: _phone.text.trim(),
            email: _email.text.trim(),
            area: _area == _savedArea ? null : _area,
            shopName: shopName == _savedShopName ? null : shopName,
            photo: _selectedPhoto,
          );
      if (!mounted) return;
      _applyProfile(user);
      _selectedPhoto = null;
      _areaError = null;
      AppToast.success(
        context,
        title: 'Profile updated',
        message: 'Your account details have been saved.',
      );
      Navigator.of(context).maybePop();
    } catch (error) {
      if (!mounted) return;
      if (error is ValidationException) {
        setState(() => _areaError = error.errors['area']?.firstOrNull);
      }
      AppToast.error(
        context,
        title: 'Update failed',
        message: presentApiError(error),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sessionUser = ref.watch(sessionControllerProvider).user;
    final profile = sessionUser != null
        ? AccountProfile.fromUser(sessionUser)
        : AccountProfile(
            fullName: _name.text,
            phone: _phone.text,
            email: _email.text,
          );

    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Edit Profile'),
      body: _loading
          ? Center(
              child: CircularProgressIndicator(
                color: AppPalette.of(context).brandPrimary,
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xl,
                    ),
                    children: [
                      Center(
                        child: Semantics(
                          button: true,
                          label: 'Change profile photo',
                          child: GestureDetector(
                            onTap: _pickingPhoto || _saving ? null : _pickPhoto,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                ProfileAvatar(
                                  initials: profile.initials,
                                  size: 88,
                                  textStyle: AppTypography.h1(
                                    color: AppColors.textOnOrange,
                                  ).copyWith(fontSize: 28, height: 32 / 28),
                                  preview: _selectedPhoto?.bytes,
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.brandDark,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: AppPalette.of(context).surface,
                                        width: 2,
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt_outlined,
                                      size: 15,
                                      color: AppColors.textOnDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      _SectionCard(
                        title: 'Personal Information',
                        children: [
                          AuthTextField(
                            label: 'Full Name',
                            controller: _name,
                            leadingIcon: Icons.person_outline,
                            requiredMark: true,
                            hasError: _nameError,
                            onChanged: (_) {
                              if (_nameError) {
                                setState(() => _nameError = false);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AuthTextField(
                            label: 'Phone Number',
                            controller: _phone,
                            leadingIcon: Icons.phone_android,
                            requiredMark: true,
                            hasError: _phoneError,
                            helperText:
                                ref
                                        .watch(appSettingsProvider)
                                        ?.phoneVerificationRequired ==
                                    true
                                ? 'A new number must be verified again.'
                                : null,
                            keyboardType: TextInputType.phone,
                            onChanged: (_) {
                              if (_phoneError) {
                                setState(() => _phoneError = false);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          AuthTextField(
                            label: 'Email',
                            controller: _email,
                            leadingIcon: Icons.email_outlined,
                            hasError: _emailError,
                            keyboardType: TextInputType.emailAddress,
                            onChanged: (_) {
                              if (_emailError) {
                                setState(() => _emailError = false);
                              }
                            },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          CustomerAreaField(
                            value: _area,
                            errorText: _areaError,
                            onChanged: _saving
                                ? null
                                : (value) {
                                    setState(() {
                                      _area = value;
                                      _areaError = null;
                                    });
                                  },
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          if (sessionUser?.isCustomer == true) ...[
                            AppButton(
                              label: 'Apply as a shop',
                              icon: Icons.storefront_outlined,
                              variant: AppButtonVariant.secondary,
                              onPressed: _saving
                                  ? null
                                  : () => Navigator.of(
                                      context,
                                    ).pushNamed(AppRoutes.shopVerification),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              'You stay a customer until your application is '
                              'approved.',
                              style: AppTypography.caption(
                                color: AppPalette.of(context).textSecondary,
                              ),
                            ),
                          ] else
                            AuthTextField(
                              label: 'Shop or Business Name (Optional)',
                              controller: _shopName,
                              leadingIcon: Icons.storefront_outlined,
                              maxLength: 150,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                _StickyActions(
                  saving: _saving,
                  onCancel: () => Navigator.of(context).maybePop(),
                  onSave: _pickingPhoto ? null : _save,
                ),
              ],
            ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.h4(color: AppPalette.of(context).textInk),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.lg),
          ...children,
        ],
      ),
    );
  }
}

class _StickyActions extends StatelessWidget {
  const _StickyActions({
    required this.onCancel,
    required this.onSave,
    this.saving = false,
  });

  final VoidCallback onCancel;
  final VoidCallback? onSave;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        border: Border(
          top: BorderSide(color: AppPalette.of(context).borderDefault),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Cancel',
                  variant: AppButtonVariant.secondary,
                  onPressed: saving ? null : onCancel,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: AppButton(
                  label: 'Save',
                  variant: AppButtonVariant.brandFilled,
                  isLoading: saving,
                  onPressed: saving ? null : onSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
