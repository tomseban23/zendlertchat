import 'dart:convert';
import 'package:aizen/services/crypto_services.dart';
import 'package:http/http.dart' as http;
import 'package:aizen/const.dart';

Future<void> publishMyPublicKey(int userId) async {
  final pubB64 = await CryptoService().getPublicKeyBase64();
  await http.put(
    Uri.parse('$baseUrl/users/$userId/publicKey'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({ 'publicKey': pubB64 }),
  );
}
