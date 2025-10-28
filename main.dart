import 'package:flutter/material.dart';
import 'package:login/config/app_theme.dart';
import 'package:login/page/VerificationCodePage_email.dart';
import 'package:login/page/VerificationCodePage_sms.dart';
import 'package:login/page/login_page.dart'; 
import 'package:login/page/home_page.dart';
import 'package:login/page/Forgotpasswordpage.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    //MateriaApp importa los widgest principales(botones, textos, scaffold, etc.)
    return MaterialApp(
      title: "Login App",
      theme: AppTheme(selectedColor: 1).theme(),
      debugShowCheckedModeBanner: false,
      initialRoute: LoginPage.id,
      routes: {
        LoginPage.id: (_) => const LoginPage(),
        HomePage.id: (_) => const HomePage(),
        Forgotpasswordpage.id: (_) => const Forgotpasswordpage(),
       Verificationcodepage_email.id: (_) => const Verificationcodepage_email(),
       Verificationcodepage_sms.id: (_)=> const Verificationcodepage_sms(),
      },
      //inicialmente busca onGenerateRoute si esta definido y devuelve algo se usa la ruta, si devuelve null busca en el mapa de routes del materialAPP y si no busca en onUnknownRoute
    
     
      // MANEJAR ERRORES DE RUTAS:onUnknownRoute es un callback que se ejecuta cuando se pide una ruta que NO existe
      onUnknownRoute: (RouteSettings settings) {
        print('Ruta no encontrada: ${settings.name}');
        return MaterialPageRoute(
          builder: (context) => const LoginPage(),
        );
      },

      // Método para generar rutas
      onGenerateRoute: (RouteSettings settings) {
        print('Generando ruta para: ${settings.name}');
        //El switch compara el nombre solicitado con los ids estaticos
        switch (settings.name) {
          case LoginPage.id:
            return MaterialPageRoute(builder: (context) => const LoginPage());
          case HomePage.id:
            return MaterialPageRoute(builder: (context) => const HomePage());
          //default fallback si el nombre no coincide, envia loginPage
          default:
            return MaterialPageRoute(builder: (context) => const LoginPage());
        }
      },
    );
  }
}
