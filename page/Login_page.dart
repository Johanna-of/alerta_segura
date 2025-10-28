import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';//para guardar el correo y contraseña en SharedPreferences o mantener la sesión abierta, es una especie de almacenamiento local
import 'dart:async'; 
import 'package:login/page/Forgotpasswordpage.dart';// ruta olvide mi contraseña
import 'package:url_launcher/url_launcher.dart';//Importa paquete mailto correo


class LoginPage extends StatefulWidget {
  static const String id = 'Login_page'; // routes
  const LoginPage({super.key});//pasa la llave al widget padre

  @override
  _LoginPageState createState() => _LoginPageState();//crea la instancia _LoginPageState que contiene la lógica y el estado.
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>(); // sirve para acceder al estado del formulario y ejecutar métodos sobre él.
  bool _obscurePassword = true; // booleano que controla si el campo contraseña muestra o no el texto (oculta la contraseña)
  bool _rememberMe = false; // booleano que controla el estado del checkbox "recordarme"

  // controladores para acceder/leer/escribir el texto de los campos.
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Variables para el sistema de bloqueo
  int _contador = 0;//contador de intentos fallidos, se guarda en SharedPreferences
  bool _isAccountLocked = false;//para saber si la cuenta esta bloqueada
  DateTime? _lockoutTime;//para saber cuando se bloqueo la cuenta

  // Variables para el contador regresivo
  Timer? _countdownTimer;//instancia de Timer para la cuenta regresiva.
  Duration _remainingTime = Duration.zero;//duracion restante del bloqueo

  @override
  //initState() carga datos guardados y verificas si la cuenta estaba bloqueada.
  void initState() {
    super.initState();
    _loadUserData();// Si el usuario activó "Recordarme", se guardan email, password y el flag rememberMe.
    _checkAccountStatus();//revisa si la cuenta esta bloqueada
  }

//dispose() se usa para liberar recursos cuando un widget deja de existir.
  @override
  void dispose() {
    // Limpiar el timer cuando se cierre la página
    _countdownTimer?.cancel();
    super.dispose();
  }

