import 'dart:convert';

// App Configurations :
import 'package:public_health/config/app_config.dart';

// HTTP
import 'package:http/http.dart' as http;

// WebSocket
import 'package:web_socket_channel/web_socket_channel.dart';

// Providers
import 'package:public_health/Providers/User/user.dart';
import 'package:public_health/Providers/Household/requestpickup.dart';

class ApiService {
  static WebSocketChannel? pickupStatusChannel;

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
              : (data['detail'] ?? 'Request failed.'),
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

  static Future<Map<String, dynamic>> create({
    required String username,
    required String phoneno,
    required String password,
    required UserProvider userprovider,
  }) async {
    final endpoint = '${AppConfig.httpBaseUrl}/household/create';

    final response = await http.post(
      Uri.parse(endpoint),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'phoneno': phoneno,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      await userprovider.setPref(userid: data['user_id']);

      await userprovider.setTokens(
        accesstoken: data['access_token'] as String,
        refreshtoken: data['refresh_token'] as String,
      );

      await registerDevice(userprovider: userprovider);
    }

    return {
      'status': response.statusCode >= 200 && response.statusCode < 300,
      'code': data['detail'],
    };
  }

  static Future<Map<String, dynamic>> login({
    required String phoneno,
    required String password,
    required UserProvider userprovider,
  }) async {
    final endpoint = '${AppConfig.httpBaseUrl}/household/login';

    try {
      final response = await http.post(
        Uri.parse(endpoint),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'phoneno': phoneno, 'password': password}),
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
      path: '/household/notifications/register-device',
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
      path: '/household/notifications/unregister-device',
      userprovider: userprovider,
      queryParameters: {'device_id': deviceId},
    );
  }

  static Future<Map<String, dynamic>> getacesstoken({
    required String refreshtoken,
  }) async {
    final response = await http.post(
      Uri.parse('${AppConfig.httpBaseUrl}/household/refresh'),
      headers: {'Authorization': 'Bearer $refreshtoken'},
    );

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getdata({
    required UserProvider userprovider,
    required PickupRequestProvider pickuprequestprovider,
  }) async {
    final result = await _apiRequest(
      method: 'GET',
      path: '/household/data',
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
      workerid: null,
      username: userData['user_name'] as String,
      phoneno: userData['phoneno'] as String,
      role: userData['role'] as String,
    );

    pickuprequestprovider.pickupStatus =
        (userData['pickup_status'] as String?) ?? 'idle';

    if (pickuprequestprovider.pickupStatus != 'idle') {
      ApiService.getpickupdata(
        userprovider: userprovider,
        pickuprequestprovider: pickuprequestprovider,
      );
    }

    return result;
  }

  static Future<Map<String, dynamic>> getPoints({
    required UserProvider userprovider,
  }) async {
    final result = await _apiRequest(
      method: 'GET',
      path: '/household/points',
      userprovider: userprovider,
    );

    if (result['status'] != true) {
      return {
        'status': false,
        'message': result['message'] ?? 'Unable to fetch points.',
        'code': 'API_ERROR',
      };
    }

    return result;
  }

  static Future<Map<String, dynamic>> getpickupdata({
    required UserProvider userprovider,
    required PickupRequestProvider pickuprequestprovider,
  }) async {
    final requestData = await _apiRequest(
      method: 'GET',
      path: '/household/pickup/data',
      userprovider: userprovider,
    );

    if (requestData['status'] != true) {
      return {
        'status': false,
        'code': requestData['code'] ?? 'PICKUP_DATA_ERROR',
        'message': requestData['message'] ?? 'Failed to fetch pickup data.',
      };
    }

    final pickupStatus = requestData['pickup_status'] as String?;

    pickuprequestprovider.pickupStatus = pickupStatus ?? 'idle';

    final pickup = requestData['pickup_data'];

    if (pickup == null) {
      return requestData;
    }

    final actualPickupData = pickup.containsKey('pickup_data')
        ? pickup['pickup_data'] as Map<String, dynamic>
        : pickup as Map<String, dynamic>;

    final coordinate = actualPickupData['coordinates'] as Map<String, dynamic>;

    pickuprequestprovider.pickupid = requestData['pickup_id'] as String?;

    pickuprequestprovider.coordinates = (
      latitude: (coordinate['latitude'] as num).toDouble(),
      longitude: (coordinate['longitude'] as num).toDouble(),
    );

    pickuprequestprovider.time = actualPickupData['time'];

    pickuprequestprovider.qna = List<int>.from(actualPickupData['qna'] ?? []);

    return requestData;
  }

  static Future<Map<String, dynamic>> requestpickup({
    required UserProvider userprovider,
    required PickupRequestProvider pickupRequestProvider,
    required String time,
    required ({double latitude, double longitude}) coordinates,
    required List<int> qna,
  }) async {
    final data = await _apiRequest(
      method: 'POST',
      path: '/household/pickup/request',
      userprovider: userprovider,
      body: {
        'time': time,
        'coordinate': {
          'latitude': coordinates.latitude,
          'longitude': coordinates.longitude,
        },
        'qna': qna,
      },
    );

    if (data['status'] != true) {
      return data;
    }

    pickupRequestProvider.pickupid = data['pickup_id'] as String?;

    pickupstatusstream(
      userprovider: userprovider,
      pickuprequestprovider: pickupRequestProvider,
    );

    return data;
  }

  static Future<void> pickupstatusstream({
    required UserProvider userprovider,
    required PickupRequestProvider pickuprequestprovider,
  }) async {
    final pickupId = pickuprequestprovider.pickupid;
    final accessToken = userprovider.accesstoken;

    if (pickupId == null || pickupId.isEmpty) {
      return;
    }

    if (accessToken == null || accessToken.isEmpty) {
      return;
    }

    final endpoint =
        '${AppConfig.webSocketBaseUrl}/household/pickup/status/$pickupId';

    try {
      final channel = WebSocketChannel.connect(Uri.parse(endpoint));

      pickupStatusChannel = channel;

      await channel.ready;

      channel.sink.add(accessToken);

      channel.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message.toString());

            if (data is! Map<String, dynamic>) {
              return;
            }

            if (data['status'] != true) {
              return;
            }

            final pickupData = data['pickup_data'];

            if (pickupData is! Map<String, dynamic>) {
              return;
            }

            final status = pickupData['status'];

            if (status is String) {
              pickuprequestprovider.setPickupStatus(status);
            }
          } catch (error) {}
        },
        onError: (error) {},
        onDone: () {},
        cancelOnError: false,
      );
    } catch (error) {}
  }

  static Future<Map<String, dynamic>> registerCode({
    required UserProvider userprovider,
    required PickupRequestProvider pickupRequestProvider,
    required String code,
  }) async {
    final data = await _apiRequest(
      method: 'POST',
      path: '/household/pickup/registercode',
      userprovider: userprovider,
      body: {'pickup_id': pickupRequestProvider.pickupid, 'code': code},
    );

    if (data['status'] != true) {
      return data;
    }

    pickupstatusstream(
      userprovider: userprovider,
      pickuprequestprovider: pickupRequestProvider,
    );

    return data;
  }

  static Future<Map<String, dynamic>> getUnreadNotifications({
    required UserProvider userprovider,
  }) async {
    return _apiRequest(
      method: 'POST',
      path: '/household/notifications/unread',
      userprovider: userprovider,
    );
  }

  static Future<Map<String, dynamic>> getReadNotifications({
    required UserProvider userprovider,
  }) async {
    return _apiRequest(
      method: 'GET',
      path: '/household/notifications/read',
      userprovider: userprovider,
    );
  }

  static Future<Map<String, dynamic>> markNotificationAsRead({
    required UserProvider userprovider,
    required String notificationId,
  }) async {
    return _apiRequest(
      method: 'POST',
      path: '/household/notifications/mark-read',
      userprovider: userprovider,
      queryParameters: {'notification_id': notificationId},
    );
  }

  static Future<void> disconnect({required UserProvider userprovider}) async {
    await unregisterDevice(userprovider: userprovider);
    pickupStatusChannel?.sink.add('logout');
    pickupStatusChannel?.sink.close();
    pickupStatusChannel = null;
  }
}
