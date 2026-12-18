import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyApiService {
  static const String _baseUrl = 'https://open.er-api.com/v6/latest/EGP';

  Future getExchangeRates() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final rates = data['rates'] as Map<String, dynamic>;

        return {
          'USD': (rates['USD'] as num).toDouble(),
          'EUR': (rates['EUR'] as num).toDouble(),
          'SAR': (rates['SAR'] as num).toDouble(),
        };
      } else {
        throw Exception('فشل في جلب الأسعار من السيرفر');
      }
    } catch (e) {
      return {
        'USD': 0.020,
        'EUR': 0.019,
        'SAR': 0.075,
      };
    }
  }
}