import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'api.dart';
import 'app_config.dart';
import 'app_version.dart';
import 'menu_screen.dart';

void main() {
  final api = MinaApi();
  // Errors nobody caught: report them to the server, which logs them with the app's version.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    api.reportError(details.exceptionAsString());
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    api.reportError('$error');
    return false; // let Flutter print it as well
  };
  runApp(MinaCoffeeApp(api: api));
}

class MinaCoffeeApp extends StatefulWidget {
  const MinaCoffeeApp({super.key, required this.api});

  final MinaApi api;

  @override
  State<MinaCoffeeApp> createState() => _MinaCoffeeAppState();
}

class _MinaCoffeeAppState extends State<MinaCoffeeApp> {
  // An old server has no appConfig: the app then starts with the defaults.
  late final Future<AppConfig> _config = widget.api.appConfig().catchError(
    (Object _) => AppConfig.defaults,
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mina Coffee',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF6B3E26)),
      home: FutureBuilder(
        future: _config,
        builder: (context, snapshot) {
          final config = snapshot.data;
          if (config == null) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (isOlder(appVersion, config.minimumVersion)) {
            return UpdateScreen(minimumVersion: config.minimumVersion);
          }
          return MenuScreen(api: widget.api, config: config);
        },
      ),
    );
  }
}

/// Shown instead of the menu when the server no longer supports this version.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key, required this.minimumVersion});

  final String minimumVersion;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Please update Mina Coffee.\n\n'
            'This is version $appVersion; ordering needs $minimumVersion or newer.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
