import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

String generateSalt() {
  final random = Random.secure();
  return base64Encode(List.generate(16, (_) => random.nextInt(256)));
}

String hashPassword(String password, String salt) =>
    sha256.convert(utf8.encode('$salt:$password')).toString();
