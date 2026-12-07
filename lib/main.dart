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
import 'features/admins/role_management/data/datasources/firebase_role_management_datasource.dart';
import 'features/admins/role_management/data/repositories/firebase_role_management_repository.dart';
import 'features/admins/role_management/domain/repositories/role_management_repository.dart';
import 'features/admins/user_management/data/datasources/firebase_user_management_datasource.dart';
import 'features/admins/user_management/data/repositories/firebase_user_management_repository.dart';
import 'features/admins/user_management/domain/repositories/user_management_repository.dart';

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
        Provider<UserManagementRepository>(
          create: (_) => FirebaseUserManagementRepository(
            FirebaseUserManagementDatasource(FirebaseFirestore.instance),
          ),
        ),
        Provider<RoleManagementRepository>(
          create: (_) => FirebaseRoleManagementRepository(
            FirebaseRoleManagementDatasource(FirebaseFirestore.instance),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}
