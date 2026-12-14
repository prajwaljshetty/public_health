import 'package:flutter/cupertino.dart';

import 'dart:async';
import 'dart:convert';

// Theme :
import 'package:public_health/Theme/theme.dart';

// Assets :
import 'package:public_health/assetmaper.dart';

// Language :
import 'package:public_health/l10n/app_localizations.dart';
import 'package:public_health/Language/language_switcher.dart';

// Pickup Card :
import 'package:public_health/App/Workers/Pickup/pickupcard.dart';

// API
import 'package:public_health/Services/API/Workers/api_service.dart';

// Profile :
import 'package:public_health/App/Workers/Profile/profile.dart';

// Notification Page ;
import 'package:public_health/App/Workers/Notifications/notification.dart';

// Map :
import 'package:public_health/App/Workers/Map/map.dart';

// Accepted pickups :
import 'package:public_health/App/Workers/Pickup/acceptedpickups.dart';

// Geolocator :
import 'package:geolocator/geolocator.dart';

// Provider :
import 'package:provider/provider.dart';
import 'package:public_health/Providers/User/user.dart';
import 'package:public_health/Providers/Navigation/location.dart';

// Logger :
import 'package:public_health/Services/Logger/logger.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Stream? _pickupStream;
  StreamSubscription? _activitySubscription;

  @override
  void initState() {
    super.initState();
    _connectPickups();
  }

  Future<void> _connectPickups() async {
    final userProvider = context.read<UserProvider>();
    final locationProvider = context.read<LocationProvider>();

    final channel = await ApiService.pickupsStream(userprovider: userProvider);

    if (!mounted) {
      channel?.sink.close();
      return;
    }

    if (channel == null) {
      setState(() {
        _pickupStream = null;
      });
    } else {
      setState(() {
        _pickupStream = channel.stream;
      });
    }

    await locationProvider.startStreaming();

    if (!mounted) return;

    await _connectWorkerActivity();
  }

  Future<void> _connectWorkerActivity() async {
    final userProvider = context.read<UserProvider>();
    final locationProvider = context.read<LocationProvider>();

    final channel = await ApiService.workerActivityStream(
      userprovider: userProvider,
    );

    if (!mounted || channel == null) return;

    _activitySubscription = channel.stream.listen((event) {
      final data = jsonDecode(event as String);

      if (data['event'] == 'activity_changed') {
        final int interval = data['interval_seconds'];

        Logger.instance.start(
          interval: Duration(seconds: interval),
          callback: () async {
            final position = locationProvider.position;

            if (position == null) return;

            await ApiService.logCoordinates(
              userprovider: userProvider,
              coordinates: position,
            );
          },
        );
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final userid = Provider.of<UserProvider>(context).userid;

    final locationProvider = context.watch<LocationProvider>();
    final position = locationProvider.position;

    if (userid == null) {
      return const Center(child: CupertinoActivityIndicator());
    }

    return AppScaffold(
      showBack: false,

      trailing: [
        LanguageSwitcher(),
        const Spacer(),
        AppIcon(
          icon: CupertinoIcons.cube_box,
          onClick: () {
            Navigator.push(
              context,
              CupertinoPageRoute(builder: (_) => AcceptedPickupsPage()),
            );
          },
        ),
        SizedBox(width: 10),
        AppIcon(
          icon: CupertinoIcons.bell,
          onClick: () {
            Navigator.of(context)
                .push(CupertinoPageRoute(builder: (_) => NotificationsPage()));
          },
        ),
        SizedBox(width: 10),
        AppIcon(
          icon: CupertinoIcons.person,
          onClick: () {
            Navigator.push(
              context,
              CupertinoPageRoute(builder: (_) => ProfilePage()),
            );
          },
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 60),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
            alignment: Alignment.bottomLeft,
            decoration: BoxDecoration(
              color: AppColors.yellow,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 160,
                  height: 160,
                  child: Image.asset(AssetMapper.running, fit: BoxFit.contain),
                ),
                Text(
                  l10n.workerHeroTitle,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    height: 1.2,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.workerHeroSubtitle,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          Text(l10n.availablePickups, style: AppText.label),

          const SizedBox(height: 0),

          ClipRRect(
            borderRadius: BorderRadius.circular(24),

            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: MediaQuery.sizeOf(context).height * 0.4,
                  decoration: BoxDecoration(
                    color: AppColors.backgroundwhite,
                    borderRadius: BorderRadius.circular(24),
                  ),

                  child: SingleChildScrollView(
                    child: StreamBuilder(
                      stream: _pickupStream,

                      builder: (context, snapshot) {
                        if (_pickupStream == null) {
                          return const SizedBox(
                            height: 200,
                            child: Center(
                              child: Text('Unable to connect to pickups.'),
                            ),
                          );
                        }

                        if (snapshot.hasError) {
                          return const SizedBox(
                            height: 200,
                            child: Center(
                              child: Text('Unable to load pickups.'),
                            ),
                          );
                        }

                        if (!snapshot.hasData) {
                          return const SizedBox(
                            height: 200,
                            child: Center(child: CupertinoActivityIndicator()),
                          );
                        }

                        // Decode the incoming pickup data
                        final dynamic decoded;

                        try {
                          decoded = jsonDecode(snapshot.data as String);
                        } on FormatException {
                          return const SizedBox(
                            height: 200,
                            child: Center(
                              child: Text('Invalid pickup data received.'),
                            ),
                          );
                        }

                        if (decoded is! List) {
                          return const SizedBox(
                            height: 200,
                            child: Center(
                              child: Text('Invalid pickup data received.'),
                            ),
                          );
                        }

                        final pickups = decoded;

                        if (pickups.isEmpty) {
                          return SizedBox(
                            height: 300,
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(width: 1),
                                    ),
                                    child: const Icon(
                                      CupertinoIcons.tray,
                                      size: 30,
                                      color: AppColors.accent,
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  Text(
                                    l10n.noAvailablePickups,
                                    textAlign: TextAlign.center,
                                    style: AppText.cardSubtitle.copyWith(
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        if (position == null) {
                          final message =
                              switch (locationProvider.locationError) {
                                'LOCATION_SERVICES_DISABLED' =>
                                  'Please enable location services.',
                                'LOCATION_PERMISSION_DENIED' => 'Allow location access to calculate pickup distances.',
                                'LOCATION_STREAM_ERROR' =>
                                  'Unable to retrieve your location.',
                                _ => 'Getting location...',
                              };

                          return Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 20, bottom: 14),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.backgroundwhite,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: AppColors.backgroundblack,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              message,
                              textAlign: TextAlign.center,
                              style: AppText.error,
                            ),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,

                          physics: const NeverScrollableScrollPhysics(),

                          itemCount: pickups.length + 1,

                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return const SizedBox(height: 20);
                            }

                            final pickup = pickups[index - 1];

                            final distance = Geolocator.distanceBetween(
                              position.latitude,
                              position.longitude,

                              (pickup['coordinates']['latitude'] as num)
                                  .toDouble(),

                              (pickup['coordinates']['longitude'] as num)
                                  .toDouble(),
                            );

                            return AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),

                              child: PickupCard(
                                key: ValueKey(pickup['pickupid']),
                                pickupId: pickup['pickupid'],
                                username: pickup['user_name'],
                                time: pickup['time'],
                                distance: distance,
                                qna: List<int>.from(pickup['qna']),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    CupertinoPageRoute(
                                      builder: (_) => MapPage(
                                        pickupId: pickup['pickupid'],
                                        username: pickup['user_name'],
                                        time: pickup['time'],
                                        distance: distance,
                                        qna: List<int>.from(pickup['qna']),
                                        latitude:
                                            (pickup['coordinates']['latitude']
                                                    as num)
                                                .toDouble(),
                                        longitude:
                                            (pickup['coordinates']['longitude']
                                                    as num)
                                                .toDouble(),
                                        mode: MapViewMode.discover,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),

                // Top fade
                Positioned(
                  top: -2,
                  left: 0,
                  right: 0,

                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.backgroundwhite,
                          AppColors.backgroundwhite.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom fade
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,

                  child: Container(
                    height: 20,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,

                        colors: [
                          AppColors.backgroundwhite,
                          AppColors.backgroundwhite.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
