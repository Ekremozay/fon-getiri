import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String get _base => ApiConfig.apiBase;

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final resp = await http.get(
        Uri.parse('$_base$path'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(ApiConfig.timeout);
      return json.decode(resp.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body) async {
    try {
      final resp = await http.post(
        Uri.parse('$_base$path'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      ).timeout(ApiConfig.timeout);
      return json.decode(resp.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _delete(String path) async {
    try {
      final resp = await http.delete(
        Uri.parse('$_base$path'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(ApiConfig.timeout);
      return json.decode(resp.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> _put(String path, Map<String, dynamic> body) async {
    try {
      final resp = await http.put(
        Uri.parse('$_base$path'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      ).timeout(ApiConfig.timeout);
      return json.decode(resp.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> getWallet() => _get('/api/wallet');
  Future<Map<String, dynamic>> getWalletFunds() => _get('/api/wallet/funds');
  Future<Map<String, dynamic>> addFundToWallet(String code, double units, double avgCost) =>
      _post('/api/wallet/add', {'fund_code': code, 'units': units, 'avg_cost': avgCost});
  Future<Map<String, dynamic>> removeFundFromWallet(String code) => _delete('/api/wallet/$code');
  Future<Map<String, dynamic>> getContributions() => _get('/api/wallet/contributions');
  Future<Map<String, dynamic>> addContribution(String code, double amount, String date) =>
      _post('/api/wallet/contributions', {'fund_code': code, 'amount_tl': amount, 'date': date});

  Future<Map<String, dynamic>> getKatilimFunds({String? category}) =>
      _get('/api/funds/katilim${category != null ? '?category=$category' : ''}');
  Future<Map<String, dynamic>> getCategories() => _get('/api/funds/categories');
  Future<Map<String, dynamic>> getTopFunds({String period = '1M', String? category, int limit = 10}) {
    String path = '/api/funds/top?period=$period&limit=$limit';
    if (category != null) path += '&category=$category';
    return _get(path);
  }
  Future<Map<String, dynamic>> getFundDetail(String code) => _get('/api/funds/$code');
  Future<Map<String, dynamic>> getFundHistory(String code, {int days = 30}) =>
      _get('/api/funds/$code/history?days=$days');
  Future<Map<String, dynamic>> getFundScore(String code) => _get('/api/funds/$code/score');
  Future<Map<String, dynamic>> getFundBreakdown(String code) => _get('/api/funds/$code/breakdown');

  Future<Map<String, dynamic>> getMarketOverview() => _get('/api/market/overview');

  Future<Map<String, dynamic>> getMultiPeriod({double initial = 64000, double monthly = 27000, double annualPct = 48}) =>
      _get('/api/portfolio/multi-period?initial=$initial&monthly=$monthly&annual_pct=$annualPct');
  Future<Map<String, dynamic>> projectPortfolio({
    required double initial,
    required double monthly,
    double? annualPct,
    int months = 12,
    String? fundCode,
  }) => _post('/api/portfolio/project', {
        'initial_amount': initial,
        'monthly_contribution': monthly,
        'annual_return_pct': annualPct,
        'months': months,
        'fund_code': fundCode,
      });

  Future<Map<String, dynamic>> getLatestReports({int limit = 10}) =>
      _get('/api/recommendations/latest?limit=$limit');
  Future<Map<String, dynamic>> getReport(int id) => _get('/api/recommendations/$id');
  Future<Map<String, dynamic>> generateWeeklyReport() => _post('/api/recommendations/generate/weekly', {});
  Future<Map<String, dynamic>> generateMonthlyReport() => _post('/api/recommendations/generate/monthly', {});
}
