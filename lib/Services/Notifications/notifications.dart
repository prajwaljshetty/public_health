import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';

// Firebase Messaging
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:public_health/firebase_options.dart';

// Provider
import 'package:public_health/Providers/User/user.dart';

// API
import 'package:public_health/Services/API/Household/api_service.dart'
    as household;
import 'package:public_health/Services/API/Workers/api_service.dart' as worker;

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'project_health_notifications',
    'Project Health Notifications',
    description: 'Notifications from Project Health',
    importance: Importance.high,
  );

  static bool _initialized = false;
  static bool _listenersInitialized = false;

  static StreamSubscription<String>? _tokenRefreshSubscription;

  static Future<void> initialize(UserProvider userProvider) async {
    if (_initialized) return;

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotifications.initialize(settings: settings);

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    if (!_listenersInitialized) {
      FirebaseMessaging.onMessage.listen(_showNotification);

      FirebaseMessaging.onMessageOpenedApp.listen((message) {});

      await _messaging.getInitialMessage();

      _listenersInitialized = true;
    }

    // Wait for APNS token on iOS
    if (Platform.isIOS) {
      String? apnsToken;

      for (int attempt = 1; attempt <= 10; attempt++) {
        apnsToken = await _messaging.getAPNSToken();

        if (apnsToken != null) break;

        await Future.delayed(const Duration(seconds: 1));
      }

      if (apnsToken == null) return;
    }

    final deviceId = await userProvider.getDeviceId();

    final platform = Platform.isIOS ? 'ios' : 'android';
    _tokenRefreshSubscription ??= _messaging.onTokenRefresh.listen((
      token,
    ) async {
      try {
        await userProvider.setDeviceConfig(
          fcmtoken: token,
          deviceid: deviceId,
          platform: platform,
        );

        await syncDeviceRegistration(userProvider);
      } catch (e) {
        debugPrint('FCM token refresh failed: $e');
      }
    });

    final fcmToken = await _messaging.getToken();

    if (fcmToken != null) {
      await userProvider.setDeviceConfig(
        fcmtoken: fcmToken,
        deviceid: deviceId,
        platform: platform,
      );

      await syncDeviceRegistration(userProvider);
    }

    _initialized = true;
  }

  static Future<void> syncDeviceRegistration(UserProvider userProvider) async {
    if (!userProvider.isLoggedIn) return;

    try {
      if (userProvider.role == 'household') {
        await household.ApiService.registerDevice(userprovider: userProvider);
      } else if (userProvider.role == 'worker') {
        await worker.ApiService.registerDevice(userprovider: userProvider);
      }
    } catch (e) {
      debugPrint('Device registration failed: $e');
    }
  }

  static Future<void> _showNotification(RemoteMessage message) async {
    final notification = message.notification;

    if (notification == null) return;

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }
}

enum NotificationType { reward, pickup, request, collect, system }

class NotificationLanguage {
  final String title;
  final String description;

  const NotificationLanguage({required this.title, required this.description});

  factory NotificationLanguage.fromMap(Map<dynamic, dynamic> data) {
    return NotificationLanguage(
      title: data['title']?.toString() ?? '',
      description: data['description']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {'title': title, 'description': description};
  }
}

class AppNotification {
  final String id;
  final int createdAt;
  final String section;
  final NotificationType type;
  final Map<String, NotificationLanguage> language;

  bool isRead;

  AppNotification({
    required this.id,
    required this.createdAt,
    required this.section,
    required this.type,
    required this.language,
    this.isRead = false,
  });

  factory AppNotification.fromMap(String id, Map<dynamic, dynamic> data) {
    final languageData = Map<String, dynamic>.from(data['language'] ?? {});

    return AppNotification(
      id: id,
      createdAt: (data['created_at'] as num?)?.toInt() ?? 0,
      section: data['section']?.toString() ?? '',
      type: NotificationType.values.firstWhere(
        (value) => value.name == data['type'],
        orElse: () => NotificationType.system,
      ),
      language: languageData.map(
        (key, value) => MapEntry(
          key,
          NotificationLanguage.fromMap(Map<dynamic, dynamic>.from(value)),
        ),
      ),
      isRead: data['is_read'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'created_at': createdAt,
      'section': section,
      'type': type.name,
      'language': language.map((key, value) => MapEntry(key, value.toMap())),
      'is_read': isRead,
    };
  }
}
