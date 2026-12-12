import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../models/ai_report.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _api = ApiService();
  MarketOverview? _market;
  Map<String, int> _categories = {};
  List<dynamic> _topFunds = [];
  bool _loading = true;
  String _selectedPeriod = '1M';

  final _pctFormat = NumberFormat('+#,##0.00;-#,##0.00', 'tr_TR');
  final _currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    final marketResp = await _api.getMarketOverview();
    final catResp = await _api.getCategories();
    final topResp = await _api.getTopFunds(period: _selectedPeriod, limit: 10);

    setState(() {
      if (marketResp.containsKey('usd_try')) {
        _market = MarketOverview.fromJson(marketResp);
      }
      if (catResp.containsKey('categories')) {
        _categories = Map<String, int>.from(catResp['categories']);
      }
      if (topResp.containsKey('funds')) {
        _topFunds = topResp['funds'] as List;
      }
      _loading = false;
    });
  }

  Future<void> _changePeriod(String period) async {
    setState(() => _selectedPeriod = period);
    final topResp = await _api.getTopFunds(period: period, limit: 10);
    setState(() {
      if (topResp.containsKey('funds')) {
        _topFunds = topResp['funds'] as List;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Piyasa'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildMacroCard(),
                  const SizedBox(height: 16),
                  _buildCategoriesCard(),
                  const SizedBox(height: 16),
                  _buildTopFundsCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildMacroCard() {
    if (_market == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Makro Ekonomik Gostergeler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _macroRow('USD/TRY', _market!.usdTry, '₺'),
            _macroRow('EUR/TRY', _market!.eurTry, '₺'),
            _macroRow('GBP/TRY', _market!.gbpTry, '₺'),
            _macroRow('Altin (gram)', _market!.goldGram, '₺', change: _market!.goldChangePct),
            _macroRow('BIST 100', _market!.bist100, '', change: _market!.bist100ChangePct),
            const Divider(height: 24),
            _macroRow('TCMB Politika Faizi', _market!.tcmbPolicyRate, '%'),
            _macroRow('Enflasyon (Yillik)', _market!.inflationYoy, '%'),
            _macroRow('Reel Faiz', _market!.realRate, '%'),
          ],
        ),
      ),
    );
  }

  Widget _macroRow(String label, double value, String symbol, {double? change}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 15, color: Colors.grey[800])),
          Row(
            children: [
              Text(
                '$symbol${value.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              if (change != null) ...[
                const SizedBox(width: 8),
                Text(
                  '${_pctFormat.format(change)}%',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: change >= 0 ? Colors.green : Colors.red,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Katilim Fonu Kategorileri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.entries.map((e) {
                final label = _categoryLabel(e.key);
                return Chip(
                  label: Text('$label: ${e.value}'),
                  backgroundColor: const Color(0xFF0A7C5A).withValues(alpha: 0.1),
                  labelStyle: const TextStyle(color: Color(0xFF0A7C5A), fontWeight: FontWeight.w600),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopFundsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('En Iyi Fonlar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                _buildPeriodSelector(),
              ],
            ),
            const SizedBox(height: 12),
            if (_topFunds.isEmpty)
              const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Veri yukleniyor...')))
            else
              ..._topFunds.asMap().entries.map((e) => _buildTopFundRow(e.key + 1, e.value)),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return DropdownButton<String>(
      value: _selectedPeriod,
      underline: const SizedBox(),
      isDense: true,
      items: const [
        DropdownMenuItem(value: '1W', child: Text('1 Hafta')),
        DropdownMenuItem(value: '1M', child: Text('1 Ay')),
        DropdownMenuItem(value: '3M', child: Text('3 Ay')),
        DropdownMenuItem(value: '6M', child: Text('6 Ay')),
        DropdownMenuItem(value: '1Y', child: Text('1 Yil')),
      ],
      onChanged: (val) => _changePeriod(val!),
    );
  }

  Widget _buildTopFundRow(int rank, dynamic fund) {
    final code = fund['code'] ?? '';
    final name = fund['name'] ?? '';
    final ret = (fund['return_pct'] ?? 0).toDouble();
    final isPositive = ret >= 0;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: rank <= 3 ? const Color(0xFF0A7C5A) : Colors.grey[300],
        child: Text(
          '$rank',
          style: TextStyle(
            color: rank <= 3 ? Colors.white : Colors.grey[700],
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        '$code - ${name.length > 30 ? '${name.substring(0, 30)}...' : name}',
        style: const TextStyle(fontSize: 14),
      ),
      trailing: Text(
        '${_pctFormat.format(ret)}%',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: isPositive ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  String _categoryLabel(String key) {
    const labels = {
      'para_piyasasi': 'Para Piyasasi',
      'borclanma': 'Borclanma',
      'hisse': 'Hisse',
      'altin': 'Altin',
      'doviz': 'Doviz',
      'yabanci': 'Yabanci',
      'karma': 'Karma',
      'diger': 'Diger',
    };
    return labels[key] ?? key;
  }
}
