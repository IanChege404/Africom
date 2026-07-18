import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:afri_commerce/database/hive_encryption.dart';

@HiveType(typeId: 0)
class UserProfile {
  @HiveField(0)
  final String id;
  @HiveField(1)
  final String name;
  @HiveField(2)
  final String email;
  @HiveField(3)
  final String? phone;
  @HiveField(4)
  final String? profileImage;
  @HiveField(5)
  final String? dateOfBirth;
  @HiveField(6)
  final String? gender;
  @HiveField(7)
  bool isPhoneVerified;
  @HiveField(8)
  bool isEmailVerified;

  UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.profileImage,
    this.dateOfBirth,
    this.gender,
    this.isPhoneVerified = false,
    this.isEmailVerified = false,
  });

  UserProfile copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    String? dateOfBirth,
    String? gender,
    bool? isPhoneVerified,
    bool? isEmailVerified,
  }) {
    return UserProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      isPhoneVerified: isPhoneVerified ?? this.isPhoneVerified,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
    );
  }
}

class UserProvider extends ChangeNotifier {
  UserProfile? _userProfile;
  bool _isLoading = false;
  String? _error;
  String? _successMessage;
  late Box<UserProfile> _userBox;

  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  UserProvider();

  Future<void> initialize() async {
    try {
      if (!Hive.isBoxOpen('user_profile')) {
        final cipher = await HiveEncryption.getCipher();
        _userBox = await Hive.openBox<UserProfile>(
          'user_profile',
          encryptionCipher: cipher,
        );
      } else {
        _userBox = Hive.box<UserProfile>('user_profile');
      }
      _loadUserProfile();
    } catch (e) {
      _error = 'Failed to initialize UserProvider: $e';
      notifyListeners();
    }
  }

  void _loadUserProfile() {
    try {
      if (_userBox.isNotEmpty) {
        _userProfile = _userBox.get('profile');
      }
    } catch (e) {
      _error = 'Failed to load profile: $e';
    }
    notifyListeners();
  }

  Future<void> initializeUser(UserProfile profile) async {
    _userProfile = profile;
    await _userBox.put('profile', profile);
    notifyListeners();
  }

  Future<void> _saveProfile() async {
    if (_userProfile != null && _userBox.isOpen) {
      try {
        await _userBox.put('profile', _userProfile!);
      } catch (e) {
        _error = 'Failed to save profile: $e';
      }
    }
  }

  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    String? dateOfBirth,
    String? gender,
  }) async {
    if (_userProfile == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _userProfile = _userProfile!.copyWith(
        name: name,
        email: email,
        phone: phone,
        profileImage: profileImage,
        dateOfBirth: dateOfBirth,
        gender: gender,
      );

      await _saveProfile();
      _successMessage = 'Profile updated successfully';
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfileImage(String imagePath) async {
    if (_userProfile == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 300));

      _userProfile = _userProfile!.copyWith(profileImage: imagePath);
      await _saveProfile();
      _successMessage = 'Profile picture updated';
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyPhone(String phone) async {
    if (_userProfile == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _userProfile = _userProfile!.copyWith(
        phone: phone,
        isPhoneVerified: true,
      );

      await _saveProfile();
      _successMessage = 'Phone verified successfully';
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyEmail() async {
    if (_userProfile == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await Future.delayed(const Duration(milliseconds: 500));

      _userProfile = _userProfile!.copyWith(isEmailVerified: true);
      await _saveProfile();
      _successMessage = 'Email verified successfully';
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearMessage() {
    _successMessage = null;
    _error = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> createDefaultProfile(
      String userId, String email, String phone) async {
    if (_userProfile != null) return;

    try {
      _userProfile = UserProfile(
        id: userId,
        name: 'User',
        email: email,
        phone: phone,
      );
      await _saveProfile();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to create profile: $e';
      notifyListeners();
    }
  }
}
