import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'features/account/about_screen.dart';
import 'features/account/auth_notifier.dart';
import 'features/account/login_screen.dart';
import 'features/account/settings_notifier.dart';
import 'features/bookings/booking_form_args.dart';
import 'features/bookings/booking_form_screen.dart';
import 'features/movies/movie_detail_screen.dart';
import 'home_screen.dart';

/// The one MaterialApp: theme and routes. Repositories and notifiers are
/// provided above it in main.dart.
class AfishaApp extends StatelessWidget {
  const AfishaApp({super.key});

  /// Without a token every route leads to login (R28). On the web the
  /// browser's URL picks the first route, so the check lives here and not
  /// only in initialRoute.
  Route<Object?> _route(BuildContext context, RouteSettings settings) {
    final signedIn = context.read<AuthNotifier>().signedIn;
    final Widget page = switch ((signedIn, settings.name, settings.arguments)) {
      (false, _, _) || (_, Routes.login, _) => const LoginScreen(),
      (_, Routes.movieDetail, final String id) => MovieDetailScreen(
        movieId: id,
      ),
      (_, Routes.bookingForm, final BookingFormArgs args) => BookingFormScreen(
        args: args,
      ),
      (_, Routes.about, _) => const AboutScreen(),
      _ => const HomeScreen(),
    };
    return MaterialPageRoute<Object?>(settings: settings, builder: (_) => page);
  }

  @override
  Widget build(BuildContext context) {
    // select: the app rebuilds on a theme change only (R18).
    final themeMode = context.select<SettingsNotifier, ThemeMode>(
      (s) => s.themeMode,
    );
    return MaterialApp(
      title: 'Киноафиша',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        brightness: Brightness.dark,
      ),
      initialRoute: Routes.home,
      onGenerateRoute: (settings) => _route(context, settings),
    );
  }
}
