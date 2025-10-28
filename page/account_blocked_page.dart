import 'package:flutter/material.dart';// Importa los widgets básicos de Flutter
import 'dart:async';// Importa Timer para actualizar el contador cada segund
import '../services/security_service.dart';// Importa nuestro servicio de seguridad


class AccountBlockedPage extends StatefulWidget {
  // Página con estado (puede cambiar - el contador)
  
  static const String id = 'account_blocked_page';
  // ID único para navegación entre páginas
  
  const AccountBlockedPage({super.key});

  @override
  _AccountBlockedPageState createState() => _AccountBlockedPageState();
}

class _AccountBlockedPageState extends State<AccountBlockedPage> {
  final SecurityService _securityService = SecurityService();
  // Creamos una instancia del servicio de seguridad
  
  Timer? _timer;
  // Variable para controlar el contador que se actualiza cada segundo
  // Timer? significa que puede ser null
  
  Duration _remainingTime = Duration.zero;
  // Variable que guarda cuánto tiempo falta
  // Duration.zero = 0 segundos inicialmente

  @override
  void initState() {
    // Método que se ejecuta automáticamente cuando se crea la página
    super.initState();
    _startCountdown();
    // Inicia el contador inmediatamente
  }

  void _startCountdown() async {
    // Método para iniciar el contador regresivo
    
    Duration? lockoutTime = await _securityService.getRemainingLockoutTime();
    // Pregunta al servicio cuánto tiempo falta para desbloquearse
    
    if (lockoutTime != null) {
      // Si hay tiempo de bloqueo (no es null)
      
      setState(() {
        _remainingTime = lockoutTime;
      });
      // Actualiza la pantalla con el tiempo restante
      
      _timer = Timer.periodic(Duration(seconds: 1), (timer) async {
        // Crea un timer que se ejecuta cada 1 segundo
        // "periodic" significa que se repite automáticamente
        
        if (_remainingTime.inSeconds <= 1) {
          // Si queda 1 segundo o menos
          
          timer.cancel();
          // Detiene el timer
          
          bool isLocked = await _securityService.isAccountLocked();
          // Verifica si realmente se desbloqueó
          
          if (!isLocked) {
            Navigator.pushReplacementNamed(context, 'Login_page');
            // Regresa automáticamente a la página de login
            // pushReplacementNamed reemplaza la página actual
          }
        } else {
          // Si aún queda tiempo
          
          setState(() {
            _remainingTime = _remainingTime - Duration(seconds: 1);
          });
          // Resta 1 segundo y actualiza la pantalla
        }
      });
    }
  }

  String _formatDuration(Duration duration) {
    // Método para convertir tiempo a formato MM:SS
    
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    // Función interna: convierte números a 2 dígitos
    // Ejemplo: 5 se convierte en "05", 12 se queda "12"
    
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    // Obtiene los minutos y los convierte a 2 dígitos
    // remainder(60) obtiene solo los minutos (no las horas)
    
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    // Obtiene los segundos y los convierte a 2 dígitos
    // remainder(60) obtiene solo los segundos (no los minutos)
    
    return "$twoDigitMinutes:$twoDigitSeconds";
    // Devuelve formato "14:30" (14 minutos, 30 segundos)
  }

  @override
  void dispose() {
    // Método que se ejecuta cuando se cierra/destruye la página
    
    _timer?.cancel();
    // Detiene el timer para evitar errores de memoria
    // ?. significa "si no es null, entonces ejecuta cancel()"
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Método que construye la interfaz visual
    
    return SafeArea(
      // SafeArea evita que el contenido se superponga con la barra de estado
      
      child: Scaffold(
        // Scaffold es la estructura básica de una página
        
        backgroundColor: Color(0xFFE0F7FA),
        // Color de fondo igual al de tu login
        
        appBar: AppBar(
          // Barra superior con botón de regresar
          backgroundColor: Colors.transparent,
          elevation: 0, // Sin sombra
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
            // Botón para regresar a la página anterior
          ),
        ),
        
        body: Center(
          // Centra todo el contenido
          
          child: SingleChildScrollView(
            // Permite scroll si el contenido es muy largo
            
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30),
              // Margen de 30 píxeles a los lados
              
              child: Column(
                // Organiza elementos verticalmente
                
                mainAxisAlignment: MainAxisAlignment.center,
                // Centra los elementos verticalmente
                
                children: [
                  // Lista de widgets que se muestran verticalmente
                  
                  Container(
                    // Contenedor para el ícono de bloqueo
                    padding: EdgeInsets.all(20), // Espacio interno
                    decoration: BoxDecoration(
                      color: Colors.red.shade100, // Fondo rojo claro
                      shape: BoxShape.circle, // Forma circular
                    ),
                    child: Icon(
                      Icons.lock, // Ícono de candado
                      size: 60, // Tamaño grande
                      color: Colors.red, // Color rojo
                    ),
                  ),
                  
                  SizedBox(height: 30),
                  // Espacio vertical de 30 píxeles
                  
                  Text(
                    "Cuenta bloqueada\ntemporalmente",
                    // Título principal (\n = salto de línea)
                    textAlign: TextAlign.center, // Centrado
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      // Usa el estilo de título del tema de la app
                      color: Colors.red, // Pero en color rojo
                      fontWeight: FontWeight.bold, // Y en negrita
                    ),
                  ),
                  
                  SizedBox(height: 20),
                  // Más espacio vertical
                  
                  Text(
                    "Has excedido el número máximo de\nintentos de inicio de sesión",
                    // Mensaje explicativo
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.black87, // Color negro semi-transparente
                    ),
                  ),
                  
                  SizedBox(height: 30),
                  
                  Container(
                    // Caja de alerta de seguridad
                    padding: EdgeInsets.all(15), // Espacio interno
                    decoration: BoxDecoration(
                      color: Colors.red.shade50, // Fondo rojo muy claro
                      borderRadius: BorderRadius.circular(10), // Esquinas redondeadas
                      border: Border.all(color: Colors.red.shade200), // Borde rojo
                    ),
                    child: Row(
                      // Organiza elementos horizontalmente
                      children: [
                        Icon(Icons.warning, color: Colors.red),
                        // Ícono de advertencia
                        
                        SizedBox(width: 10),
                        // Espacio horizontal de 10 píxeles
                        
                        Expanded(
                          // Expanded hace que el texto ocupe todo el espacio disponible
                          child: Text(
                            "Tu cuenta ha sido bloqueada por seguridad después de 3 intentos fallidos",
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.red.shade700, // Color rojo oscuro
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 30),
                  
                  Container(
                    // Caja del contador de tiempo
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white, // Fondo blanco
                      borderRadius: BorderRadius.circular(15), // Esquinas redondeadas
                      boxShadow: [
                        // Sombra para dar efecto de elevación
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1), // Sombra negra semi-transparente
                          spreadRadius: 1, // Qué tan extendida está la sombra
                          blurRadius: 5, // Qué tan difuminada está
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      // Centra horizontalmente
                      children: [
                        Icon(Icons.access_time, size: 24),
                        // Ícono de reloj
                        
                        SizedBox(width: 10),
                        
                        Text(
                          "Tiempo restante: ${_formatDuration(_remainingTime)}",
                          // Muestra el tiempo formateado (ej: "14:30")
                          // ${} permite insertar variables dentro del texto
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 40),
                  
                  Text(
                    "Podrás intentar iniciar sesión\nnuevamente cuando expire el\ntiempo",
                    // Mensaje informativo final
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.black54, // Color gris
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
}