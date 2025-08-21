import 'package:brands_application/Data/brand.dart';
import 'package:brands_application/Data/products.dart';
import 'package:dio/dio.dart';

class ApiClient {
  static const String baseUrl = 'https://darza.pdayh.com/api/wXUrOS9N7W2824';
  static const String storeLink = 'wXUrOS9N7W2824';
  static const String language = 'ar';
  static String? authToken;

  static Dio createDio({bool auth = false}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        headers: headers(auth: auth),
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          print('Dio Error: ${error.message}');
          return handler.next(error);
        },
      ),
    );

    return dio;
  }

  static Map<String, String> headers({bool auth = false}) {
    final h = <String, String>{
      'Accept': 'application/json',
      'language': language,
      'store_link': storeLink,
    };
    if (auth && authToken != null && authToken!.isNotEmpty) {
      h['Authorization'] = 'Bearer $authToken';
    }
    return h;
  }

  static Future<String> login({
    required String email,
    required String password,
    String deviceType = 'Android',
    String loginUsing = 'email',
  }) async {
    final dio = createDio();

    final formData = FormData.fromMap({
      'login_using': loginUsing,
      'email': email,
      'password': password,
      'device_type': deviceType,
    });
    try {
      final response = await dio.post('/user/login', data: formData);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          'Login failed: HTTP ${response.statusCode}\n${response.data}',
        );
      }

      final body = response.data;
      final token = body['user']?['s_access_token']?.toString();
      if (token == null || token.isEmpty) {
        throw Exception('Token not found in response: ${response.data}');
      }
      authToken = token;
      return token;
    } on DioException catch (e) {
      throw Exception('Login error: ${e.message}');
    }
  }

  static Future<List<Brand>> getBrands() async {
    final dio = createDio();

    try {
      final response = await dio.get('/user/get-brands');

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}: ${response.data}');
      }

      final decoded = response.data;
      final List list = (decoded['brands'] as List? ?? const []);
      return list
          .map((e) => Brand.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('Get brands error: ${e.message}');
    }
  }

  static Future<List<ProductItem>> getProductsByBrand({
    required int storeBrandId,
    String name = '',
  }) async {
    if (authToken == null || authToken!.isEmpty) {
      throw Exception('لا يوجد توكن — اعمل تسجيل دخول أولاً.');
    }

    final dio = createDio(auth: true);

    try {
      final response = await dio.get(
        '/user/get-products',
        queryParameters: {'store_brand_id': storeBrandId, 'name': name},
      );

      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}: ${response.data}');
      }

      final decoded = response.data;
      final List list = (decoded['products'] as List? ?? const []);
      return list
          .map((e) => ProductItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception('Get products error: ${e.message}');
    }
  }
}
