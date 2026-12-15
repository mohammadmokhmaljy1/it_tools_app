import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:it_tools_app/app/app.dart';
import 'package:it_tools_app/features/cart/presentation/providers/cart_controller.dart';
import 'package:it_tools_app/features/favorites/presentation/providers/favorites_controller.dart';

import 'core/auth/auth_status_provider.dart';
import 'core/network/dio_client.dart';

Future<void> main() async {
  // التأكد من تهيئة بيئة الفلاتر قبل تشغيل التطبيق
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة ذاكرة الهاتف المحلية لحفظ المفضلة وسلة الزائر
  final prefs = await SharedPreferences.getInstance();

  // تثبيت الاتجاه العمودي فقط للشاشات (Portrait Mode) لتلائم تصميم الموبايل
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    ProviderScope(
      overrides: [
        favoritesSharedPrefsProvider.overrideWithValue(prefs),
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionExpiredCallbackProvider.overrideWith(
          (ref) => ref.read(authStatusProvider).sessionExpired,
        ),
      ],
      child: const ITToolsApp(),
    ),
  );
}
