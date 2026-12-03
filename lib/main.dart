import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/config/firebase_config.dart';
import 'core/provider/theme_provider.dart';
import 'features/admins/data/datasources/firebase_admin_datasource.dart';
import 'features/admins/data/repositories/firebase_admin_repository.dart';
import 'features/admins/domain/repositories/admin_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await FirebaseConfig.initialize();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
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
