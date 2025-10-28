import 'package:shared_preferences/shared_preferences.dart';

class SecurityService {
  static const int maxAttempts = 3;
  static const int lockoutDurationMinutes = 15;
  
  // Obtener número de intentos fallidos
  Future<int> getFailedAttempts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getInt('failed_attempts') ?? 0;
  }
  
  // Incrementar intentos fallidos
  Future<void> incrementFailedAttempts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    int currentAttempts = await getFailedAttempts();
    await prefs.setInt('failed_attempts', currentAttempts + 1);
    print("Intentos fallidos: ${currentAttempts + 1}");
  }
  
  // Limpiar intentos fallidos
  Future<void> clearFailedAttempts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('failed_attempts');
    await prefs.remove('lockout_time');
    print("Intentos fallidos limpiados");
  }
  
  // Bloquear cuenta
  Future<void> lockAccount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    DateTime lockoutTime = DateTime.now().add(Duration(minutes: lockoutDurationMinutes));
    await prefs.setString('lockout_time', lockoutTime.toIso8601String());
    print("Cuenta bloqueada hasta: $lockoutTime");
  }
  
  // Verificar si la cuenta está bloqueada
  Future<bool> isAccountLocked() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? lockoutTimeString = prefs.getString('lockout_time');
    
    if (lockoutTimeString == null) return false;
    
    DateTime lockoutTime = DateTime.parse(lockoutTimeString);
    DateTime now = DateTime.now();
    
    if (now.isBefore(lockoutTime)) {
      return true; // Todavía bloqueada
    } else {
      // Tiempo expirado, limpiar bloqueo
      await clearFailedAttempts();
      return false;
    }
  }
  
  // Obtener tiempo restante de bloqueo
  Future<Duration?> getRemainingLockoutTime() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? lockoutTimeString = prefs.getString('lockout_time');
    
    if (lockoutTimeString == null) return null;
    
    DateTime lockoutTime = DateTime.parse(lockoutTimeString);
    DateTime now = DateTime.now();
    
    if (now.isBefore(lockoutTime)) {
      return lockoutTime.difference(now);
    }
    
    return null;
  }
  
  // Verificar si se debe bloquear la cuenta
  Future<bool> shouldLockAccount() async {
    int attempts = await getFailedAttempts();
    return attempts >= maxAttempts;
  }
}