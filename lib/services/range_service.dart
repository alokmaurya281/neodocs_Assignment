import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/range_model.dart';

class RangeService {
  final String url = "https://nd-assignment.azurewebsites.net/api/get-ranges";
  final String token = "eb3dae0a10614a7e719277e07e268b12aeb3af6d7a4655472608451b321f5a95";

  Future<List<RangeModel>> fetchRanges() async {
    final response = await http.get(
      Uri.parse(url),
      headers: {
        "Authorization": "Bearer $token",
        "Accept": "application/json",
      },
    );

    if (response.statusCode != 200) {
      throw Exception("API failed: ${response.statusCode}");
    }

    final data = jsonDecode(response.body);

    List items = [];
    if (data is List) {
      items = data;
    } else if (data is Map) {
      final firstList = data.values.firstWhere((v) => v is List, orElse: () => null);
      if (firstList is List) {
        items = firstList;
      } else {
        throw Exception('Unexpected API shape: ${data.runtimeType}');
      }
    } else {
      throw Exception('Unexpected API response type: ${data.runtimeType}');
    }

    final parsed = <RangeModel>[];
    for (final it in items) {
      if (it is Map<String, dynamic>) {
        parsed.add(RangeModel.fromJson(it));
      } else if (it is Map) {
        parsed.add(RangeModel.fromJson(Map<String, dynamic>.from(it)));
      }
    }

    print('Parsed ranges: $parsed');
    return parsed;
  }
}
