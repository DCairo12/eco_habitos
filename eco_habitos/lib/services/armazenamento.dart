import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habito.dart';

// PERSISTÊNCIA
// Usamos o shared_preferences, que guarda pares chave/valor
// na memória do celular. Ele continua lá mesmo fechando o app.
class Armazenamento {
  static const _chaveHabitos = 'habitos';
  static const _chaveMeta = 'meta_semanal';

  // SALVAR:
  // 1) cada Habito vira um Map (toJson)
  // 2) a lista de Maps vira uma única String JSON (jsonEncode)
  // 3) essa String é gravada na chave 'habitos'
  static Future<void> salvarHabitos(List<Habito> habitos) async {
    final prefs = await SharedPreferences.getInstance();
    final texto = jsonEncode(habitos.map((h) => h.toJson()).toList());
    await prefs.setString(_chaveHabitos, texto);
  }

  // CARREGAR (chamado quando o app abre):
  // 1) lê a String da chave 'habitos'
  // 2) se não existir (primeira vez), devolve lista vazia
  // 3) se existir, transforma de volta em lista (jsonDecode)
  //    e recria cada Habito com fromJson
  static Future<List<Habito>> carregarHabitos() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_chaveHabitos);
    if (texto == null) return [];
    final lista = jsonDecode(texto) as List;
    return lista.map((e) => Habito.fromJson(e)).toList();
  }

  // A meta semanal é só um número, então salva direto com setInt.
  static Future<void> salvarMeta(int meta) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_chaveMeta, meta);
  }

  static Future<int> carregarMeta() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_chaveMeta) ?? 10;
  }
}
