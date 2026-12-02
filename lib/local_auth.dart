import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';



// USER PROFILE MODEL - Holds the user's email, username, and bio.
class UserProfile {
  const UserProfile({
    required this.email,
    required this.username,
    this.bio = '',
  });

  final String email;
  final String username;
  final String bio;
}





// LOCAL AUTHENTICATION AND ACCOUNT MANAGEMENT
class LocalAuth {

  // LOCAL STORAGE - Saves and retrieves data on the device.
  static final _storage = SharedPreferencesAsync();



  // SESSION KEY - Identifies the currently logged-in account.
  static const _sessionKey = 'iloilo.session.v1.email';



  // PASSWORD HASHING - Uses PBKDF2 with SHA-256.
  static final _passwordHasher = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 600000,
    bits: 256,
  );



  // ACCOUNT KEY - Creates a unique storage key using the user's email.
  static String _accountKey(String email) {
    return 'iloilo.account.v1.${email.trim().toLowerCase()}';
  }



  // HASH PASSWORD - Converts the password into a hash using a salt.
  static Future<List<int>> _hashPassword(
    String password,
    List<int> salt,
  ) async {
    final key = await _passwordHasher.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );

    return key.extractBytes();
  }





  // ACCOUNT REGISTRATION - CREATE ACCOUNT SCREEN

  static Future<bool> register({
    required String email,
    required String username,
    required String password,
  }) async {

    // EMAIL NORMALIZATION - Removes spaces and converts to lowercase.
    final normalizedEmail = email.trim().toLowerCase();
    final key = _accountKey(normalizedEmail);



    // DUPLICATE ACCOUNT CHECK - Prevents duplicate email registration.
    if (await _storage.getString(key) != null) return false;



    // PASSWORD PROTECTION - Generates a random salt and password hash.
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final hash = await _hashPassword(password, salt);



    // ACCOUNT INFORMATION - Collects the information for storage.
    final account = {
      'email': normalizedEmail,
      'username': username.trim(),
      'bio': '',
      'salt': base64Encode(salt),
      'passwordHash': base64Encode(hash),
    };



    // SAVE ACCOUNT - Stores the account locally in JSON format.
    await _storage.setString(key, jsonEncode(account));
    return true;
  }





  // ACCOUNT LOGIN - LOGIN SCREEN

  static Future<String?> login({
    required String email,
    required String password,
  }) async {

    // RETRIEVE ACCOUNT - Finds the account using the email.
    final normalizedEmail = email.trim().toLowerCase();
    final saved = await _storage.getString(_accountKey(normalizedEmail));



    // ACCOUNT CHECK - Checks if the account exists.
    if (saved == null) {
      if (kDebugMode) debugPrint('Login: no saved account for this email.');
      return null;
    }



    // ACCOUNT DATA - Retrieves the saved username, salt, and password hash.
    final account = jsonDecode(saved) as Map<String, dynamic>;
    final username = account['username'] as String;
    final salt = base64Decode(account['salt'] as String);
    final expected = base64Decode(account['passwordHash'] as String);



    // PASSWORD HASHING - Hashes the entered password using the saved salt.
    final actual = await _hashPassword(password, salt);



    // PASSWORD VERIFICATION - Compares the entered and saved password hashes.
    if (actual.length != expected.length) return null;

    var difference = 0;
    for (var i = 0; i < actual.length; i++) {
      difference |= actual[i] ^ expected[i];
    }



    // INCORRECT PASSWORD - Returns null if the hashes do not match.
    if (difference != 0) {
      if (kDebugMode) debugPrint('Login: password did not match.');
      return null;
    }



    // SAVE SESSION - Keeps the user logged in after successful login.
    await _storage.setString(_sessionKey, normalizedEmail);
    return username;
  }





  // SESSION MANAGEMENT - WELCOME SCREEN

  static Future<bool> hasActiveSession() async {

    // ACTIVE SESSION CHECK - Checks if the user is already logged in.
    final email = await _storage.getString(_sessionKey);
    if (email == null || email.isEmpty) return false;



    // ACCOUNT CHECK - Checks if the saved account still exists.
    final account = await _storage.getString(_accountKey(email));
    if (account != null) return true;



    // INVALID SESSION - Removes the session if the account no longer exists.
    await logout();
    return false;
  }





  // LOGOUT - PROFILE SCREEN

  // Removes the current session without deleting the account.
  static Future<void> logout() async {
    await _storage.remove(_sessionKey);
  }





  // CURRENT USER ACCOUNT

  // CURRENT EMAIL - Identifies the currently logged-in user.
  // Used to separate scheduled trips and visited places per account.
  static Future<String?> currentEmail() async {
    final email = await _storage.getString(_sessionKey);
    if (email == null || email.isEmpty) return null;
    return email;
  }





  // RETRIEVE USER PROFILE - PROFILE SCREEN

  static Future<UserProfile?> currentProfile() async {

    // CURRENT ACCOUNT - Identifies the currently logged-in user.
    final email = await currentEmail();
    if (email == null) return null;



    // RETRIEVE ACCOUNT - Retrieves the saved account from local storage.
    final saved = await _storage.getString(_accountKey(email));
    if (saved == null) return null;



    // RETURN PROFILE - Returns the user's email, username, and bio.
    final account = jsonDecode(saved) as Map<String, dynamic>;
    return UserProfile(
      email: account['email'] as String? ?? email,
      username: account['username'] as String? ?? '',
      bio: account['bio'] as String? ?? '',
    );
  }





  // UPDATE USER PROFILE - EDIT PROFILE SCREEN

  static Future<UserProfile> updateProfile({
    required String username,
    required String bio,
  }) async {

    // SESSION CHECK - Checks if a user is currently logged in.
    final email = await currentEmail();
    if (email == null) throw StateError('No signed-in account.');



    // RETRIEVE ACCOUNT - Retrieves the existing account.
    final key = _accountKey(email);
    final saved = await _storage.getString(key);
    if (saved == null) throw StateError('The account no longer exists.');



    // UPDATE PROFILE - Updates only the username and bio.
    final account = jsonDecode(saved) as Map<String, dynamic>;
    account['username'] = username.trim();
    account['bio'] = bio.trim();



    // SAVE UPDATED PROFILE - Stores the changes locally.
    await _storage.setString(key, jsonEncode(account));



    // RETURN UPDATED PROFILE - Returns the updated user information.
    return UserProfile(
      email: account['email'] as String? ?? email,
      username: account['username'] as String,
      bio: account['bio'] as String,
    );
  }
}