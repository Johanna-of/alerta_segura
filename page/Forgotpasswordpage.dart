import 'package:flutter/material.dart';

class Forgotpasswordpage extends StatefulWidget {
  static const String id = 'forgot_page'; //ruta
  const Forgotpasswordpage({super.key});

  @override
  State<Forgotpasswordpage> createState() => _ForgotpasswordpageState();
}

enum OpcionRecuperacion { email, sms } //Define los 2 tipos de ocpiones por correo o codigo de celular

class _ForgotpasswordpageState extends State<Forgotpasswordpage> {
  //esta variable guardara la opcion seleccionada por el usuario y la inicializamos con email
  OpcionRecuperacion? _opcionSeleccionada = OpcionRecuperacion.email;


  // Creamos una función reutilizable para manejar el cambio de selección.
  void _ValueChange(OpcionRecuperacion? value) {
    if (value != null) {
      setState(() {
        _opcionSeleccionada = value;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE0F7FA),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 85),
              const Icon(
                Icons.lock,
                size: 60,
              ),
              const SizedBox(height: 20),
              Text(
                '¿Olvidaste tu \n contraseña?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 40),
              Text(
                textAlign: TextAlign.center,
                'Necesitamos comprobar tu \n identidad:',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 20),
              Text(
                textAlign: TextAlign.center,
                "¿Cómo quieres obtener tu código de seguridad?",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 30),
              Column(
                children: [
                  ListTile(//opcion de email
                    leading: const Icon(Icons.person_outline),
                    title: Text('Enviar a el: ******garzon@gmail.com'),
                    trailing: Radio<OpcionRecuperacion>(
                      value: OpcionRecuperacion.email,
                      groupValue: _opcionSeleccionada,
                      onChanged: _ValueChange,//se llama la funcion de arriba 
                    ),
                    onTap: ()
                      => _ValueChange(OpcionRecuperacion.email),
                  ),
                  const Divider(
                    color: Colors.grey,
                    indent: 20,
                    endIndent: 20,),

                    ListTile(//opcion del SMS
                    leading: const Icon(Icons.email_outlined),
                    title:  Text('Enviar mensaje al: ********72'),
                    trailing: Radio<OpcionRecuperacion>(
                      value: OpcionRecuperacion.sms,
                      groupValue: _opcionSeleccionada,
                      onChanged:_ValueChange,//llamamos la funcion de arriba
                    ),
                    
                    onTap: () => _ValueChange(OpcionRecuperacion.sms),
                  ),
                ],
              ),
              SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 12)),
                      child: const Text('Cancelar',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        if (_opcionSeleccionada==OpcionRecuperacion.email){
                         // navega a la pagina de correo para la recuperacion por correo
                        Navigator.pushNamed(context, 'Code_page_email');
                        }
                        //navega a la pagina de sms para la recuperacion por sms
                       else if (_opcionSeleccionada== OpcionRecuperacion.sms){
                        Navigator.pushNamed(context, 'Code_page_sms');
                       }
                       else{
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Por favor seleccionar una opcion para continuar"),),);
                       }
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor:
                              Theme.of(context).colorScheme.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 12)),
                      child: const Text('Siguiente',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.black)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}