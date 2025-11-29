import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:flutter_background_service_android/flutter_background_service_android.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:volume_controller/volume_controller.dart'; 
import 'native_alarm_controller.dart'; 

// ====================================================================
// 1. FUNCIONES DEL SERVICIO EN SEGUNDO PLANO (API MODERNA)
// ====================================================================

@pragma('vm:entry-point')
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeService();
  runApp(const MyApp());
}

Future<void> initializeService() async {
  final service = FlutterBackgroundService();
  await service.configure(
    androidConfiguration: AndroidConfiguration(
      onStart: onStart,
      autoStart: false,
      isForegroundMode: true,
    ),
    // CORRECCIÓN FINAL: IosConfiguration no tiene el parámetro onStart.
    iosConfiguration: IosConfiguration(
      autoStart: false,
    ),
  );
}

@pragma('vm:entry-point')
Future<bool> onStart(ServiceInstance service) async {
  // CORRECCIÓN FINAL: Se elimina DartPluginRegistrant.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();

  if (service is AndroidServiceInstance) {
    service.setAsForegroundService();
  }

  Timer.periodic(const Duration(seconds: 5), (timer) async {
    // Lógica de ejemplo
    final isMaxVolume = preferences.getBool('max_volume') ?? false;

    if (isMaxVolume) {
      NativeAlarmController().enableMaxVolume();
    } else {
      NativeAlarmController().restorePreviousVolume();
    }
  });

  return true;
}

// ====================================================================
// 2. WIDGETS DE LA INTERFAZ DE USUARIO 
// ====================================================================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GPS Wakeup App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isServiceRunning = false;

  @override
  void initState() {
    super.initState();
    _checkServiceStatus();
  }

  void _checkServiceStatus() async {
    _isServiceRunning = await FlutterBackgroundService().isRunning();
    setState(() {});
  }

  void _toggleService() async {
    final service = FlutterBackgroundService();
    if (_isServiceRunning) {
      // CORRECCIÓN FINAL: 'invoke' devuelve void y no usa await.
      service.invoke('stopService'); 
    } else {
      await service.startService();
    }
    _checkServiceStatus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS Wakeup App'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              _isServiceRunning
                  ? 'Servicio de Fondo: ACTIVO'
                  : 'Servicio de Fondo: INACTIVO',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _toggleService,
              child: Text(_isServiceRunning ? 'Detener Servicio' : 'Iniciar Servicio'),
            ),
          ],
        ),
      ),
    );
  }
}