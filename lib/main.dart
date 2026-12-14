import 'package:flutter/cupertino.dart';

// Language :
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:public_health/firebase_options.dart';
import 'package:public_health/l10n/app_localizations.dart';
import 'package:public_health/locale_controller.dart';

// Transition :
import 'package:public_health/Language/language_transition.dart';

// Bridge :
import 'package:public_health/bridge.dart';

// Providers :
import 'package:provider/provider.dart';
import 'package:public_health/Providers/User/user.dart';
import 'package:public_health/Providers/Household/requestpickup.dart';
import 'package:public_health/Providers/Navigation/location.dart';
import 'package:public_health/Providers/Navigation/navigation.dart';

// Notifications :
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:public_health/Services/Notifications/notifications.dart';

// Map :
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

// App Configurations :
import 'package:public_health/config/app_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await localeController.load();

  MapboxOptions.setAccessToken(AppConfig.accessToken);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => PickupRequestProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: Builder(
        builder: (context) {
          final userProvider = context.read<UserProvider>();

          WidgetsBinding.instance.addPostFrameCallback((_) {
            NotificationService.initialize(userProvider);
          });

          return const MyApp();
        },
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (context, _) => CupertinoApp(
        debugShowCheckedModeBanner: false,

        locale: localeController.locale,

        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],

        supportedLocales: AppLocalizations.supportedLocales,

        home: const Bridge(),

        builder: (context, child) {
          return LanguageTransition(child: child!);
        },
      ),
    );
  }
}
