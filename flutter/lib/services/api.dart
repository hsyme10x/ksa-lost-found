import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pingo/main.dart';

Future<Map<String, dynamic>> fetchData({
  required String method,
  required String path,
  Map<String, dynamic>? body,
}) async {
  final String baseUrl = 'https://jwp.db.or.kr';
  final url = Uri.parse('$baseUrl$path');
  const storage = FlutterSecureStorage();
  final String? token = await storage.read(key: 'jwt_token');
  final Map<String, String> headers = {
    'Content-Type': 'application/json',
  };

  if (token != null) {
    headers['Authorization'] = 'Bearer $token';
  }

  try {
    http.Response response;
    switch (method.toUpperCase()) {
      case 'GET':
        response = await http.get(url, headers: headers);
        break;
      case 'POST':
        response = await http.post(url, headers: headers, body: json.encode(body));
        break;
      default:
        throw Exception('Invalid method: $method');
    }

    String rawBody = utf8.decode(response.bodyBytes);
    // print('DEBUG Server Response: $rawBody');

    Map<String, dynamic> responseData = {};

    try {
      final dynamic decoded = json.decode(rawBody);
      if (decoded is List) {
        responseData = {'data': decoded};
      } else if (decoded is Map<String, dynamic>) {
        responseData = decoded;
      }
    } catch (e) {
      responseData = {'message': 'JSON 파싱 에러'};
    }
    
    responseData['success'] = (response.statusCode >= 200 && response.statusCode < 300);
    responseData['statusCode'] = response.statusCode;
    
    return responseData;

  } catch (e) {
    // print('DEBUG Network Error: $e');
    rethrow;
  }
}

Future<Map<String, dynamic>> fetchMultipart({
  required BuildContext context,
  required String path,
  required Map<String, String> fields,
  required List<XFile> images,
}) async {
  final String baseUrl = 'https://jwp.db.or.kr';
  final url = Uri.parse('$baseUrl$path');
  const storage = FlutterSecureStorage();
  final String? token = await storage.read(key: 'jwt_token');
  var request = http.MultipartRequest('POST', url);
  
  if (token != null) {
    request.headers['Authorization'] = 'Bearer $token';
  }
  
  request.fields.addAll(fields);

  for (var image in images) {
    request.files.add(await http.MultipartFile.fromPath(
      'images',
      image.path,
    ));
  }

  try {
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    Map<String, dynamic> responseData = {};
    
    try {
      responseData = json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      responseData = {'message': context.l10n.finalConfirmErrorInterpret};
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      responseData['success'] = true;
    } else {
      responseData['success'] = false;
    }
    responseData['statusCode'] = response.statusCode;
    return responseData;

  } catch (e) {
    rethrow;
  }
}

// =================================

Future<void> updateFcmToken(String token) async {
  try {
    await fetchData(
      method: 'POST',
      path: '/user/update-fcm-token',
      body: {'token': token},
    );
  } catch (e) {
  rethrow;
  }
}
