import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/product_model.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final _storage = const FlutterSecureStorage();

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // LOGIN
  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.loginEndpoint}');
      
      print(' Login URL: $url');
      print(' Username: $username');
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      ).timeout(Constants.connectionTimeout);

      print(' Status: ${response.statusCode}');
      print(' Body: ${response.body}');
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        if (data['data'] != null && data['data']['token'] != null) {
          await _saveToken(data['data']['token']);
          return {
            'success': true,
            'message': data['message'] ?? 'Login berhasil',
            'token': data['data']['token'],
          };
        }
      }
      
      return {
        'success': false,
        'message': data['message'] ?? 'Login gagal',
      };
    } catch (e) {
      print('❌ Error: $e');
      return {
        'success': false,
        'message': 'Error: ${e.toString()}',
      };
    }
  }

  // GET ALL DRAFT PRODUCTS
  Future<ProductResponse> getDraftProducts() async {
    try {
      final token = await getToken();
      print('🔑 Token: ${token != null ? "Ada" : "Tidak ada"}');
      
      if (token == null) {
        return ProductResponse(
          success: false,
          message: 'Token tidak ditemukan, silakan login ulang',
        );
      }
      
      final url = Uri.parse('${Constants.baseUrl}${Constants.productsEndpoint}');
      final headers = await _getAuthHeaders();
      
      print(' GET Products: $url');
      print(' Headers: $headers');
      
      final response = await http.get(url, headers: headers).timeout(
        Constants.connectionTimeout,
      );
      
      print(' Status: ${response.statusCode}');
      print(' Body: ${response.body}');
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        final result = ProductResponse.fromJson(data);
        print('✅ Jumlah produk: ${result.data?.length ?? 0}');
        return result;
      } else {
        return ProductResponse(
          success: false,
          message: data['message'] ?? 'Gagal mengambil draft produk',
        );
      }
    } catch (e) {
      print('❌ Error getProducts: $e');
      return ProductResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // CREATE DRAFT PRODUCT
  Future<ProductResponse> createDraftProduct(Product product) async {
    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.productsEndpoint}');
      final headers = await _getAuthHeaders();
      
      print(' POST Product: $url');
      print(' Body: ${product.toJson()}');
      
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(product.toJson()),
      ).timeout(Constants.connectionTimeout);
      
      print(' Status: ${response.statusCode}');
      print(' Body: ${response.body}');
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return ProductResponse.fromJson(data);
      } else {
        return ProductResponse(
          success: false,
          message: data['message'] ?? 'Gagal menyimpan draft produk',
        );
      }
    } catch (e) {
      print('❌ Error createProduct: $e');
      return ProductResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // DELETE DRAFT PRODUCT
  Future<ProductResponse> deleteDraftProduct(int productId) async {
    try {
      final url = Uri.parse('${Constants.baseUrl}${Constants.productsEndpoint}/$productId');
      final headers = await _getAuthHeaders();
      
      print('DELETE Product: $url');
      
      final response = await http.delete(url, headers: headers).timeout(
        Constants.connectionTimeout,
      );
      
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');
      
      final data = jsonDecode(response.body);
      
      if (response.statusCode == 200) {
        return ProductResponse.fromJson(data);
      } else {
        return ProductResponse(
          success: false,
          message: data['message'] ?? 'Gagal menghapus produk',
        );
      }
    } catch (e) {
      print('❌ Error deleteProduct: $e');
      return ProductResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }

  // TOKEN MANAGEMENT
  Future<void> _saveToken(String token) async {
    await _storage.write(key: Constants.tokenKey, value: token);
    print('✅ Token tersimpan');
  }

  Future<String?> getToken() async {
    return await _storage.read(key: Constants.tokenKey);
  }

  Future<void> logout() async {
    await _storage.delete(key: Constants.tokenKey);
    print('✅ Logout, token terhapus');
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }
}