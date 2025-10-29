import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class ApiService {
  // Backend base URL
  static const String baseUrl = 'http://10.170.150.58:8091';
  
  String? _authToken;
  
  // Set auth token (expects Firebase UID for current backend auth)
  void setAuthToken(String token) {
    _authToken = token;
  }
  
  // Get headers with auth token
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };
  
  // ============================================
  // Authentication
  // ============================================
  
  Future<Map<String, dynamic>> registerUser({
    required String firebaseUid,
    String? email,
    String? phoneNumber,
    String? displayName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'firebase_uid': firebaseUid,
          'email': email,
          'phone_number': phoneNumber,
          'display_name': displayName,
        }),
      ).timeout(const Duration(seconds: 5));
    
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to register user: ${response.body}');
      }
    } catch (e) {
      print('Register user error: $e');
      // Don't block login if backend is unavailable
      return {'status': 'offline', 'message': 'Backend unavailable'};
    }
  }
  
  Future<Map<String, dynamic>> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('$baseUrl/auth/me'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get user info');
    }
  }
  
  // ============================================
  // Dashboard
  // ============================================
  
  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/stats'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get dashboard stats');
    }
  }
  
  // ============================================
  // Farms
  // ============================================
  
  Future<List<dynamic>> getFarms() async {
    final response = await http.get(
      Uri.parse('$baseUrl/farms'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get farms');
    }
  }
  
  Future<Map<String, dynamic>> getFarm(int farmId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/farms/$farmId'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get farm');
    }
  }
  
  Future<Map<String, dynamic>> createFarm({
    required String name,
    String? location,
    double? latitude,
    double? longitude,
    double? area,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/farms'),
      headers: _headers,
      body: json.encode({
        'name': name,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'area': area,
      }),
    );
    
    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create farm: ${response.body}');
    }
  }
  
  Future<Map<String, dynamic>> updateFarm(
    int farmId, {
    String? name,
    String? location,
    double? latitude,
    double? longitude,
    double? area,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (location != null) body['location'] = location;
    if (latitude != null) body['latitude'] = latitude;
    if (longitude != null) body['longitude'] = longitude;
    if (area != null) body['area'] = area;
    
    final response = await http.put(
      Uri.parse('$baseUrl/farms/$farmId'),
      headers: _headers,
      body: json.encode(body),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to update farm');
    }
  }
  
  Future<void> deleteFarm(int farmId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/farms/$farmId'),
      headers: _headers,
    );
    
    if (response.statusCode != 204) {
      throw Exception('Failed to delete farm');
    }
  }
  
  // ============================================
  // Crop Sections
  // ============================================
  
  Future<List<dynamic>> getCropSections(int farmId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/farms/$farmId/crops'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get crop sections');
    }
  }
  
  Future<Map<String, dynamic>> createCropSection({
    required int farmId,
    required String cropType,
    double? area,
    DateTime? plantingDate,
    DateTime? expectedHarvestDate,
    String? notes,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/crops'),
      headers: _headers,
      body: json.encode({
        'farm_id': farmId,
        'crop_type': cropType,
        'area': area,
        'planting_date': plantingDate?.toIso8601String(),
        'expected_harvest_date': expectedHarvestDate?.toIso8601String(),
        'notes': notes,
      }),
    );
    
    if (response.statusCode == 201) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to create crop section');
    }
  }
  
  Future<Map<String, dynamic>> updateCropSection(
    int cropId, {
    String? cropType,
    double? area,
    DateTime? plantingDate,
    DateTime? expectedHarvestDate,
    String? healthStatus,
    String? notes,
  }) async {
    final body = <String, dynamic>{};
    if (cropType != null) body['crop_type'] = cropType;
    if (area != null) body['area'] = area;
    if (plantingDate != null) body['planting_date'] = plantingDate.toIso8601String();
    if (expectedHarvestDate != null) body['expected_harvest_date'] = expectedHarvestDate.toIso8601String();
    if (healthStatus != null) body['health_status'] = healthStatus;
    if (notes != null) body['notes'] = notes;
    
    final response = await http.put(
      Uri.parse('$baseUrl/crops/$cropId'),
      headers: _headers,
      body: json.encode(body),
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to update crop section');
    }
  }
  
  Future<void> deleteCropSection(int cropId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/crops/$cropId'),
      headers: _headers,
    );
    
    if (response.statusCode != 204) {
      throw Exception('Failed to delete crop section');
    }
  }
  
  // ============================================
  // Analysis
  // ============================================
  
  Future<Map<String, dynamic>> analyzeImage({
    required File imageFile,
    int? cropSectionId,
  }) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/analyze'),
    );
    
    // Add auth header
    if (_authToken != null) {
      request.headers['Authorization'] = 'Bearer $_authToken';
    }
    
    // Add crop section ID if provided
    if (cropSectionId != null) {
      request.fields['crop_section_id'] = cropSectionId.toString();
    }
    
    // Add image file
    var stream = http.ByteStream(imageFile.openRead());
    var length = await imageFile.length();
    var multipartFile = http.MultipartFile(
      'file',
      stream,
      length,
      filename: imageFile.path.split('/').last,
    );
    request.files.add(multipartFile);
    
    // Send request
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to analyze image: ${response.body}');
    }
  }
  
  Future<List<dynamic>> getAnalyses({int limit = 50}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/analyses?limit=$limit'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get analyses');
    }
  }
  
  Future<Map<String, dynamic>> getAnalysis(int analysisId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/analyses/$analysisId'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get analysis');
    }
  }
  
  // ============================================
  // Diseases
  // ============================================
  
  Future<List<dynamic>> getDiseases() async {
    final response = await http.get(
      Uri.parse('$baseUrl/diseases'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get diseases');
    }
  }
  
  Future<Map<String, dynamic>> getDisease(int diseaseId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/diseases/$diseaseId'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get disease');
    }
  }
  
  // ============================================
  // Fertilizers
  // ============================================
  
  Future<List<dynamic>> getFertilizers() async {
    final response = await http.get(
      Uri.parse('$baseUrl/fertilizers'),
      headers: _headers,
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get fertilizers');
    }
  }
  
  // ============================================
  // Suppliers
  // ============================================
  
  Future<List<dynamic>> getSuppliers({
    double? latitude,
    double? longitude,
  }) async {
    var uri = Uri.parse('$baseUrl/suppliers');
    if (latitude != null && longitude != null) {
      uri = uri.replace(queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
      });
    }
    
    final response = await http.get(uri, headers: _headers);
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get suppliers');
    }
  }
  
  // ============================================
  // Health Check
  // ============================================
  
  Future<Map<String, dynamic>> healthCheck() async {
    final response = await http.get(Uri.parse('$baseUrl/health'));
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Backend is not responding');
    }
  }
}
