// Archivo: lib/local_storage.dart

import 'package:shared_preferences/shared_preferences.dart';

// La clase maneja la persistencia de datos (trial y suscripción) en el dispositivo.
class LocalStorage {
  static const String _subscribedKey = 'gps_wakeup_is_subscribed';
  static const String _trialStartKey = 'gps_wakeup_trial_start_date';
  
  static late SharedPreferences _prefs; 

  /// Inicializa la librería de almacenamiento antes de correr la app.
  static Future<void> init() async {
    // CRÍTICO: Inicializa el plugin shared_preferences real.
    _prefs = await SharedPreferences.getInstance();
  }

  /// Devuelve true si el usuario está suscrito O aún en el período de prueba.
  static Future<bool> checkSubscription() async {
    // 1. Comprobar suscripción real
    if (_prefs.getBool(_subscribedKey) ?? false) {
      return true; 
    }

    // 2. Gestión del periodo de prueba (Guardar fecha de inicio si no existe)
    int? trialStartDate = _prefs.getInt(_trialStartKey);
    if (trialStartDate == null) {
      // Si es la primera vez, guarda el tiempo actual como inicio de la prueba.
      trialStartDate = DateTime.now().millisecondsSinceEpoch;
      await _prefs.setInt(_trialStartKey, trialStartDate);
    }

    // 3. Chequear expiración (7 días)
    const sevenDaysMs = 7 * 24 * 60 * 60 * 1000;
    if (DateTime.now().millisecondsSinceEpoch - trialStartDate > sevenDaysMs) {
      return false; // Prueba expirada (Devuelve false)
    }
    
    return true; // Aún en periodo de prueba (Devuelve true)
  }

  /// Simulación de la compra (debe ser reemplazado por IAP real)
  static Future<void> subscribe() async {
    // Registra la suscripción como 'true' persistentemente.
    await _prefs.setBool(_subscribedKey, true);
  }

  /// Getter simple para el estado de suscripción.
  static bool get isSubscribed => _prefs.getBool(_subscribedKey) ?? false;
}