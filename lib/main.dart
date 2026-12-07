import 'dart:io';
import 'package:flutter/material.dart';
import '../../../app/app.dart';
import '../../../common/common.dart';
import 'common/app_notification.dart';
import 'package:firebase_core/firebase_core.dart';
import 'di/locator.dart' as di;
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isIOS) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.ios,
    );
  } else {
    await Firebase.initializeApp();
  }

  await di.init();
  await initMessaging();

  runApp(MyApp());
}