import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/directory_user.dart';

class DirectoryService {
  static const _url = 'https://jsonplaceholder.typicode.com/users';

  static Future<List<DirectoryUser>> fetchUsers() async {
    final response =
        await http.get(Uri.parse(_url)).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw Exception('Server responded with ${response.statusCode}');
    }
    final list = jsonDecode(response.body) as List;
    return list
        .map((e) => DirectoryUser.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
