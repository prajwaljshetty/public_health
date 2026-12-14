import 'dart:convert';

// App Configurations :
import 'package:public_health/config/app_config.dart';

// HTTP
import 'package:http/http.dart' as http;

// WebSocket
import 'package:web_socket_channel/web_socket_channel.dart';

// Providers
import 'package:public_health/Providers/User/user.dart';
import 'package:geolocator/geolocator.dart';

class ApiService {
  static WebSocketChannel? pickupChannel;
  static WebSocketChannel? activityChannel;

  static Future<Map<String, dynamic>> _apiRequest({
    required String method,
    required String path,
    required UserProvider userprovider,
    Map<String, String>? queryParameters,
    Map<String, dynamic>? body,
  }) async {
    try {
      var accessToken = userprovider.accesstoken;

      if (accessToken == null || accessToken.isEmpty) {
        return {
          'status': false,
          'code': 'AUTH_REQUIRED',
          'message': 'Please log in again.',
        };
      }

      final uri = Uri.parse('${AppConfig.httpBaseUrl}$path')
          .replace(queryParameters: queryParameters);

      Future<http.Response> sendRequest(String token) {
        final headers = {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        };

        switch (method) {
          case 'GET':
            return http.get(uri, headers: headers);

          case 'POST':
            return http.post(
              uri,
              headers: headers,
              body: body == null ? null : jsonEncode(body),
            );

          case 'DELETE':
            return http.delete(uri, headers: headers);

          default:
            throw ArgumentError('Unsupported HTTP method: $method');
        }
      }

      var response = await sendRequest(accessToken);

      if (response.statusCode == 401) {
        final refreshToken = userprovider.refreshtoken;

        if (refreshToken == null || refreshToken.isEmpty) {
          return {
            'status': false,
            'code': 'AUTH_REQUIRED',
            'message': 'Please log in again.',
          };
        }

        final tokenResponse = await getacesstoken(refreshtoken: refreshToken);

        if (tokenResponse['status'] != true ||
            tokenResponse['access_token'] == null) {
          return {
            'status': false,
            'code': 'REFRESH_FAILED',
            'message':
                tokenResponse['detail'] ??
                tokenResponse['message'] ??
                'Session expired. Please log in again.',
          };
        }

        accessToken = tokenResponse['access_token'] as String;

        await userprovider.updateAccessToken(accessToken);

        response = await sendRequest(accessToken);
      }

      final data = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return {
          'status': false,
          'code': response.statusCode == 401
              ? 'AUTH_REQUIRED'
              : (data['detail'] ?? 'HTTP_ERROR'),
          'message': response.statusCode == 401
              ? 'Session expired. Please log in again.'
              : (data['detail'] ?? data['message'] ?? 'Request failed.'),
          'http_status': response.statusCode,
        };
      }

      return data;
    } on http.ClientException {
      return {
        'status': false,
        'code': 'NETWORK_ERROR',
        'message': 'Unable to connect to the server.',
      };
    } on FormatException {
      return {
        'status': false,
        'code': 'INVALID_RESPONSE',
        'message': 'Invalid response received from the server.',
      };
    }
  }

  static Future<Map<String, dynamic>> login({
    required String workerid,
    required String password,
    required UserProvider userprovider,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.httpBaseUrl}/worker/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'worker_id': workerid, 'password': password}),
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          data['status'] == true) {
        await userprovider.setPref(userid: data['user_id']);

        await userprovider.setTokens(
          accesstoken: data['access_token'] as String,
          refreshtoken: data['refresh_token'] as String,
        );

        await registerDevice(userprovider: userprovider);

        return {'status': true, 'user_id': data['user_id']};
      }

      final detail = data['detail'] ?? data['message'];

      return {
        'status': false,
        'code': switch (detail) {
          'USER_NOT_FOUND' => 'USER_NOT_FOUND',
          'INCORRECT_PASSWORD' => 'INCORRECT_PASSWORD',
          _ => 'LOGIN_FAILED',
        },
      };
    } on http.ClientException {
      return {'status': false, 'code': 'NETWORK_ERROR'};
    } on FormatException {
      return {'status': false, 'code': 'INVALID_RESPONSE'};
    }
  }

  static Future<Map<String, dynamic>> registerDevice({
    required UserProvider userprovider,
  }) async {
    final deviceId = await userprovider.getDeviceId();

    final deviceConfig = userprovider.deviceConfig;

    final fcmToken = deviceConfig['fcm_token'];
    final platform = deviceConfig['platform'];

    if (fcmToken == null || fcmToken.isEmpty) {
      return {'status': false, 'code': 'FCM_TOKEN_UNAVAILABLE'};
    }

    return _apiRequest(
      method: 'POST',
      path: '/workers/notifications/register-device',
      userprovider: userprovider,
      body: {
        'device_id': deviceId,
        'fcm_token': fcmToken,
        'platform': platform,
      },
    );
  }

  static Future<Map<String, dynamic>> unregisterDevice({
    required UserProvider userprovider,
  }) async {
    final deviceId = await userprovider.getDeviceId();

    return _apiRequest(
      method: 'DELETE',
      path: '/workers/notifications/unregister-device',
      userprovider: userprovider,
      queryParameters: {'device_id': deviceId},
    );
  }

  static Future<Map<String, dynamic>> getdata({
    required UserProvider userprovider,
  }) async {
    final result = await _apiRequest(
      method: 'GET',
      path: '/worker/data',
      userprovider: userprovider,
    );

    if (result['status'] != true) {
      return {
        'status': false,
        'message': result['message'] ?? 'Unable to fetch user data.',
        'code': result['code'] ?? 'API_ERROR',
      };
    }

    final userData = result['user_data'] as Map<String, dynamic>;

    await userprovider.setUser(
      userid: userData['user_id'] as String,
      workerid: userData['worker_id'] as String,
      username: userData['user_name'] as String,
      phoneno: userData['phoneno'] as String,
      role: userData['role'] as String,
    );

    return result;
  }

  static Future<Map<String, dynamic>> getacesstoken({
    required String refreshtoken,
  }) async {
    final response = await http.post(
      Uri.parse('${AppConfig.httpBaseUrl}/worker/refresh'),
      headers: {'Authorization': 'Bearer $refreshtoken'},
    );

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<WebSocketChannel?> pickupsStream({
    required UserProvider userprovider,
  }) async {
    try {
      final accessToken = userprovider.accesstoken;

      if (accessToken == null || accessToken.isEmpty) {
        return null;
      }

      final channel = WebSocketChannel.connect(
        Uri.parse('${AppConfig.webSocketBaseUrl}/worker/pickups'),
      );

      await channel.ready;

      channel.sink.add(accessToken);

      pickupChannel = channel;

      return channel;
    } catch (error) {
      return null;
    }
  }

  static Future<WebSocketChannel?> workerActivityStream({
    required UserProvider userprovider,
  }) async {
    try {
      final accessToken = userprovider.accesstoken;

      if (accessToken == null || accessToken.isEmpty) {
        return null;
      }

      final channel = WebSocketChannel.connect(
        Uri.parse('${AppConfig.webSocketBaseUrl}/worker/activity'),
      );

      await channel.ready;

      channel.sink.add(accessToken);

      activityChannel = channel;

      return channel;
    } catch (error) {
      return null;
    }
  }

  static Future<Map<String, dynamic>> acceptpickup({
    required String pickupid,
    required UserProvider userprovider,
  }) async {
    final data = await _apiRequest(
      method: 'POST',
      path: '/worker/pickup/accept',
      userprovider: userprovider,
      body: {'pickup_id': pickupid},
    );

    if (data['status'] != true) {
      return {
        'status': false,
        'code': data['code'] ?? 'API_ERROR',
        'message': data['message'] ?? 'Failed to accept pickup.',
      };
    }

    return data;
  }

  static Future<Map<String, dynamic>> acceptedpickupdata({
    required UserProvider userprovider,
  }) async {
    final result = await _apiRequest(
      method: 'GET',
      path: '/worker/pickup/accepted/data',
      userprovider: userprovider,
    );

    if (result['status'] != true) {
      return {
        'status': false,
        'message': result['message'] ?? 'Unable to fetch accepted pickups.',
        'code': result['code'] ?? 'API_ERROR',
      };
    }

    return result;
  }

  static Future<Map<String, dynamic>> confirmCollection({
    required String pickupid,
    required String code,
    required UserProvider userprovider,
  }) async {
    final data = await _apiRequest(
      method: 'POST',
      path: '/worker/pickup/confirm-collection',
      userprovider: userprovider,
      body: {'pickup_id': pickupid, 'code': code},
    );

    if (data['status'] != true) {
      return {
        'status': false,
        'code': data['code'] ?? data['detail'] ?? 'API_ERROR',
        'message':
            data['message'] ??
            data['detail'] ??
            'Failed to confirm collection.',
        if (data['http_status'] != null) 'http_status': data['http_status'],
      };
    }

    return data;
  }

  static Future<Map<String, dynamic>> getUnreadNotifications({
    required UserProvider userprovider,
  }) async {
    return _apiRequest(
      method: 'POST',
      path: '/worker/notifications/unread',
      userprovider: userprovider,
    );
  }

  static Future<Map<String, dynamic>> getReadNotifications({
    required UserProvider userprovider,
  }) async {
    return _apiRequest(
      method: 'GET',
      path: '/worker/notifications/read',
      userprovider: userprovider,
    );
  }

  static Future<Map<String, dynamic>> markNotificationAsRead({
    required UserProvider userprovider,
    required String notificationId,
  }) async {
    return _apiRequest(
      method: 'POST',
      path: '/worker/notifications/mark-read',
      userprovider: userprovider,
      queryParameters: {'notification_id': notificationId},
    );
  }

  static Future<Map<String, dynamic>> logCoordinates({
    required UserProvider userprovider,
    required Position coordinates,
  }) async {
    return await _apiRequest(
      method: 'POST',
      path: '/worker/log-coordinates',
      userprovider: userprovider,
      body: {
        'latitude': coordinates.latitude,
        'longitude': coordinates.longitude,
      },
    );
  }

  static Future<void> disconnect({required UserProvider userprovider}) async {
    await unregisterDevice(userprovider: userprovider);

    pickupChannel?.sink.add('logout');
    activityChannel?.sink.add('logout');

    pickupChannel?.sink.close();
    activityChannel?.sink.close();

    pickupChannel = null;
    activityChannel = null;
  }
}
