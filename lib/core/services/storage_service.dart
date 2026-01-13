import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_profile.dart';

class StorageService {
  static const String _userProfileKey = 'user_profile';
  static const String _profileCompletedKey = 'profile_completed';

  final SharedPreferences _prefs;

  // ValueNotifier to notify listeners when profile changes
  final ValueNotifier<UserProfile?> profileNotifier = ValueNotifier(null);

  StorageService(this._prefs) {
    // Initialize the notifier with current profile
    profileNotifier.value = getUserProfile();
  }

  // Save user profile
  Future<bool> saveUserProfile(UserProfile profile) async {
    try {
      final jsonString = json.encode(profile.toJson());
      final result = await _prefs.setString(_userProfileKey, jsonString);
      if (result) {
        await _prefs.setBool(_profileCompletedKey, true);
        // Notify listeners that profile has changed
        profileNotifier.value = profile;
      }
      return result;
    } catch (e) {
      return false;
    }
  }

  // Get user profile
  UserProfile? getUserProfile() {
    try {
      final jsonString = _prefs.getString(_userProfileKey);
      if (jsonString == null) return null;

      final jsonMap = json.decode(jsonString) as Map<String, dynamic>;
      return UserProfile.fromJson(jsonMap);
    } catch (e) {
      return null;
    }
  }

  // Check if profile is completed
  bool isProfileCompleted() {
    return _prefs.getBool(_profileCompletedKey) ?? false;
  }

  // Clear profile (for testing or logout)
  Future<bool> clearProfile() async {
    await _prefs.remove(_userProfileKey);
    await _prefs.remove(_profileCompletedKey);
    // Notify listeners that profile has been cleared
    profileNotifier.value = null;
    return true;
  }
}
