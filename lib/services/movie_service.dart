import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class MovieService {
  static const String _apiKey = 'd85a6864e9e138d80e72346268730a9a';  
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static Future<List<Movie>> fetchPopularMovies() async {
    // Build the URL
    final url = Uri.parse('$_baseUrl/movie/top_rated?api_key=$_apiKey');
    
    try {
      // Make the network request
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        
          // Parse the JSON response
        final Map<String, dynamic> data = jsonDecode(response.body);

        // Extract the movies array
        final List<dynamic> results = data['results'];
        
        // Convert each JSON object to a Movie object
        return results.map((json) => Movie.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load movies: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching movies: $e');
      throw e;
    }
  }

  static Future<List<Movie>> fetchSimilarMovies(int movieId) async {
  final url = Uri.parse('$_baseUrl/movie/$movieId/similar?api_key=$_apiKey');
  
  try {
    final response = await http.get(url);
    
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final List<dynamic> results = data['results'];
      
      // Take first 5 similar movies
      return results
          .take(5)
          .map((json) => Movie.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to load similar movies');
    }
  } catch (e) {
    print('Error fetching similar movies: $e');
    return [];  // Return empty list on error
  }
}
}