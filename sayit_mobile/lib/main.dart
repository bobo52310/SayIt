import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: Configure Sentry DSN for production
  await SentryFlutter.init(
    (options) {
      options.dsn = const String.fromEnvironment('SENTRY_DSN');
      options.tracesSampleRate = 0.2;
      options.environment =
          const String.fromEnvironment('ENV', defaultValue: 'development');
    },
    appRunner: () => runApp(
      const ProviderScope(child: SayItApp()),
    ),
  );
}
