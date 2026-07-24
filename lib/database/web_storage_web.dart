// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use

import 'dart:convert';
import 'dart:html' as html;
import '../models/mascota.dart';
import '../models/historial_medico.dart';

void saveWebMascotas(List<Mascota> mascotas) {
  final data = mascotas.map((m) => m.toMap()).toList();
  html.window.localStorage['web_mascotas'] = jsonEncode(data);
}

List<Mascota> loadWebMascotas() {
  final jsonStr = html.window.localStorage['web_mascotas'];
  if (jsonStr == null) return [];
  try {
    final list = jsonDecode(jsonStr) as List;
    return list.map((m) => Mascota.fromMap(m as Map<String, dynamic>)).toList();
  } catch (_) {
    return [];
  }
}

void saveWebHistorial(List<HistorialMedico> historial) {
  final data = historial.map((h) => h.toMap()).toList();
  html.window.localStorage['web_historial'] = jsonEncode(data);
}

List<HistorialMedico> loadWebHistorial() {
  final jsonStr = html.window.localStorage['web_historial'];
  if (jsonStr == null) return [];
  try {
    final list = jsonDecode(jsonStr) as List;
    return list.map((h) => HistorialMedico.fromMap(h as Map<String, dynamic>)).toList();
  } catch (_) {
    return [];
  }
}
