import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class MedicineStorage {
  static const String _key = 'medicines';

  static Future<void> saveMed(List<Map<String, dynamic>> medicines) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(medicines);
    await prefs.setString(_key, jsonString);
  }

  static Future<List<Map<String, dynamic>>> loadMed() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_key);
    if (jsonString == null) return [];
    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.cast<Map<String, dynamic>>();
  }

  static Future<void> addMed(Map<String, dynamic> medicine) async {
    final lista = await loadMed();
    lista.add(medicine);
    await saveMed(lista);
  }
}
