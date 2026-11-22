import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'repositories/app_repository.dart';
import 'repositories/auth_repository.dart';
import 'screens/auth_gate.dart';
import 'services/cloudinary_service.dart';
import 'state/auth_state.dart';
import 'state/browse_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const StartupTeamBuilderApp());
}

class StartupTeamBuilderApp extends StatelessWidget {
  const StartupTeamBuilderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthState(AuthRepository())),
        Provider(create: (_) => AppRepository()),
        Provider(create: (_) => CloudinaryService()),
        ChangeNotifierProvider(create: (_) => BrowseState()),
      ],
      child: MaterialApp(
        title: 'Startup Team Builder',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const AuthGate(),
      ),
    );
  }
}
