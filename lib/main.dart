import 'package:flutter/material.dart';
import '../../../app/app.dart';
import '../../../common/common.dart';
import 'common/app_notification.dart';
import 'package:firebase_core/firebase_core.dart';
import 'di/locator.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await di.init();
  await initMessaging();

  runApp(MyApp());
}
