import 'dart:typed_data';

/// Sur les plateformes non web, le téléchargement direct n'est pas disponible.
Future<bool> downloadPng(Uint8List bytes, String filename) async {
  return false;
}
