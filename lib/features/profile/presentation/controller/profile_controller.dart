import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/component/pickers/common_country_picker.dart';
import 'package:travel_seluna_app/component/pickers/common_image_picker.dart';
import 'package:travel_seluna_app/core/network/api_envelope.dart';
import 'package:travel_seluna_app/core/network/token_manager.dart';
import 'package:travel_seluna_app/core/routing/app_routes.dart';
import 'package:travel_seluna_app/data/models/user_model.dart';
import 'package:travel_seluna_app/data/models/user_models.dart';
import 'package:travel_seluna_app/data/repositories/profile_repository.dart';
import 'package:travel_seluna_app/services/storage/shared_preferences_service.dart';
import 'package:travel_seluna_app/shared/controllers/base_controller.dart';
import 'package:travel_seluna_app/utils/constants/api_constants.dart';
import 'package:travel_seluna_app/utils/extensions/context_extensions.dart';

class ProfileController extends BaseController {
  final formKey = GlobalKey<FormState>();

  // Controllers
  final nameController = TextEditingController();
  final dobController = TextEditingController();
  final cityController = TextEditingController();
  final countryController = TextEditingController();
  final aboutController = TextEditingController();

  final SharedPreferencesService _storage = Get.find<SharedPreferencesService>();
  final ProfileRepository _profileRepository = Get.find<ProfileRepository>();

  final Rxn<UserModel> rxUser = Rxn<UserModel>();
  final Rxn<UserProfile> rxProfile = Rxn<UserProfile>();

  // Extra details reactive states
  final RxString dob = ''.obs;
  final RxString city = ''.obs;
  final RxString country = ''.obs;
  final RxString about = ''.obs;

  // Photos list reactive state
  final RxList<String> photos = <String>[].obs;

  /// What the server holds, to tell whether there is anything to save.
  List<String> _savedPhotos = <String>[];

  final RxBool isUploadingAvatar = false.obs;
  final RxBool isSavingPhotos = false.obs;

  /// Display photo: the real profile photo, or null when the user has none.
  String? get avatarUrl =>
      rxProfile.value?.resolvedImageUrl ??
      ApiConstants.resolveMediaUrl(rxUser.value?.profileImage);

  String get displayName {
    final n = (rxProfile.value?.name ?? rxUser.value?.name ?? '').trim();
    return n.isNotEmpty ? n : 'Traveler';
  }

  /// True only for a paid, active subscription (the free plan shows no banner).
  bool get isPlus {
    final sub = rxProfile.value?.subscription;
    if (sub == null) return false;
    if ('${sub['status']}'.toLowerCase() != 'active') return false;
    if (sub['isFree'] == true) return false;
    final plan = sub['plan'];
    final name =
        '${sub['planName'] ?? sub['name'] ?? (plan is Map ? plan['name'] : plan) ?? ''}'
            .toLowerCase();
    return name.isNotEmpty && name != 'free' && name != 'null';
  }

  @override
  void onInit() {
    super.onInit();
    loadUserData();
    fetchRemoteProfile();
  }

  void loadUserData() {
    final user = _storage.getUser();
    rxUser.value = user;

    if (user != null) {
      nameController.text = user.name ?? '';
    } else {
      nameController.text = '';
    }

    dob.value = _storage.getString('profile_dob') ?? '';
    city.value = _storage.getString('profile_city') ?? '';
    country.value = _storage.getString('profile_country') ?? '';
    about.value = _storage.getString('profile_about') ?? 'Tell the community a little about yourself...';

    final savedPhotos = _storage.getString('profile_photos');
    if (savedPhotos != null && savedPhotos.isNotEmpty) {
      photos.assignAll(savedPhotos.split(','));
      _savedPhotos = photos.toList();
    } else {
      photos.clear();
    }

    dobController.text = dob.value;
    cityController.text = city.value;
    countryController.text = country.value;
    aboutController.text = about.value == 'Tell the community a little about yourself...' ? '' : about.value;
  }

