import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cloud_task.dart';
import '../models/place.dart';

/// App-wide state, saved on the device with shared_preferences.
class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  static const contactKeys = ['security', 'adviser', 'email', 'sms'];

  late SharedPreferences _prefs;

  String userName = 'Clyde Ian D. Tinimbang';
  bool fingerprintEnabled = false;
  DateTime? lastLogin;
  DateTime? lastSync;
  List<CloudTask> tasks = [];
  final Map<String, String> contacts = {};
  final Map<String, Place> places = {};

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    userName = _prefs.getString('userName') ?? userName;
    fingerprintEnabled = _prefs.getBool('fingerprintEnabled') ?? false;
    lastLogin = _readDate('lastLogin');
    lastSync = _readDate('lastSync');

    final raw = _prefs.getString('tasks');
    if (raw != null) {
      tasks = (jsonDecode(raw) as List)
          .map((e) => CloudTask.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    for (final key in contactKeys) {
      contacts[key] = _prefs.getString('contact_$key') ?? '';
    }

    final rawPlaces = _prefs.getString('pinned_places');
    if (rawPlaces != null) {
      try {
        final map = jsonDecode(rawPlaces) as Map<String, dynamic>;
        map.forEach((key, val) {
          places[key] = Place.fromJson(val as Map<String, dynamic>);
        });
      } catch (_) {}
    }
  }

  DateTime? _readDate(String key) {
    final s = _prefs.getString(key);
    return s == null ? null : DateTime.tryParse(s);
  }

  // ---- Contacts ----
  Future<void> setContact(String key, String value) async {
    contacts[key] = value.trim();
    await _prefs.setString('contact_$key', contacts[key]!);
    notifyListeners();
  }

  // ---- Places (Home, Work, School) ----
  Future<void> setPlace(String name, double lat, double lng) async {
    places[name] = Place(name: name, lat: lat, lng: lng);
    await _savePlaces();
  }

  Future<void> removePlace(String name) async {
    places.remove(name);
    await _savePlaces();
  }

  Future<void> _savePlaces() async {
    final map = places.map((k, v) => MapEntry(k, v.toJson()));
    await _prefs.setString('pinned_places', jsonEncode(map));
    notifyListeners();
  }

  // ---- Security ----
  Future<void> setFingerprintEnabled(bool value) async {
    fingerprintEnabled = value;
    await _prefs.setBool('fingerprintEnabled', value);
    notifyListeners();
  }

  Future<void> recordLogin() async {
    lastLogin = DateTime.now();
    await _prefs.setString('lastLogin', lastLogin!.toIso8601String());
    notifyListeners();
  }

  // ---- Tasks ----
  Future<void> _saveTasks() async {
    await _prefs.setString(
      'tasks',
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> addTask(String title) async {
    tasks.add(CloudTask(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
    ));
    await _saveTasks();
  }

  Future<void> toggleTask(CloudTask task) async {
    task.done = !task.done;
    task.synced = false;
    await _saveTasks();
  }

  Future<void> deleteTask(CloudTask task) async {
    tasks.remove(task);
    await _saveTasks();
  }

  Future<void> markAllSynced() async {
    for (final t in tasks) {
      t.synced = true;
    }
    lastSync = DateTime.now();
    await _prefs.setString('lastSync', lastSync!.toIso8601String());
    await _saveTasks();
  }
}
