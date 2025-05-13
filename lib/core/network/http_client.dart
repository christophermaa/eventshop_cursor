import 'package:http/http.dart' as http;
// import 'package:dio/dio.dart'; // Alternative HTTP client
// import '../config/app_config.dart'; // To get base URL if needed

/// A simple HTTP client service for making network requests.
/// This can be used to call Supabase Edge Functions or other REST APIs.
/// 
/// Consider using a more robust package like Dio for advanced features
/// like interceptors, FormData, request cancellation, etc.
class HttpClientService {
  // Using http package as an example
  final http.Client _client;

  // If using Dio:
  // final Dio _dio;

  HttpClientService({http.Client? client}) : _client = client ?? http.Client();

  // Example: Using Dio with a base URL and interceptors
  // HttpClientService() :
  //   _dio = Dio(BaseOptions(
  //     baseUrl: AppConfig.current.apiBaseUrl, // Assuming you have this in AppConfig
  //     connectTimeout: Duration(seconds: 5),
  //     receiveTimeout: Duration(seconds: 3),
  //   )) {
  //     _dio.interceptors.add(LogInterceptor(responseBody: true)); // For logging
  //     // Add other interceptors (e.g., for adding auth tokens)
  //   }

  /// Makes a GET request.
  /// Throws [Exception] if the request fails.
  Future<http.Response> get(Uri url, {Map<String, String>? headers}) async {
    // TODO: Add default headers if needed (e.g., Authorization, Content-Type)
    // final defaultHeaders = {
    //   'Content-Type': 'application/json; charset=UTF-8',
    //   // 'Authorization': 'Bearer YOUR_TOKEN' // Get token from auth state or secure storage
    // };
    // final effectiveHeaders = {...defaultHeaders, ...?headers};

    try {
      final response = await _client.get(url, headers: headers);
      // _handleResponse(response); // Optional: common response handling/error checking
      return response;
    } catch (e) {
      // Log error or handle specific network exceptions
      // print('HTTP GET Error: $e');
      rethrow; // Or throw a custom AppNetworkException
    }
  }

  /// Makes a POST request.
  /// Throws [Exception] if the request fails.
  Future<http.Response> post(Uri url, {Map<String, String>? headers, Object? body}) async {
    try {
      final response = await _client.post(url, headers: headers, body: body);
      // _handleResponse(response);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // TODO: Add put, delete, patch methods as needed

  // Optional: A common method to handle responses or check for errors
  // void _handleResponse(http.Response response) {
  //   if (response.statusCode >= 400) {
  //     // Consider throwing a specific AppNetworkException with status code and message
  //     throw Exception('HTTP Error: ${response.statusCode} ${response.reasonPhrase}');
  //   }
  // }

  /// Closes the HTTP client. Should be called when the service is disposed.
  void dispose() {
    _client.close();
    // if using Dio: _dio.close();
  }
} 