  Future<void> fetchRemoteProfile() async {
    try {
      final profile = await _profileRepository.getProfile();
      rxProfile.value = profile;

      if (profile.name != null && profile.name!.isNotEmpty) {
        nameController.text = profile.name!;
        final current = rxUser.value ?? UserModel();
        rxUser.value = current.copyWith(
          name: profile.name,
          email: profile.email,
          profileImage: profile.image,
        );
      }
      if (profile.city != null && profile.city!.isNotEmpty) {
        city.value = profile.city!;
        cityController.text = profile.city!;
      }
      if (profile.country != null && profile.country!.isNotEmpty) {
        country.value = profile.country!;
        countryController.text = profile.country!;
      }
      if (profile.bio != null && profile.bio!.isNotEmpty) {
        about.value = profile.bio!;
        aboutController.text = profile.bio!;
      }
      if (profile.dateOfBirth != null) {
        final d = profile.dateOfBirth!;
        dob.value = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
        dobController.text = dob.value;
      }
      await _applyGallery(profile);
    } catch (e) {
      debugPrint('Failed to fetch remote profile: $e');
    }
  }

  // --- Edit Profile Logic ---

  /// After the identity check the date of birth comes from the ID document,
  /// and the server ignores any change to it.
  bool get isDobLocked =>
      rxProfile.value?.identityVerified ??
      rxUser.value?.identityVerified ??
      false;

  Future<void> pickDate(BuildContext context) async {
    if (isDobLocked) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(1996, 10, 14),
      firstDate: DateTime(1950),
      lastDate: DateTime(2015),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: ColorScheme.dark(
              primary: ctx.appColors.buttonGradientStart,
              surface: ctx.appColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      dobController.text =
          '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> selectCountry(BuildContext context) async {
    final selectedCountry = await CommonCountryPicker.show(
      context: context,
    );
    if (selectedCountry != null) {
      countryController.text = selectedCountry.name;
      country.value = selectedCountry.name;
    }
  }

  Future<void> saveProfile() async {
    if (formKey.currentState?.validate() ?? false) {
      final currentUser = rxUser.value ?? UserModel();
      final updatedUser = currentUser.copyWith(
        name: nameController.text.trim(),
      );

      _storage.saveUser(updatedUser);
      rxUser.value = updatedUser;

      dob.value = dobController.text.trim();
      city.value = cityController.text.trim();
      country.value = countryController.text.trim();
      about.value = aboutController.text.trim().isEmpty
          ? 'Tell the community a little about yourself...'
          : aboutController.text.trim();

      _storage.setString('profile_dob', dob.value);
      _storage.setString('profile_city', city.value);
      _storage.setString('profile_country', country.value);
      _storage.setString('profile_about', about.value);

      final data = <String, dynamic>{
        'name': nameController.text.trim(),
        'bio': aboutController.text.trim(),
        'city': cityController.text.trim(),
        'country': countryController.text.trim(),
        'location_visibility':
            rxProfile.value?.locationVisibility ?? 'Show exact city',
        'show_my_age': rxProfile.value?.showMyAge ?? true,
        'show_up_coming_trips': rxProfile.value?.showUpcomingTrips ?? true,
        'allow_match_suggestions':
            rxProfile.value?.allowMatchSuggestions ?? true,
        'allow_all_events_invitations':
            rxProfile.value?.allowAllEventsInvitations ?? true,
        'notifications_settings':
            rxProfile.value?.notificationSettings.toJson() ?? {
              'all_notifications': true,
              'matches': true,
              'messages': true,
              'events': true,
              'offer_and_updates': true,
            },
      };

      if (dob.value.isNotEmpty && !isDobLocked) {
        data['date_of_birth'] = dob.value;
      }

      setLoading(true);
      try {
        final res = await _profileRepository.updateProfile(data: data);
        rxProfile.value = res;
        Get.back<void>();
        CommonSnackbar.showSuccess(
          title: "Profile Update",
          message: "Profile details updated successfully",
        );
      } catch (e) {
        Get.back<void>();
        CommonSnackbar.showSuccess(
          title: "Profile Update",
          message: "Profile details saved locally",
        );
      } finally {
        setLoading(false);
      }
    }
  }

  // --- Photos Management Logic ---

  Future<void> addPhoto(BuildContext context) async {
    if (photos.length >= 6) {
      CommonSnackbar.showError(
        title: "Limit Reached",
        message: "You can upload a maximum of 6 photos.",
      );
      return;
    }
    final file = await CommonImagePicker.show(context: context);
    if (file != null) {
      photos.add(file.path);
    }
  }

  void removePhoto(int index) {
    if (index < photos.length) {
      photos.removeAt(index);
    }
  }

  /// Shows the server's photos and keeps a copy in shared preferences.
  Future<void> _applyGallery(UserProfile profile) async {
    _savedPhotos = profile.resolvedGalleryUrls;
    photos.assignAll(_savedPhotos);
    await _storage.setString('profile_photos', _savedPhotos.join(','));
  }

  /// PATCH /user/profile resets privacy switches that are left out of
  /// "data", so the current values are always sent with an upload.
  Map<String, dynamic> _privacyData() => <String, dynamic>{
        'location_visibility':
            rxProfile.value?.locationVisibility ?? 'Show exact city',
        'show_my_age': rxProfile.value?.showMyAge ?? true,
        'show_up_coming_trips': rxProfile.value?.showUpcomingTrips ?? true,
        'allow_match_suggestions':
            rxProfile.value?.allowMatchSuggestions ?? true,
        'allow_all_events_invitations':
            rxProfile.value?.allowAllEventsInvitations ?? true,
      };

  String _reason(Object error) => error is ApiException
      ? error.toString()
      : 'Please check your connection and try again.';

  Future<void> uploadAvatar(String path) async {
    if (isUploadingAvatar.value) return;
    isUploadingAvatar.value = true;
    try {
      final res = await _profileRepository.updateProfile(
        avatar: File(path),
        data: _privacyData(),
      );
      rxProfile.value = res;
      final user = (rxUser.value ?? UserModel()).copyWith(
        profileImage: res.resolvedImageUrl,
      );
      rxUser.value = user;
      await _storage.saveUser(user);
      CommonSnackbar.showSuccess(
        title: "Profile photo",
        message: "Your photo has been updated.",
      );
    } catch (e) {
      CommonSnackbar.showError(title: "Upload failed", message: _reason(e));
    } finally {
      isUploadingAvatar.value = false;
    }
  }

  /// Sends only what changed: new files plus the list of photos to keep, or
  /// one delete for each removed photo.
  Future<UserProfile> _saveChanges() async {
    final kept = photos.where((p) => p.startsWith('http')).toList();
    final added = <File>[
      for (final p in photos)
        if (!p.startsWith('http')) File(p),
    ];

    if (added.isNotEmpty) {
      return _profileRepository.updateProfile(
        gallery: added,
        data: <String, dynamic>{
          ..._privacyData(),
          'gallery': kept.map(ProfileRepository.galleryPath).toList(),
        },
      );
    }

    UserProfile? res;
    for (final url in _savedPhotos.where((p) => !kept.contains(p)).toList()) {
      res = await _profileRepository.deleteGalleryPhoto(url);
      _savedPhotos = res.resolvedGalleryUrls;
    }
    return res ?? await _profileRepository.getProfile();
  }

  /// For a server without those features: it replaces the whole gallery on
  /// upload, so photos already there have to be sent again with the new ones.
  Future<UserProfile> _resendGallery() async {
    final files = <File>[];
    final stamp = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < photos.length; i++) {
      final path = photos[i];
      if (!path.startsWith('http')) {
        files.add(File(path));
        continue;
      }
      final last = path.split('.').last.toLowerCase();
      final ext = const ['png', 'webp', 'heic'].contains(last) ? last : 'jpg';
      final target = '${Directory.systemTemp.path}/gallery_${stamp}_$i.$ext';
      await Dio().download(path, target);
      files.add(File(target));
    }
    return _profileRepository.updateProfile(
      gallery: files,
      data: _privacyData(),
    );
  }

