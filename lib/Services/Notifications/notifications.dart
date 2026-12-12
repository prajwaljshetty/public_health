import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:public_health/firebase_options.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  print('Background notification: ${message.messageId}');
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

  static Future<void> initialize() async {
    print('========== NOTIFICATION INITIALIZATION STARTED ==========');

    if (_initialized) {
      print('Notification service already initialized.');
      return;
    }

    // 1. Request permission.
    print('STEP 1: Requesting notification permission...');

    final permission = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    print('Permission: ${permission.authorizationStatus}');
    print('Platform: ${Platform.operatingSystem}');

    // 2. Initialize local notifications.
    print('STEP 2: Initializing local notifications...');

    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _localNotifications.initialize(settings: settings);

    print('Local notifications initialized.');

    // 3. Android notification channel.
    print('STEP 3: Configuring notification channel...');

    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    // 4. Register listeners.
    if (!_listenersInitialized) {
      print('STEP 4: Registering notification listeners...');

      FirebaseMessaging.onMessage.listen((message) {
        print('Foreground notification: ${message.messageId}');
        _showNotification(message);
      });

      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        print('Notification tapped: ${message.data}');
      });

      final initialMessage = await _messaging.getInitialMessage();

      if (initialMessage != null) {
        print('Initial message: ${initialMessage.data}');
      }

      _messaging.onTokenRefresh.listen((token) {
        print('FCM Token refreshed: $token');
      });

      _listenersInitialized = true;
    }

    // 5. APNs registration.
    if (Platform.isIOS) {
      print('STEP 5: Checking APNs token...');

      String? apnsToken;

      for (int attempt = 1; attempt <= 10; attempt++) {
        apnsToken = await _messaging.getAPNSToken();

        if (apnsToken != null) break;

        print('Waiting for APNs token: $attempt/10');

        await Future.delayed(const Duration(seconds: 1));
      }

      if (apnsToken == null) {
        print('ERROR: APNs token unavailable.');
        return;
      }

      print('APNs Token received: $apnsToken');
    }

    // 6. FCM registration.
    print('STEP 6: Requesting FCM token...');

    final fcmToken = await _messaging.getToken();

    print('FCM Token: $fcmToken');

    _initialized = true;

    print('========== NOTIFICATION INITIALIZATION COMPLETED ==========');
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
