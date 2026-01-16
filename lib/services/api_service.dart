import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/user_role.dart';

class ApiService {
  static const String baseUrl = 'https://dormederes.com/connectcreator/api';

  static Future<Map<String, dynamic>> login({
    required UserRole role,
    required String phone,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'role': role == UserRole.sponsor ? 'sponsor' : 'creator',
          'phone': phone,
          'password': password,
        }),
      );

      debugPrint('Login Response: ${response.body}');
      try {
        final data = jsonDecode(response.body);
        return data;
      } catch (e) {
         return {'status': false, 'message': 'Invalid Server Response: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}'};
      }
    } catch (e) {
      debugPrint('Login Error: $e');
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> signup({
    required UserRole role,
    required Map<String, dynamic> fields,
  }) async {
    final url = Uri.parse('$baseUrl/signup.php');
    
    // Add role to fields
    final body = {
      'role': role == UserRole.sponsor ? 'sponsor' : 'creator',
      ...fields,
    };

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      debugPrint('Signup Response: ${response.body}');
      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      debugPrint('Signup Error: $e');
      return {'status': false, 'message': 'Connection error'};
    }
  }

  static Future<Map<String, dynamic>> getProfile({
    required int userId,
    required UserRole role,
  }) async {
    final roleStr = role == UserRole.sponsor ? 'sponsor' : 'creator';
    final url = Uri.parse('$baseUrl/profile.php?id=$userId&role=$roleStr');

    try {
      final response = await http.get(url);
      debugPrint('Profile Response: ${response.body}');
      
      try {
        final data = jsonDecode(response.body);
        return data;
      } catch (e) {
         return {'status': false, 'message': 'Invalid Server Response'};
      }
    } catch (e) {
      debugPrint('Profile Error: $e');
      return {'status': false, 'message': 'Connection error'};
    }
  }

  static Future<Map<String, dynamic>> checkResponse(http.Response response) async {
      try {
        final data = jsonDecode(response.body);
        return data;
      } catch (e) {
         return {'status': false, 'message': 'Invalid Server Response: ${response.body}'};
      }
  }

  static Future<Map<String, dynamic>> getFeed() async {
    final url = Uri.parse('$baseUrl/feed.php');
    try {
      final response = await http.get(url);
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> applyToCampaign(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/applications.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getApplications({required int userId, required UserRole role}) async {
    final roleStr = role == UserRole.sponsor ? 'sponsor' : 'creator';
    final url = Uri.parse('$baseUrl/applications.php?user_id=$userId&role=$roleStr');
    try {
      final response = await http.get(url);
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> createCampaign(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/manage_campaigns.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getCampaigns(int sponsorId) async {
    final url = Uri.parse('$baseUrl/manage_campaigns.php?sponsor_id=$sponsorId');
    try {
      final response = await http.get(url);
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> createPackage(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/manage_packages.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getPackages(int creatorId) async {
    final url = Uri.parse('$baseUrl/manage_packages.php?creator_id=$creatorId');
    try {
      final response = await http.get(url);
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }
  static Future<Map<String, dynamic>> updatePackage(Map<String, dynamic> data) async {
    final url = Uri.parse('$baseUrl/manage_packages.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({...data, 'action': 'update'}),
      );
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> deletePackage(int packageId) async {
    final url = Uri.parse('$baseUrl/manage_packages.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': packageId, 'action': 'delete'}),
      );
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  // --- Chat ---

  static Future<Map<String, dynamic>> createChat({required int sponsorId, required int creatorId}) async {
    final url = Uri.parse('$baseUrl/chat.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'create_chat',
          'sponsor_id': sponsorId,
          'creator_id': creatorId,
        }),
      );
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getChats({required int userId, required UserRole role}) async {
    final roleStr = role == UserRole.sponsor ? 'sponsor' : 'creator';
    final url = Uri.parse('$baseUrl/chat.php?action=get_chats&user_id=$userId&role=$roleStr');
    try {
      final response = await http.get(url);
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> getMessages(int chatId) async {
    final url = Uri.parse('$baseUrl/chat.php?action=get_messages&chat_id=$chatId');
    try {
      final response = await http.get(url);
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }

  static Future<Map<String, dynamic>> sendMessage({
    required int chatId,
    required UserRole senderRole,
    required int senderId,
    required String message,
  }) async {
    final url = Uri.parse('$baseUrl/chat.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'action': 'send_message',
          'chat_id': chatId,
          'sender_type': senderRole == UserRole.sponsor ? 'sponsor' : 'creator',
          'sender_id': senderId,
          'message': message,
        }),
      );
      return checkResponse(response);
    } catch (e) {
      return {'status': false, 'message': 'Connection error: $e'};
    }
  }
}
