import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

String generarSal() {
  final r = Random.secure();
  return base64UrlEncode(List<int>.generate(16, (_) => r.nextInt(256)));
}

/// SHA-256 con sal y 5000 iteraciones. La contraseña nunca se guarda en texto legible.
String hashPassword(String pass, String sal) {
  var d = sha256.convert(utf8.encode('$sal:$pass')).bytes;
  final s = utf8.encode(sal);
  for (var i = 0; i < 5000; i++) {
    d = sha256.convert([...d, ...s]).bytes;
  }
  return base64UrlEncode(d);
}

String contrasenaTemporal() {
  const c = 'abcdefghjkmnpqrstuvwxyz23456789';
  final r = Random.secure();
  return List.generate(8, (_) => c[r.nextInt(c.length)]).join();
}