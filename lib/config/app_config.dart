class AppConfig {
  // Server
  static const String ip = '192.168.1.11';
  static const String httpBaseUrl = 'http://$ip:8000';
  static const String webSocketBaseUrl = 'ws://$ip:8000';

  // Mapbox
  static const String accessToken = 'YOUR_PUBLIC_PK_TOKEN';

  static const String mapboxDirectionBaseUrl =
      'https://api.mapbox.com/directions/v5/mapbox';
}
