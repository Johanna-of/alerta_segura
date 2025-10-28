import 'package:flutter/material.dart';

//Se define una constante privada _customColor
const Color _customColor=Color(0xFFAD88E9);//color constante nunca va a cambiar, es una variable privada
//SE define una lista tambien privada llamada _colorThems
const List<Color> _colorThems =[
_customColor,
Color.fromARGB(255, 148, 221, 231),
Color.fromARGB(255, 242, 96, 237),
Color.fromARGB(255, 170, 235, 59),
Color.fromARGB(255, 226, 142, 58),
Color.fromARGB(255, 75, 26, 200),
Color.fromARGB(255, 212, 236, 30),
];

class AppTheme {
  final int selectedColor;//hereda del padre

  AppTheme({ 
    this.selectedColor=0})//contructor de selectedColor
    :assert(selectedColor>= 0 && selectedColor <= _colorThems.length -1,//son declaraciones de verificacion que sirven para validar condiciones 
    'Los colores deben estar entre 0 y ${_colorThems.length-1}');

ThemeData theme(){
  return ThemeData( useMaterial3: true, colorSchemeSeed:  _colorThems[selectedColor]);
  //colorSchemeSeed: _colorThems[selectedColor] es una propiedad que permite definir un color base para el esquema de colores de la aplicacionaa
}

}