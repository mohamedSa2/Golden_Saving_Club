import 'dart:convert';
import 'package:http/http.dart' as http;

class CurrencyApiService {
  // API مجاني لأسعار الصرف مقابل الجنيه المصري
  static const String _baseUrl = 'https://open.er-api.com/v6/latest/EGP';

  /// جلب أسعار الدولار واليورو والريال مقابل الجنيه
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
      // في حالة مفيش نت يوم المناقشة، نرجع قيم تقريبية عشان التطبيق ميقفش
      return {
        'USD': 0.020, // تقريبي: 1 دولار ≈ 50 جنيه
        'EUR': 0.019,
        'SAR': 0.075,
      };
    }
  }
}