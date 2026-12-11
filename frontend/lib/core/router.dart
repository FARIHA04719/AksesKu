import 'package:flutter/material.dart';

import '../data/models.dart';
import '../screens/admin/admin_reports_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/onboarding_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/place/add_facility_screen.dart';
import '../screens/place/add_place_screen.dart';
import '../screens/place/place_detail_screen.dart';
import '../screens/place/report_screen.dart';
import '../screens/shell.dart';

/// Nama rute aplikasi. Pakai: Navigator.pushNamed(context, AppRoutes.login).
class AppRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const shell = '/home'; // argumen: bool admin
  static const place = '/place'; // argumen: Place
  static const addFacility = '/place/add-facility'; // argumen: Place
  static const addPlace = '/place/add'; // tanpa argumen
  static const report = '/place/report'; // argumen: ReportArgs
  static const adminReport = '/admin/report'; // argumen: ReportItem
}

class ReportArgs {
  final Place place;
  final Facility facility;
  const ReportArgs(this.place, this.facility);
}

class AppRouter {
  static Route<dynamic> onGenerate(RouteSettings s) {
    Widget page;
    switch (s.name) {
      case AppRoutes.splash:
        page = const SplashScreen();
        break;
      case AppRoutes.onboarding:
        page = const OnboardingScreen();
        break;
      case AppRoutes.login:
        page = const LoginScreen();
        break;
      case AppRoutes.shell:
        page = Shell(admin: s.arguments == true);
        break;
      case AppRoutes.place:
        page = PlaceDetailScreen(place: s.arguments as Place);
        break;
      case AppRoutes.addFacility:
        page = AddFacilityScreen(place: s.arguments as Place);
        break;
      case AppRoutes.addPlace:
        page = const AddPlaceScreen();
        break;
      case AppRoutes.report:
        final a = s.arguments as ReportArgs;
        page = ReportScreen(place: a.place, facility: a.facility);
        break;
      case AppRoutes.adminReport:
        page = AdminReportDetail(report: s.arguments as ReportItem);
        break;
      default:
        page = const SplashScreen();
    }
    return MaterialPageRoute<dynamic>(settings: s, builder: (_) => page);
  }
}
