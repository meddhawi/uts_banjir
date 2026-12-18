import 'dart:convert';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import 'item_checklist.dart';

class LayananGemini {
  static const _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _senderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _model = String.fromEnvironment(
    'GEMINI_MODEL',
    defaultValue: 'gemini-3.5-flash-lite',
  );

  bool get dikonfigurasi => [
    _apiKey,
    _appId,
    _projectId,
    _senderId,
    _model,
  ].every((v) => v.isNotEmpty);

  GenerativeModel? _modelAktif;

  Future<GenerativeModel> _siapkanModel() async {
    if (!dikonfigurasi) throw StateError('Gemini belum dikonfigurasi.');
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: _apiKey,
          appId: _appId,
          projectId: _projectId,
          messagingSenderId: _senderId,
        ),
      );
    }
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kDebugMode
          ? const AndroidDebugProvider()
          : const AndroidPlayIntegrityProvider(),
    );
    return FirebaseAI.googleAI().generativeModel(
      model: _model,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json',
        responseSchema: Schema.array(
          items: Schema.enumString(enumValues: itemChecklist.keys.toList()),
          minItems: 3,
          maxItems: 3,
        ),
      ),
    );
  }

  Future<List<String>> sarankan(FokusChecklist fokus) async {
    final model = _modelAktif ??= await _siapkanModel();
    final respons = await model
        .generateContent([Content.text(promptPrioritas(fokus))])
        .timeout(const Duration(seconds: 20));
    return bacaPrioritas(respons.text);
  }
}

String promptPrioritas(FokusChecklist fokus) =>
    '''
Urutkan tiga perlengkapan yang paling sesuai dengan fokus persiapan berikut.
Fokus: ${fokus.label}.
Gunakan hanya ID dari katalog ini: ${jsonEncode(itemChecklist)}.
Kembalikan larik JSON berisi tepat tiga ID yang berbeda, dengan prioritas pertama di awal.
Jangan tambahkan item, instruksi darurat, rute, atau klaim tentang kondisi banjir.
''';

List<String> bacaPrioritas(String? respons) {
  final hasil = jsonDecode(respons ?? 'null');
  if (hasil is! List ||
      hasil.length != 3 ||
      hasil.any((id) => id is! String || !itemChecklist.containsKey(id)) ||
      hasil.toSet().length != 3) {
    throw const FormatException('Respons prioritas Gemini tidak valid.');
  }
  return List.unmodifiable(hasil.cast<String>());
}
