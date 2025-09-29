import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class CurrencyService {
  static const _url = 'https://api.exchangerate-api.com/v4/latest/USD';

  static Future<Map<String, double>> buscarCotacoes() async {
    try {
      final response = await http.get(Uri.parse(_url));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final rates = Map<String, double>.from(json['rates']);

        final prefs = await SharedPreferences.getInstance();
        prefs.setString('cotacoes', jsonEncode(rates));

        return rates;
      } else {
        return _carregarCotacoesLocais();
      }
    } catch (_) {
      return _carregarCotacoesLocais();
    }
  }

  static Future<Map<String, double>> _carregarCotacoesLocais() async {
    final prefs = await SharedPreferences.getInstance();
    final local = prefs.getString('cotacoes');
    if (local != null) {
      return Map<String, double>.from(jsonDecode(local));
    }
    return {};
  }

  static double converterMoeda(double valor, double cotacao) {
    return valor * cotacao;
  }

  static String formatarMoeda(double valor, String moeda) {
    final formato = NumberFormat.simpleCurrency(name: moeda);
    return formato.format(valor);
  }
}

