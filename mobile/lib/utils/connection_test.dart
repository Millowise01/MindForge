import 'package:http/http.dart' as http;
import 'constants.dart';

class ConnectionTest {
  static Future<bool> testBackendConnection() async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.apiBaseUrl}/health'),
      ).timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> testAllEndpoints() async {
    final results = <String, dynamic>{};
    
    try {
      // Test health endpoint
      final health = await http.get(Uri.parse('${AppConstants.apiBaseUrl}/health'));
      results['health'] = health.statusCode == 200;
      
      // Test auth endpoints (should return 400 for missing data, not 404)
      final register = await http.post(Uri.parse('${AppConstants.apiBaseUrl}/auth/register'));
      results['auth_register'] = register.statusCode == 400;
      
      final login = await http.post(Uri.parse('${AppConstants.apiBaseUrl}/auth/login'));
      results['auth_login'] = login.statusCode == 400;
      
      final guest = await http.post(Uri.parse('${AppConstants.apiBaseUrl}/auth/guest'));
      results['auth_guest'] = guest.statusCode == 201;
      
      results['overall'] = results.values.every((v) => v == true);
    } catch (e) {
      results['error'] = e.toString();
      results['overall'] = false;
    }
    
    return results;
  }
}
