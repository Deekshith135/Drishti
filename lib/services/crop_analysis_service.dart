import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CropAnalysisService {
  static const String baseUrl =
      'http://10.170.150.58:8090'; // For physical device
  // Use 'http://localhost:8000' for iOS simulator
  // Use your actual server IP for physical devices

  Future<Map<String, dynamic>> analyzeCropImage(File imageFile) async {
    try {
      // Create multipart request
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/predict'),
      );

      // Add file to request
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
        throw Exception('Failed to analyze image: ${response.statusCode}');
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}
