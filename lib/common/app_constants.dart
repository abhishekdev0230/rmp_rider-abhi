import 'dart:io';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:restart_tagxi/db/app_database.dart';

import '../features/language/domain/models/language_listing_model.dart';

class AppConstants {
  static const String title = 'RpmGo rider';
  static const String baseUrl = 'https://cab.rpmgo.in/';
  static String firbaseApiKey = (Platform.isAndroid)
      ? "AIzaSyBbJVH0xQEcKF2yIJ8g2iuFD2fma2Fey5s"
      : "ios firebase api key";
  static String firebaseAppId = (Platform.isAndroid)
      ? "1:124510504390:android:bb5c65f68c220794fa9ec7"
      : "ios firebase app id";
  static String firebasemessagingSenderId =
      (Platform.isAndroid) ? "124510504390" : "ios firebase sender id";
  static String firebaseProjectId =
      (Platform.isAndroid) ? "rpmgonew" : "ios firebase project id";

  static String mapKey = (Platform.isAndroid)
      ? 'AIzaSyDV_7fY3Vr6eETT6sgME30qmbH4CcsqqN0'
      : 'ios map key';

  static const String stripPublishKey = '';

  static List<LocaleLanguageList> languageList = [
    LocaleLanguageList(name: 'English', lang: 'en'),
    LocaleLanguageList(name: 'Hindi', lang: 'hi'),
    LocaleLanguageList(name: 'Bengali', lang: 'bn'),
    LocaleLanguageList(name: 'Marathi', lang: 'mr'),
    LocaleLanguageList(name: 'Telugu', lang: 'te'),
    LocaleLanguageList(name: 'Tamil', lang: 'ta'),
    LocaleLanguageList(name: 'Gujarati', lang: 'gu'),
    LocaleLanguageList(name: 'Kannada', lang: 'kn'),
    LocaleLanguageList(name: 'Malayalam', lang: 'ml'),
    LocaleLanguageList(name: 'Punjabi', lang: 'pa'),
  ];

  static String packageName = 'com.rpmgo.rider';
  static String signKey = '';
  static LatLng currentLocations = const LatLng(0, 0);
}

AppDatabase db = AppDatabase();
bool isAppMapChange = false;
