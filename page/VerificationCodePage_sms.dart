import 'package:flutter/material.dart';
import 'package:pinput/pinput.dart';//importa la libreria pinput para crear campos de entrada de PIN cuadros de codigo

class Verificationcodepage_sms extends StatefulWidget {
  static const String id = 'Code_page_sms';//ruta
  const Verificationcodepage_sms({super.key});

  @override
  State<Verificationcodepage_sms> createState() => _Verificationcodepage_smsState();
}

class _Verificationcodepage_smsState extends State<Verificationcodepage_sms> {
  @override
  Widget build(BuildContext context) {
  final defaulPinTheme= PinTheme(
      width: 40,
      height: 40,
      textStyle:  const TextStyle(
        fontSize: 22,
        color: Colors.black,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color:Colors.grey.shade400),//borde gris
      ),
    );
   final focusedPinTheme=defaulPinTheme.copyWith(
     decoration: defaulPinTheme.decoration!.copyWith(
        border: Border.all(color: Colors.cyan), // borde cuando está seleccionado
      ),
   );
    final submittedPinTheme = defaulPinTheme.copyWith(
      decoration: defaulPinTheme.decoration!.copyWith(
        border: Border.all(color: Colors.green), // Borde cuando se completó
      ),
    );
    return Scaffold(
      backgroundColor: const Color(0xFFE0F7FA),
      body:Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
               const SizedBox(height: 45),
               const Icon(Icons.lock,
               size: 60,),
               const SizedBox(height: 20),
               Text("Ingrese el codigo de verificación", textAlign:TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 35),
              Text("Enviado a tu telefono móvil",style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 18),),
              const SizedBox(height: 15),
              Text("3*******72"),
              Image.asset("assets/icono_phone.png", fit: BoxFit.contain, height: 120),
              const SizedBox(height: 20),
              Text("Ingrese el código de 6 caracteres",style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontSize: 18),),
              const SizedBox(height: 20),
              Pinput(
                length: 6,//cantidad de cuadros
                autofocus: false,//Para que el teclado aparezca automáticamente
            
                //asignacion de estilos
                defaultPinTheme: defaulPinTheme,
                focusedPinTheme: focusedPinTheme,
                submittedPinTheme: submittedPinTheme,
                // Es una función que se ejecuta automáticamente en el momento exacto en que el usuario ingresa el último dígito del código.
                onCompleted: (pin) {
                     }
              ),
              
                const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                       backgroundColor:Theme.of(context).colorScheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold, // Opcional: para hacerlo más grueso
                        fontSize: 18, // Opcional: para asegurar el tamaño
    ),
                      ),
                      onPressed: () {
                        // Lógica del botón "Verificar"
                      },
                      child: const Text(
                        'Verificar',style: TextStyle(color: Colors.black)
                      ),
                    ),
                  ),
              SizedBox(height: 48),
              InkWell(
                onTap: () {
                  // Lógica para reenviar el código
                },
                child: Text(
                  "Reenviar código en 50 segundos",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              SizedBox(height: 15),
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Text(
                  "Intenta otra manera de iniciar sesión",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              ],
            
            ),
          ),
        ),
      )
      
    );
  }
}
