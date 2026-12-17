import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../services/currency_api_service.dart';

class CurrencyConverterScreen extends StatefulWidget {
  const CurrencyConverterScreen({super.key});

  @override
  State<CurrencyConverterScreen> createState() => _CurrencyConverterScreenState();
}

class _CurrencyConverterScreenState extends State<CurrencyConverterScreen> {
  final _amountController = TextEditingController(text: '10000');
  final _api = CurrencyApiService();
  Map<String, double>? _rates;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRates();
  }

  Future _loadRates() async {
    final result = await _api.getExchangeRates();
    if (!mounted) return;
    setState(() {
      _rates = Map<String, double>.from(result as Map);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final egp = double.tryParse(_amountController.text.trim()) ?? 0;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('حاسبة حفظ القيمة (API)')),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primaryDark, AppTheme.primaryLight],
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: 'قيمة الجمعية بالجنيه المصري (EGP)',
                    prefixIcon: const Icon(Icons.money, color: AppTheme.gold),
                    filled: true,
                    fillColor: Colors.black26,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (_loading)
                  const CircularProgressIndicator(color: AppTheme.gold)
                else ...[
                  _rateCard('الدولار الأمريكي (USD)', egp * (_rates?['USD'] ?? 0.020), '🇺🇸'),
                  _rateCard('اليورو الأوروبي (EUR)', egp * (_rates?['EUR'] ?? 0.019), '🇪🇺'),
                  _rateCard('الريال السعودي (SAR)', egp * (_rates?['SAR'] ?? 0.075), '🇸🇦'),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _rateCard(String title, double value, String flag) {
    return Card(
      color: AppTheme.cardBg,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Colors.white12),
      ),
      child: ListTile(
        leading: Text(flag, style: const TextStyle(fontSize: 28)),
        title: Text(title, style: const TextStyle(color: Colors.white70)),
        trailing: Text(
          value.toStringAsFixed(2),
          style: const TextStyle(
            color: AppTheme.gold,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}