  Future<void> savePhotos() async {
    if (isSavingPhotos.value) return;
    if (photos.join(',') == _savedPhotos.join(',')) {
      Get.back<void>();
      return;
    }
    if (photos.length < 2) {
      CommonSnackbar.showError(
        title: "Photos required",
        message: "Please keep at least 2 photos.",
      );
      return;
    }

    isSavingPhotos.value = true;
    try {
      final res = await _profileRepository.supportsGalleryEditing()
          ? await _saveChanges()
          : await _resendGallery();
      rxProfile.value = res;
      await _applyGallery(res);
      Get.back<void>();
      CommonSnackbar.showSuccess(
        title: "Success",
        message: "Photos saved successfully.",
      );
    } catch (e) {
      CommonSnackbar.showError(title: "Photos not saved", message: _reason(e));
    } finally {
      isSavingPhotos.value = false;
    }
  }

  // --- Auth Logic ---

  Future<void> logout() async {
    final tokenManager = Get.find<TokenManager>();
    await tokenManager.clear();
    await _storage.clearUser();
    rxUser.value = null;
    Get.offAllNamed(AppRoutes.authWelcome);
  }

  @override
  void onClose() {
    nameController.dispose();
    dobController.dispose();
    cityController.dispose();
    countryController.dispose();
    aboutController.dispose();
    super.onClose();
  }
}
