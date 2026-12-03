import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/cloud_task.dart';

/// Cloud sync for tasks. It uses the free JSONPlaceholder test API as the
/// "cloud" so it works with no account. To use a real backend, change
/// [_endpoint] (or swap this class for Firebase/Firestore).
class CloudService {
  static const _endpoint = 'https://jsonplaceholder.typicode.com/posts';

  static Future<void> syncTasks(List<CloudTask> tasks) async {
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
      throw Exception('Server responded with ${response.statusCode}');
    }
  }
}
