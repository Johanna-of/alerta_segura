//Aquí va el código que se comunica con el exterior de tu app.
import 'package:shared_preferences/shared_preferences.dart';
import 'security_service.dart';

class AuthService {
  final SecurityService _securityService = SecurityService();
  
  // Cargar datos guardados
  Future<Map<String, dynamic>> loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool rememberMe = prefs.getBool('rememberMe') ?? false;
    
    Map<String, dynamic> userData = {
      'rememberMe': rememberMe,
      'email': rememberMe ? (prefs.getString('email') ?? '') : '',
      'password': rememberMe ? (prefs.getString('password') ?? '') : '',
    };

    if (rememberMe) {
      print("DATOS CARGADOS:");
      print("Email cargado: ${userData['email']}");
      print("Password cargado: ${userData['password']}");
      print("RememberMe: ${userData['rememberMe']}");
    }

    return userData;
  }

  // Simular validación de login
  Future<bool> validateLogin(String email, String password) async {
    // CAMBIA ESTAS CREDENCIALES POR LAS QUE QUIERAS PARA PROBAR
    return email == "test@test.com" && password == "123456";
  }

  // Procesar intento de login
  Future<LoginResult> processLogin(String email, String password) async {
    // Verificar si la cuenta está bloqueada
    bool isLocked = await _securityService.isAccountLocked();
    if (isLocked) {
      return LoginResult(success: false, isBlocked: true);
    }

    // Validar credenciales
    bool isValid = await validateLogin(email, password);
    
    if (isValid) {
      // Login exitoso
      await _securityService.clearFailedAttempts();
      return LoginResult(success: true, isBlocked: false);
    } else {
      // Login fallido
      await _securityService.incrementFailedAttempts();
      
      bool shouldLock = await _securityService.shouldLockAccount();
      if (shouldLock) {
        await _securityService.lockAccount();
        return LoginResult(success: false, isBlocked: true);
      }
      
      return LoginResult(success: false, isBlocked: false);
    }
  }

  // Guardar datos cuando el login es exitoso
  Future<void> saveUserData({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    
    if (rememberMe) {
      await prefs.setString('email', email);
      await prefs.setString('password', password);
      await prefs.setBool('rememberMe', true);
      print("DATOS GUARDADOS:");
      print("Email guardado: $email");
      print("Password guardado: $password");
    } else {
      await clearSavedData();
    }
  }

  // Limpiar datos guardados
  Future<void> clearSavedData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('email');
    await prefs.remove('password');
    await prefs.setBool('rememberMe', false);
    print("DATOS ELIMINADOS");
  }
}

// Clase para el resultado del login
class LoginResult {
  final bool success;
  final bool isBlocked;
  
  LoginResult({required this.success, required this.isBlocked});
}