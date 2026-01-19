import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/card.dart';
import '../models/purchase.dart';
import '../models/investment.dart';

class ApiService {
  // Use 10.0.2.2 for Android emulator (maps to host's localhost)
  // Use localhost for iOS simulator
  // In production, replace with your production API URL
  static const String baseUrl = 'http://10.0.2.2:8080/api';
  // For iOS simulator or web, use: 'http://localhost:8080/api'
  String? _token;

  ApiService() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  Future<void> _clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // Auth methods
  Future<Map<String, dynamic>> register(User user, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register'),
      headers: _headers,
      body: jsonEncode({
        ...user.toJson(),
        'password': password,
        'password_confirmation': password,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      await _saveToken(data['token']);
      return data;
    }
    
    // Parse error message from response
    try {
      final errorData = jsonDecode(response.body);
      final message = errorData['message'] ?? errorData['error'] ?? 'Registration failed';
      throw Exception(message);
    } catch (e) {
      throw Exception('Registration failed: ${response.body}');
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      await _saveToken(data['token']);
      return data;
    }
    
    // Parse error message from response
    try {
      final errorData = jsonDecode(response.body);
      final message = errorData['message'] ?? errorData['error'] ?? 'Login failed';
      throw Exception(message);
    } catch (e) {
      throw Exception('Login failed: ${response.body}');
    }
  }

  Future<void> logout() async {
    await _clearToken();
  }

  // Card methods
  Future<List<Card>> getCards() async {
    final response = await http.get(
      Uri.parse('$baseUrl/cards'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Card.fromJson(json)).toList();
    }
    throw Exception('Failed to load cards: ${response.body}');
  }

  Future<Card> createCard(Card card) async {
    final response = await http.post(
      Uri.parse('$baseUrl/cards'),
      headers: _headers,
      body: jsonEncode(card.toJson()),
    );

    if (response.statusCode == 201) {
      return Card.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create card: ${response.body}');
  }

  Future<void> deleteCard(int cardId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/cards/$cardId'),
      headers: _headers,
    );

    if (response.statusCode != 204) {
      try {
        final errorData = jsonDecode(response.body);
        final message = errorData['message'] ?? errorData['error'] ?? 'Failed to delete card';
        throw Exception(message);
      } catch (e) {
        throw Exception('Failed to delete card: ${response.body}');
      }
    }
  }

  // Purchase methods
  Future<List<Purchase>> getPurchases() async {
    final response = await http.get(
      Uri.parse('$baseUrl/purchases'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Purchase.fromJson(json)).toList();
    }
    throw Exception('Failed to load purchases: ${response.body}');
  }

  Future<Purchase> createPurchase(Purchase purchase) async {
    final response = await http.post(
      Uri.parse('$baseUrl/purchases'),
      headers: _headers,
      body: jsonEncode(purchase.toJson()),
    );

    if (response.statusCode == 201) {
      return Purchase.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create purchase: ${response.body}');
  }

  Future<Purchase> updatePurchase(int purchaseId, Purchase purchase) async {
    final response = await http.put(
      Uri.parse('$baseUrl/purchases/$purchaseId'),
      headers: _headers,
      body: jsonEncode(purchase.toJson()),
    );

    if (response.statusCode == 200) {
      return Purchase.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to update purchase: ${response.body}');
  }

  Future<Map<String, dynamic>> getPurchaseSavings(int purchaseId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/purchases/$purchaseId/savings'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception('Failed to load savings: ${response.body}');
  }

  // Investment methods
  Future<List<Investment>> getInvestments() async {
    final response = await http.get(
      Uri.parse('$baseUrl/investments'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Investment.fromJson(json)).toList();
    }
    throw Exception('Failed to load investments: ${response.body}');
  }

  Future<Investment> createInvestment(Investment investment) async {
    final response = await http.post(
      Uri.parse('$baseUrl/investments'),
      headers: _headers,
      body: jsonEncode(investment.toJson()),
    );

    if (response.statusCode == 201) {
      return Investment.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create investment: ${response.body}');
  }

  // News methods
  Future<List<Map<String, dynamic>>> getNews() async {
    final response = await http.get(
      Uri.parse('$baseUrl/news'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return List<Map<String, dynamic>>.from(data['news'] ?? []);
    }
    throw Exception('Failed to load news: ${response.body}');
  }
}
