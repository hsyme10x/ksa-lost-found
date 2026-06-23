import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pingo/theme/colors.dart';
import 'package:pingo/screens/auth/auth_scaffold.dart';
import 'package:pingo/screens/main/main_scaffold.dart';
import 'package:pingo/generated/app_localizations.dart';
import 'package:pingo/services/api.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:pingo/firebase_options.dart';
import 'package:flutter/services.dart';

Future<void> setupFcmToken() async {
  // print('FCM 설정 시작...');
  
  try {
    FirebaseMessaging messaging = FirebaseMessaging.instance;
    NotificationSettings settings = await messaging.requestPermission(
      alert: true, badge: true, sound: true,
    );

    // print('권한 상태: ${settings.authorizationStatus}');

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      String? token = await messaging.getToken();
      // print('획득한 토큰: $token');
      
      if (token != null) {
        await updateFcmToken(token);
      }
    }
  } catch (e) {
    // print('FCM 에러 발생: $e');
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static void setLocale(BuildContext context, Locale newLocale) {
    MyAppState? state = context.findAncestorStateOfType<MyAppState>();
    state?.changeLocale(newLocale);
  }

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  Locale? _locale;
  ThemeMode themeMode = ThemeMode.system;
  final _storage = const FlutterSecureStorage();

  Future<void> _initializeAppSettings() async {
    await _loadLocalSettings();
    String? token = await _storage.read(key: 'jwt_token');
    if (token != null) {
      await _syncSettingsWithServer();
    }
  }

  Future<void> _loadLocalSettings() async {
    String? lang = await _storage.read(key: 'user_lang');
    String? theme = await _storage.read(key: 'user_theme');

    setState(() {
      if (lang != null) _locale = Locale(lang);
      if (theme != null) {
        themeMode = theme == 'dark' ? ThemeMode.dark : 
                     theme == 'light' ? ThemeMode.light : ThemeMode.system;
      }
    });
  }

  Future<void> _syncSettingsWithServer() async {
    try {
      final response = await fetchData(method: 'GET', path: '/user/settings');
      if (response['success'] == true) {
        final data = response['data'];
        
        String? dbLang = data['language'];
        String? dbTheme = data['theme'];

        setState(() {
          if (dbLang != null) _locale = Locale(dbLang);
          if (dbTheme != null) {
            themeMode =
              dbTheme == 'dark' ? ThemeMode.dark : 
              dbTheme == 'light' ? ThemeMode.light : ThemeMode.system;
          }
        });

        if (dbLang != null) await _storage.write(key: 'user_lang', value: dbLang);
        if (dbTheme != null) await _storage.write(key: 'user_theme', value: dbTheme);
      }
    } catch (e) {
      debugPrint('설정 동기화 실패: $e');
    }
  }

  void changeTheme(ThemeMode mode) async {
    setState(() => themeMode = mode);
    String modeString =
      mode == ThemeMode.dark ? 'dark' : 
      mode == ThemeMode.light ? 'light' : 'system';
    await _storage.write(key: 'user_theme', value: modeString);
    fetchData(method: 'POST', path: '/user/settings', body: {'theme': modeString});
  }

  void changeLocale(Locale locale) async {
    setState(() => _locale = locale);
    await _storage.write(key: 'user_lang', value: locale.languageCode);
    fetchData(method: 'POST', path: '/user/settings', body: {'language': locale.languageCode});
  }

  Future<bool> _checkLoginStatus() async {
    const storage = FlutterSecureStorage();
    String? token = await storage.read(key: 'jwt_token');
    return token != null;
  }

  late Future<bool> _loginStatusFuture;

  @override
  void initState() {
    super.initState();
    _loadLocalSettings();
    _loginStatusFuture = _checkLoginStatus();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      // TODO: 스낵바 등으로 사용자에게 알림 표시
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pingo',

      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.light.bgMain,
        extensions: const [AppColors.light],
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.dark.bgMain,
        extensions: const [AppColors.dark],
      ),

      themeMode: themeMode,
      locale: _locale,

      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,

      home: FutureBuilder<bool>(
        future: _loginStatusFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          
          if (snapshot.data == true) {
            setupFcmToken(); 
            return const MainScreen();
          }
          
          return const AuthScreen();
        },
      ),
      routes: {
        '/auth': (context) => const AuthScreen(),
        '/home': (context) => const MainScreen(),
      },
    );
  }
}

extension LocalizedContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}
