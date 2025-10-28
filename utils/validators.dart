//Aquí guardas funciones o clases de ayuda que no encajan en otro lugar y que resuelven problemas muy específicos y comunes.
class Validators {
  
  static String? validateEmail(String? value) {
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
    bool tieneUnDominioValido = dominiosEsperados.any(
      (dominio) => value.toLowerCase().endsWith(dominio)
    );
    
    if (!tieneUnDominioValido) {
      return "Ingrese un correo válido \n(ejemplo: usuario@dominio.com)";
    }
    
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Ingrese su contraseña";
    }
    return null;
  }
}