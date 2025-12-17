import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tailored_app/bloc/auth_bloc.dart';
import 'package:tailored_app/data/ref.dart';
import 'package:tailored_app/screens/analytics.dart';
import 'package:tailored_app/screens/appointments.dart';
import 'package:tailored_app/screens/auth_screen.dart';
import 'package:tailored_app/screens/brows_catalog.dart';
import 'package:tailored_app/screens/catalog_bloc/catalog_bloc.dart';
import 'package:tailored_app/screens/dashboard_screen.dart';
import 'package:tailored_app/screens/home_screen.dart';
import 'package:tailored_app/screens/mangae_catalog.dart';
import 'package:tailored_app/screens/measurements_guide.dart';
import 'package:tailored_app/screens/onboarding_screen.dart';
import 'package:tailored_app/screens/order_bloc/order_bloc.dart';
import 'package:tailored_app/screens/splash_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tailored_app/screens/view_orders.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
      url: Myurl.db_url,
      anonKey: Myurl.db_key
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()),

        BlocProvider(create: (_) => CatalogBloc()
        ),
        BlocProvider(create: (_) => OrdersBloc())
      ],
      child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Flutter Demo',
          theme: ThemeData(
            fontFamily: "Roboto",
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          ),

          initialRoute: "/splash_screen",
          routes: {
            "/splash_screen": (_) => SplashScreen(),
            "/onboarding_screen": (_) => OnboardingScreen(),
            "/auth_screen": (_) => LoginScreen(),
            "/home_screen": (_) => HomeScreen(),
            "/dashboard_screen" : (_) => DashboardScreen(),
            '/catalog_management': (context) => const CatalogManagementScreen(),
            '/orders_overview': (context) => const OrdersOverviewScreen(),
            '/appointments': (context) => const AppointmentsScreen(),
            '/analytics': (context) => const AnalyticsScreen(),
            "/brows_catalog" : (context) => const BrowsCatalog(),
            "/measurement_guide" : (context) => MeasurementsGuide()
          }
      ),
    );
  }
}
