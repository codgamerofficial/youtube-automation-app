import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static late SharedPreferences _prefs;
  static late Directory _appDir;

  static Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
    _appDir = await getApplicationDocumentsDirectory();
  }

  // SharedPreferences methods
  static Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  static String? getString(String key) {
    return _prefs.getString(key);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  static bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  static Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  static int? getInt(String key) {
    return _prefs.getInt(key);
  }

  static Future<void> setDouble(String key, double value) async {
    await _prefs.setDouble(key, value);
  }

  static double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  static Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  static bool containsKey(String key) {
    return _prefs.containsKey(key);
  }

  static Future<void> clear() async {
    await _prefs.clear();
  }

  // File system methods
  static Directory get appDirectory => _appDir;

  static Future<File> getFile(String filename) async {
    return File('${_appDir.path}/$filename');
  }

  static Future<String> readFile(String filename) async {
    final file = await getFile(filename);
    if (await file.exists()) {
      return await file.readAsString();
    }
    return '';
  }

  static Future<void> writeFile(String filename, String content) async {
    final file = await getFile(filename);
    await file.writeAsString(content);
  }

  static Future<bool> fileExists(String filename) async {
    final file = await getFile(filename);
    return await file.exists();
  }

  static Future<void> deleteFile(String filename) async {
    final file = await getFile(filename);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<List<FileSystemEntity>> listFiles() async {
    return _appDir.list().toList();
  }

  // Specific app data methods
  static Future<void> saveApiKey(String key) async {
    await setString('youtube_api_key', key);
  }

  static String? getApiKey() {
    return getString('youtube_api_key');
  }

  static Future<void> saveAccessToken(String token) async {
    await setString('youtube_access_token', token);
  }

  static String? getAccessToken() {
    return getString('youtube_access_token');
  }

  static Future<void> saveRefreshToken(String token) async {
    await setString('youtube_refresh_token', token);
  }

  static String? getRefreshToken() {
    return getString('youtube_refresh_token');
  }

  static Future<void> setFirstLaunch(bool isFirst) async {
    await setBool('is_first_launch', isFirst);
  }

  static bool isFirstLaunch() {
    return getBool('is_first_launch') ?? true;
  }
}