import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:cryptography/cryptography.dart';

class StorageService {
  static late SharedPreferences prefs;
  static late Box<dynamic> usersBox;

  static final Pbkdf2 _passwordHasher = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000,
    bits: 256,
  );

  static Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    await Hive.initFlutter();
    usersBox = await Hive.openBox<dynamic>('users');
  }

  static Future<bool> registerAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();

    if (usersBox.containsKey(normalizedEmail)) {
      return false;
    }

    final salt = List<int>.generate(16,(_) => Random.secure().nextInt(256));

    final passwordHash = await _passwordHasher.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final hashBytes = await passwordHash.extractBytes();

    await usersBox.put(normalizedEmail, {
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': normalizedEmail,
      'passwordHash': base64Encode(hashBytes),
      'salt': base64Encode(salt),
    });

    return true;
  }

  static Future<bool> authenticateUser({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = usersBox.get(normalizedEmail);

    if (user == null) {
      return false;
    }

    final salt = base64Decode(user['salt'] as String);
    final savedHash = user['passwordHash'] as String;

    final passwordHash = await _passwordHasher.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    final enteredHash = base64Encode(
      await passwordHash.extractBytes(),
    );

    if (savedHash != enteredHash) {
      return false;
    }

    await saveUser(
      '${user['firstName']} ${user['lastName']}',
      normalizedEmail,
    );

    await prefs.setString('firstName', user['firstName'] as String);
    await prefs.setString('lastName', user['lastName'] as String);

    return true;
  }

  static Future<bool> updateUserName({
    required String email,
    required String firstName,
    required String lastName,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final user = usersBox.get(normalizedEmail);

    if (user == null) {
      return false;
    }

    user['firstName'] = firstName.trim();
    user['lastName'] = lastName.trim();

    await usersBox.put(normalizedEmail, user);

    await prefs.setString('firstName', firstName.trim());
    await prefs.setString('lastName', lastName.trim());
    await prefs.setString(
      'userName',
      '${firstName.trim()} ${lastName.trim()}',
    );

    return true;
  }

  static Future<void> saveLogin(bool value) async {
    await prefs.setBool('isLoggedIn', value);

    if (!value) {
      await prefs.remove('userEmail');
      await prefs.remove('userName');
      await prefs.remove('firstName');
      await prefs.remove('lastName');
    }
  }

  static bool getLogin() {
    return (prefs.getBool('isLoggedIn') ?? false) &&
        getUserEmail().isNotEmpty;
  }

  static Future<void> saveUser(String name, String email) async {
    await prefs.setString('userName', name);
    await prefs.setString('userEmail', email.trim().toLowerCase());
  }

  static String getUserName() {
    return prefs.getString('userName') ?? 'Movie Lover';
  }

  static String getUserEmail() {
    return prefs.getString('userEmail') ?? '';
  }

  static String getFirstName() {
    return prefs.getString('firstName') ?? '';
  }

  static String getLastName() {
    return prefs.getString('lastName') ?? '';
  }

  static Future<void> savePersonalInformation({
    required String firstName,
    required String lastName,
    required String email,
  }) async {
    await updateUserName(
      email: email,
      firstName: firstName,
      lastName: lastName,
    );
  }

  static Future<void> saveProfileImage(String imageData) async {
    await prefs.setString('profileImage', imageData);
  }

  static String getProfileImage() {
    return prefs.getString('profileImage') ?? '';
  }

  static Future<void> removeProfileImage() async {
    await prefs.remove('profileImage');
  }

  static Future<void> saveThemeMode(ThemeMode mode) async {
    await prefs.setBool('isDarkMode', mode == ThemeMode.dark);
  }

  static ThemeMode getThemeMode() {
    final isDark = prefs.getBool('isDarkMode') ?? true;
    return isDark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> saveNotificationsEnabled(bool value) async {
    await prefs.setBool('notificationsEnabled', value);
  }

  static bool getNotificationsEnabled() {
    return prefs.getBool('notificationsEnabled') ?? true;
  }

  static Future<void> saveFavorites(List<int> ids) async {
    await prefs.setStringList(
      'favorites',
      ids.map((id) => id.toString()).toList(),
    );
  }

  static List<int> getFavorites() {
    return (prefs.getStringList('favorites') ?? [])
        .map((id) => int.parse(id))
        .toList();
  }

  static Future<void> saveWatchlist(List<int> ids) async {
    await prefs.setStringList(
      'watchlist',
      ids.map((id) => id.toString()).toList(),
    );
  }

  static List<int> getWatchlist() {
    return (prefs.getStringList('watchlist') ?? [])
        .map((id) => int.parse(id))
        .toList();
  }
}