import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/firebase_config.dart';
import 'core/provider/current_user_role_provider.dart';
import 'core/provider/theme_provider.dart';
import 'features/admins/access_management/data/datasources/firebase_admin_datasource.dart';
import 'features/admins/access_management/data/repositories/firebase_admin_repository.dart';
import 'features/admins/access_management/domain/repositories/admin_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await FirebaseConfig.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => Firebase.apps.isEmpty
              ? CurrentUserRoleProvider.forTesting(roleId: 'player')
              : CurrentUserRoleProvider(
                  FirebaseFirestore.instance,
                  auth: FirebaseAuth.instance,
                ),
        ),
        Provider<AdminRepository>(
          create: (_) => FirebaseAdminRepository(
            FirebaseAdminDatasource(FirebaseFirestore.instance),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
