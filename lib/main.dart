import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/session/app_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final session = AppSession();
  await session.initializeSession();

  runApp(
    ChangeNotifierProvider<AppSession>.value(
      value: session,
      child: const InstaPayApp(),
    ),
  );
}