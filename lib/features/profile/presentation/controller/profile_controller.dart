import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:travel_seluna_app/component/dialogs/common_snackbar.dart';
import 'package:travel_seluna_app/component/pickers/common_country_picker.dart';
import 'package:travel_seluna_app/component/pickers/common_image_picker.dart';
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
      if (profile.gallery.isNotEmpty) {
        photos.assignAll(profile.resolvedGalleryUrls);
      }
    } catch (e) {
      debugPrint('Failed to fetch remote profile: $e');
    }
  }

  // --- Edit Profile Logic ---

  Future<void> pickDate(BuildContext context) async {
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

      if (dob.value.isNotEmpty) {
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

  Future<void> savePhotos() async {
    _storage.setString('profile_photos', photos.join(','));

    // Upload local file paths if any
    final localFiles = photos
        .where((p) => !p.startsWith('http'))
        .map((p) => File(p))
        .toList();

    if (localFiles.isNotEmpty) {
      setLoading(true);
      try {
        final res = await _profileRepository.updateProfile(
          gallery: localFiles,
          data: {
            'location_visibility':
                rxProfile.value?.locationVisibility ?? 'Show exact city',
          },
        );
        rxProfile.value = res;
      } catch (e) {
        debugPrint('Failed to upload gallery photos: $e');
      } finally {
        setLoading(false);
      }
    }

    Get.back<void>();
    CommonSnackbar.showSuccess(
      title: "Success",
      message: "Photos saved successfully.",
    );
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
