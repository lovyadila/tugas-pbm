class Constants {
  static const String baseUrl = 'https://task.itprojects.web.id';
  
  static const String loginEndpoint = '/api/auth/login';
  static const String productsEndpoint = '/api/products';
  
  static const Duration connectionTimeout = Duration(seconds: 30);
  
  static const String tokenKey = 'auth_token';
}