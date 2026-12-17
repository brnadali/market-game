import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'controllers/game_controller.dart';
import 'core/theme/app_theme.dart';
import 'screens/menu_screen.dart';
import 'services/audio_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Oyun düzeni dikey ekran için tasarlandı.
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MarketGameApp());

  // Ses yüklemesi açılışı bekletmesin.
  AudioService.instance.init();
}

class MarketGameApp extends StatefulWidget {
  const MarketGameApp({super.key});

  @override
  State<MarketGameApp> createState() => _MarketGameAppState();
}

class _MarketGameAppState extends State<MarketGameApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Uygulama arka plana geçince müzik dursun.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    AudioService.instance.setAppInForeground(
      state == AppLifecycleState.resumed,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameController(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Market Game',
        theme: AppTheme.light,
        // Sistem yazı boyutu çok büyükse oyun düzeni bozulmasın.
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
              textScaler: mq.textScaler.clamp(
                minScaleFactor: 0.9,
                maxScaleFactor: 1.15,
              ),
            ),
            child: child!,
          );
        },
        home: const MenuScreen(),
      ),
    );
  }
}