  // Cargar datos guardados
  void _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();//Pide (y espera) una instancia de SharedPreferences para recibir la "clave/valor" mas adelante 
    setState(() {
      _rememberMe = prefs.getBool('rememberMe') ?? false;//“Trata de obtener el String guardado con la llave 'email' Si existe, úsalo.Si no existe (es null), pon cadena vacía ('').”
      if (_rememberMe) {
        _emailController.text = prefs.getString('email') ?? '';//Lee los datos del email llave -valor
        _passwordController.text = prefs.getString('password') ?? '';//Lee los datos de la contraseña llave -valor
        // Logs para depuración en la consola.
        print("DATOS CARGADOS:");
        print("Email cargado: ${_emailController.text}");
        print("Password cargado: ${_passwordController.text}");
        print("RememberMe: $_rememberMe");
      }
    });
  }

  // El metodo privado _checkAccountStatus verifica si la cuenta está bloqueada
  void _checkAccountStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();//prefs es la variable que te deja leer/escribir datos guardados.
    _contador = prefs.getInt('failed_attempts') ?? 0; //Busca un valor guardado con la llave '_contador'.Si existe, lo asigna a _contador.Si no existe (es null), usa 0.si alguien intentó mal 3 veces, aquí se recupera ese número.
    String? lockoutTimeString = prefs.getString('lockout_time'); //Busca en memoria la hora en que la cuenta debería desbloquearse.Devuelve un String? (puede ser null si nunca se bloqueó antes).
    
    if (lockoutTimeString != null) { //Si sí existe una hora de desbloqueo guardada, seguimos… Si no, significa que la cuenta nunca estuvo bloqueada → y no hace nada más.
      _lockoutTime = DateTime.parse(lockoutTimeString);//convierte el texto guardado en un objeto DateTime.
      DateTime now = DateTime.now(); //obtiene la hora actual para compararla con la hora de bloqueo

      if (now.isBefore(_lockoutTime!)) { //Si la hora actual (now) es antes del tiempo de desbloqueo la cuenta sigue bloqueada. Si ya pasó esa hora, significa que el bloqueo expiró.
        setState(() {
          _isAccountLocked = true;//marca la cuenta como bloqueada.
          _remainingTime = _lockoutTime!.difference(now);//calcula cuánto tiempo falta para el desbloqueo
        });
        _showAccountBlockedDialog();//muestra un diálogo emergente avisando que la cuenta está bloqueada.
      } else {
        await _clearFailedAttempts();// Es como un “reset” para que el usuario pueda volver a intentar iniciar sesión.
      }
    }
  }

  // Iniciar contador regresivo
  void _startCountdownTimer() {
    _countdownTimer?.cancel(); // Cancelar timer anterior si existe
    
    _countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (_remainingTime.inSeconds <= 1) {//Si ya no queda tiempo
        // Tiempo agotado
        timer.cancel();
        _clearFailedAttempts();//limpia los intentos fallidos y el estado de bloqueo en SharedPreferences.
        Navigator.of(context).pop(); // cierra el diálogo modal que estaba mostrando el mensaje de “Cuenta bloqueada”.
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(//(mensaje flotante abajo en la pantalla).
            content: Text("Cuenta desbloqueada. Puedes intentar nuevamente."),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Actualizar tiempo restante
        setState(() {
          _remainingTime = _remainingTime - Duration(seconds: 1);
        });
      }
    });
  }

  // Formatear duración a MM:SS
  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "$twoDigitMinutes:$twoDigitSeconds";
  }

  // Limpiar intentos fallidos
  Future<void> _clearFailedAttempts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('failed_attempts');
    await prefs.remove('lockout_time');
    setState(() {
      _contador = 0;
      _isAccountLocked = false;
      _lockoutTime = null;
      _remainingTime = Duration.zero;
    });
    _countdownTimer?.cancel();
    print("Intentos fallidos limpiados");
  }

  // Incrementar intentos fallidos
  Future<void> _incrementFailedAttempts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    _contador++;
    await prefs.setInt('failed_attempts', _contador);
    print("Intentos fallidos: $_contador");
  }

  // Bloquear cuenta
  Future<void> _lockAccount() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    DateTime lockoutTime = DateTime.now().add(Duration(minutes: 15));
    await prefs.setString('lockout_time', lockoutTime.toIso8601String());
    setState(() {
      _isAccountLocked = true;
      _lockoutTime = lockoutTime;
      _remainingTime = Duration(minutes: 15); // Establecer tiempo inicial
    });
    print("Cuenta bloqueada hasta: $lockoutTime");
  }

  // Validar credenciales (simulación)
  bool _validateCredentials(String email, String password) {
    // prueba
    return email == "test@test.com" && password == "123456";
  }

  // Mostrar diálogo de cuenta bloqueada CON CONTADOR REGRESIVO
  void _showAccountBlockedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          // StatefulBuilder permite actualizar el contenido del diálogo
          builder: (context, setDialogState) {
            // Usamos el mismo Timer para actualizar el diálogo
          Timer.periodic(Duration(seconds: 1), (timer) {
            if (_remainingTime.inSeconds <= 0) {
              timer.cancel();
              Navigator.pop(context); // cierra el diálogo cuando el tiempo termina
            } else {
              setDialogState(() {}); // forza redibujar el AlertDialog
            }
          });
            
            return AlertDialog(
              backgroundColor: Color(0xFFE0F7FA),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.lock, size: 60, color: Colors.red),
                  SizedBox(height: 20),
                  Text(
                    "Cuenta bloqueada\ntemporalmente",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  SizedBox(height: 15),
                  Text(
                    "Has excedido el número máximo de\nintentos de inicio de sesión",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14),
                  ),
                  SizedBox(height: 20),
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Tu cuenta ha sido bloqueada por seguridad después de 3 intentos fallidos",
                            style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  
                  // CONTADOR REGRESIVO QUE SE ACTUALIZA
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          spreadRadius: 1,
                          blurRadius: 5,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.access_time, size: 24),
                        SizedBox(width: 10),
                        Text(
                          "Tiempo restante: ${_formatDuration(_remainingTime)}",
                          style: TextStyle(
                            fontSize: 16, 
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 15),
                  Text(
                    "Podrás intentar iniciar sesión\nuevamente cuando expire el tiempo",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Método principal para manejar el login con sistema de bloqueo
  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      // Verificar si la cuenta está bloqueada
      if (_isAccountLocked) {
        _showAccountBlockedDialog();
        return;
      }

      // Validar credenciales
      bool isValid = _validateCredentials(_emailController.text, _passwordController.text);
      
      if (isValid) {
        // Login exitoso - limpiar intentos fallidos y guardar datos
        await _clearFailedAttempts();
        await _saveUserData();
        
        print("Login exitoso");
        Navigator.pushReplacementNamed(context, 'home_page');
        
      } else {
        // Credenciales incorrectas
        await _incrementFailedAttempts();
        
        if (_contador >= 3) {
          // Bloquear cuenta
          await _lockAccount();
          _showAccountBlockedDialog();
        } else {
          // Mostrar mensaje de error con intentos restantes
          int remaining = 3 - _contador;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Credenciales incorrectas. Te quedan $remaining intentos"),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    }
  }

  // Guardar datos de usuario
  Future<void> _saveUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setString('email', _emailController.text);
      await prefs.setString('password', _passwordController.text);
      await prefs.setBool('rememberMe', true);
      print("DATOS GUARDADOS:");
      print("Email guardado: ${_emailController.text}");
      print("Password guardado: ${_passwordController.text}");
    } else {
      await prefs.remove('email');
      await prefs.remove('password');
      await prefs.setBool('rememberMe', false);
      print("DATOS ELIMINADOS");
    }
  }

  // Limpiar datos guardados cuando se desactiva el checkbox
  void _clearSavedData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('email');
    await prefs.remove('password');
    await prefs.setBool('rememberMe', false);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Color(0xFFE0F7FA), // Fondo suave
        body: Center(
          child: SingleChildScrollView(
            child: Form( // aquí empieza el formulario
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  SizedBox(height:10), // margen desde arriba
                  Image.asset("assets/logo.png", fit: BoxFit.contain, height: 150),
                  SizedBox(height: 40), // espacio entre logo y texto
                  Text(
                    "Inicio de sesión",
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 35),
                  _textFieldEmail(),
                  SizedBox(height: 20),
                  _textFieldPassword(),
                  SizedBox(height: 12),

                  Container(
                    margin: EdgeInsets.only(top: 12),
                    child: CheckboxListTile(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value!;
                        });

                        // Si desactiva el checkbox, limpiar datos guardados
                        if (!_rememberMe) {
                          _clearSavedData();
                        }
                      },
                      title: Text("Recordarme"),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                  SizedBox(height: 1),
                  //se usa el InkWell para hacer un link con un texto usando el ontap()
                  InkWell(
                    onTap: (){
                      Navigator.pushNamed(context, Forgotpasswordpage.id);
                    },
                    child: Text("¿Olvidaste tu contraseña?", style: Theme.of(context).textTheme.bodyMedium?.copyWith(//copyWith decoracion adicional al theme 
                    decoration:TextDecoration.underline,//subraya la palabra y la coloca en azul como un link
                    ),
                    ),
                    ),

                  SizedBox(height: 8),
                  _buttonLogin(),
                  SizedBox(height: 15),
                  Text("¿No tienes cuenta?", style: Theme.of(context).textTheme.bodyMedium),
                  SizedBox(height: 2),
                  _buttonRegister(),
                  SizedBox(height: 45),
                  //correo electronico para error de registro
                 InkWell(
                  onTap:() async {//funcion asincronica
                  final Uri emailLaunchUri= Uri(
                    scheme:"mailto",
                    path:"soportealertasegura@gmail.com",
                    query: _encodeQueryParameters ( 
                      <String, String>{
                        "Subject":"Solicitud de Soporte - Problema de Acceso a la Cuenta",
                        "Body":'''Hola equipo de soporte de Alerta Segura,

Estoy teniendo dificultades para acceder a mi cuenta y necesitaría su ayuda.

A continuación, les proporciono los detalles para que puedan ayudarme a verificar mi cuenta:

- Correo electrónico con el que me registré: [Por favor, escribe aquí tu correo electrónico]

- ¿Qué sucede cuando intentas iniciar sesión? (Opcional): [Describe aquí el problema o mensaje de error que ves]


Agradezco de antemano su tiempo y ayuda.

Saludos,
''',
                   } ),
                  );
                  if (!mounted) return;
                  if (await canLaunchUrl(emailLaunchUri)){
                      await launchUrl(emailLaunchUri);
                      }else {
                        //manejar error 
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text ("No se puede abrir el correo..."),
                          ),
                        );
                      }
                  },
                  child: Text(
                    "Contacta a soporte si no \n puedes iniciar sesión",
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          decoration: TextDecoration.underline,//subraya el texto y lo deja de color azul
                    ),
                  ),
                 ),
                ],
             ),
            ),
          ),
        ),
      ),
    );
  }
  
                  String? _encodeQueryParameters(Map<String, String> params) {
                  return params.entries
                  .map((MapEntry<String, String> e) =>
                '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
                .join('&');
  }
  Widget _textFieldEmail() {
    return _TextFieldGeneral(
      controller: _emailController,
      labelText: "Correo Electrónico",
      icon: Icons.email_outlined,
      keyboardType: TextInputType.emailAddress,
      obscureText: false,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Ingrese su correo electrónico";
        }
        // Validación del formato email
        String pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
        RegExp regExp = RegExp(pattern);

        if (!regExp.hasMatch(value)) {
          return "Ingrese un correo electrónico válido";
        }
        // Validación adicional para dominios específicos
        List<String> dominiosEsperados = ['.com', '.co', '.es', '.org', '.net', '.edu'];
        bool tieneUnDominioValido = dominiosEsperados.any((dominio) => value.toLowerCase().endsWith(dominio));
        if (!tieneUnDominioValido) {
          return "Ingrese un correo válido \n(ejemplo: usuario@dominio.com)";
        }
        return null;
      },
    );
  }

  Widget _textFieldPassword() {
    return _TextFieldGeneral(
      controller: _passwordController,
      labelText: "Contraseña",
      icon: Icons.lock_outline_rounded,
      keyboardType: TextInputType.visiblePassword,
      obscureText: _obscurePassword,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return "Ingrese su contraseña";
        }
        return null;
      },
      suffixIcon: IconButton(
        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
        onPressed: () {
          setState(() {
            _obscurePassword = !_obscurePassword;
          });
        },
      ),
    );
  }

  // Botón iniciar sesión
  Widget _buttonLogin() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 75),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 5,
      ),
      child: Text("Iniciar Sesión", style: TextStyle(fontSize: 18, color: Colors.black)),
      onPressed: _handleLogin,
    );
  }

  // Botón crear cuenta
  Widget _buttonRegister() {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.primary,
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 80),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 5,
      ),
      child: Text(
        "Crear cuenta",
        style: TextStyle(fontSize: 18, color: Colors.black),
      ),
      onPressed: () {
        print("Registro presionado");
        // Navigator.push(context, MaterialPageRoute(builder: (context) => RegistroPage()));
      },
    );
  }
}

// Widget personalizado para campos de texto
class _TextFieldGeneral extends StatelessWidget {
  final String labelText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final IconData icon;
  final bool obscureText;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;

  const _TextFieldGeneral({
    required this.labelText,
    required this.controller,
    required this.keyboardType,
    required this.icon,
    required this.obscureText,
    this.validator,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 30),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator: validator,
        decoration: InputDecoration(
          filled: true,
          fillColor: Theme.of(context).colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          prefixIcon: Icon(icon),
          suffixIcon: suffixIcon,
          labelText: labelText,
          labelStyle: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}