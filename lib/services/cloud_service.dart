import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/cloud_task.dart';

/// Cloud sync service for tasks with Firebase Firestore integration
/// and fallback REST API sync.
class CloudService {
  static const _endpoint = 'https://jsonplaceholder.typicode.com/posts';
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Syncs tasks to Firebase Firestore (`tasks` collection).
  /// Falls back to HTTP REST endpoint if Firebase Firestore is unavailable.
  static Future<void> syncTasks(List<CloudTask> tasks) async {
    try {
      final batch = _firestore.batch();
      final collection = _firestore.collection('tasks');

      for (final t in tasks) {
        final docRef = collection.doc(t.id);
        batch.set(docRef, t.toJson(), SetOptions(merge: true));
      }

      await batch.commit().timeout(const Duration(seconds: 15));
      debugPrint('Synced ${tasks.length} tasks to Firebase Firestore.');
    } catch (e) {
      debugPrint('Firestore sync error ($e). Using REST fallback...');
      await _syncToRestApi(tasks);
    }
  }

  /// Fetches tasks from Firebase Firestore collection (`tasks`).
  static Future<List<CloudTask>> fetchFirebaseTasks() async {
    final snapshot = await _firestore
        .collection('tasks')
        .get()
        .timeout(const Duration(seconds: 15));
    return snapshot.docs
        .map((doc) => CloudTask.fromJson(doc.data()))
        .toList();
  }

  static Future<void> _syncToRestApi(List<CloudTask> tasks) async {
    final response = await http
        .post(
          Uri.parse(_endpoint),
          headers: {'Content-Type': 'application/json; charset=UTF-8'},
          body: jsonEncode({
            'userId': 1,
            'title': 'smart-dashboard-tasks',
            'body': jsonEncode(tasks.map((t) => t.toJson()).toList()),
          }),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Server responded with status ${response.statusCode}');
    }
  }
}
