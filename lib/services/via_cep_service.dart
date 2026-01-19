import 'dart:convert';
import 'package:http/http.dart' as http;

class ViaCepService {
  static const String baseUrl = 'https://viacep.com.br/ws';

  /// Fetch address data by CEP (postal code)
  /// Returns a map with address data or null if not found
  static Future<Map<String, dynamic>?> getAddressByCep(String cep) async {
    // Remove non-numeric characters
    final cleanCep = cep.replaceAll(RegExp(r'[^0-9]'), '');

    if (cleanCep.length != 8) {
      throw Exception('CEP must have 8 digits');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$cleanCep/json'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // ViaCEP returns an object with "erro" property if not found
        if (data.containsKey('erro')) {
          return null;
        }

        return {
          'street': data['logradouro'] ?? '',
          'neighborhood': data['bairro'] ?? '',
          'city': data['localidade'] ?? '',
          'state': data['uf'] ?? '',
          'postalCode': cleanCep,
        };
      }

      return null;
    } catch (e) {
      throw Exception('Failed to fetch address: $e');
    }
  }
}
