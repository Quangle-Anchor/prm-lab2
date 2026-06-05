import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/publication.dart';

class OpenAlexApiService {
  static const String _baseUrl = 'api.openalex.org';
  static const String _worksPath = '/works';

  /// Fetches publications from OpenAlex matching the [topicQuery].
  /// Fetches up to 50 publications to provide reliable trend data.
  Future<List<Publication>> fetchPublications(String topicQuery) async {
    if (topicQuery.trim().isEmpty) {
      return [];
    }

    final queryParameters = {
      'search': topicQuery.trim(),
      'per-page': '50',
    };

    final uri = Uri.https(_baseUrl, _worksPath, queryParameters);

    try {
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'mailto:academic-analyzer@example.com (University Assignment)',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final results = data['results'];

        if (results is List) {
          return results.map((item) => Publication.fromJson(item)).toList();
        } else {
          throw Exception('Invalid data format returned by server.');
        }
      } else {
        throw Exception('Server returned error status code: ${response.statusCode}');
      }
    } on http.ClientException {
      throw Exception('Network error: Please check your internet connection.');
    } on Exception catch (e) {
      throw Exception('Failed to load publications: ${e.toString().replaceAll('Exception:', '').trim()}');
    }
  }
}
