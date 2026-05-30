import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/trip_provider.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/trip_details/trip_details_screen.dart';
import 'screens/expense/add_expense_screen.dart';
import 'screens/analytics/analytics_screen.dart';
import 'screens/settlements/settlements_screen.dart';
import 'screens/activity/activity_feed_screen.dart';
import 'screens/chat/group_chat_screen.dart';
import 'screens/plan/trip_plan_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await Hive.initFlutter();
  runApp(const TripNestApp());
}

class TripNestApp extends StatelessWidget {
  const TripNestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TripAuthProvider()),
        ChangeNotifierProvider(create: (_) => TripProvider()..init()),
      ],
      child: Consumer2<TripAuthProvider, TripProvider>(
        builder: (context, auth, trips, _) {
          return MaterialApp(
            title: 'TripNest',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: trips.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: auth.isLoggedIn ? const AppMainContainer() : const AuthScreen(),
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/home':
                  return MaterialPageRoute(
                    builder: (_) => const AppMainContainer(),
                  );
                case '/trip-details':
                  final tripId = settings.arguments as String;
                  return MaterialPageRoute(
                    builder: (_) => TripDetailsScreen(tripId: tripId),
                  );
                case '/add-expense':
                  final tripId = settings.arguments as String;
                  return MaterialPageRoute(
                    builder: (_) => AddExpenseScreen(tripId: tripId),
                  );
                case '/analytics':
                  final tripId = settings.arguments as String;
                  return MaterialPageRoute(
                    builder: (_) => AnalyticsScreen(tripId: tripId),
                  );
                case '/settlements':
                  final tripId = settings.arguments as String;
                  return MaterialPageRoute(
                    builder: (_) => SettlementsScreen(tripId: tripId),
                  );
                case '/activity':
                  final tripId = settings.arguments as String? ?? '';
                  return MaterialPageRoute(
                    builder: (_) => ActivityFeedScreen(tripId: tripId),
                  );
                case '/chat':
                  final tripId = settings.arguments as String? ?? '';
                  return MaterialPageRoute(
                    builder: (_) => GroupChatScreen(tripId: tripId),
                  );
                case '/plan':
                  final tripId = settings.arguments as String;
                  return MaterialPageRoute(
                    builder: (_) => TripPlanScreen(tripId: tripId),
                  );
                default:
                  return MaterialPageRoute(
                    builder: (_) => const AppMainContainer(),
                  );
              }
            },
          );
        },
      ),
    );
  }
}
