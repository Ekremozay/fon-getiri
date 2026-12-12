import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import '../../models/fund.dart';

class FundDetailScreen extends StatefulWidget {
  final String fundCode;

  const FundDetailScreen({super.key, required this.fundCode});

  @override
  State<FundDetailScreen> createState() => _FundDetailScreenState();
}

class _FundDetailScreenState extends State<FundDetailScreen> {
  final _api = ApiService();
  FundDetail? _detail;
  List<FundHistoryPoint> _history = [];
  Map<String, dynamic>? _score;
  bool _loading = true;
  int _selectedDays = 30;

  final _currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 4);
  final _pctFormat = NumberFormat('+#,##0.00;-#,##0.00', 'tr_TR');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    final detailResp = await _api.getFundDetail(widget.fundCode);
    final historyResp = await _api.getFundHistory(widget.fundCode, days: _selectedDays);
    final scoreResp = await _api.getFundScore(widget.fundCode);

    setState(() {
      if (detailResp.containsKey('code')) {
        _detail = FundDetail.fromJson(detailResp);
      }
      if (historyResp.containsKey('history')) {
        _history = (historyResp['history'] as List)
            .map((e) => FundHistoryPoint.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (!scoreResp.containsKey('error')) {
        _score = scoreResp;
      }
      _loading = false;
    });
  }

  Future<void> _changePeriod(int days) async {
    setState(() => _selectedDays = days);
    final historyResp = await _api.getFundHistory(widget.fundCode, days: days);
    setState(() {
      if (historyResp.containsKey('history')) {
        _history = (historyResp['history'] as List)
            .map((e) => FundHistoryPoint.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_detail?.code ?? widget.fundCode),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_add_outlined),
            onPressed: () => _showAddToWalletDialog(context),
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
                  _buildHeaderCard(),
                  const SizedBox(height: 16),
                  _buildReturnsCard(),
                  const SizedBox(height: 16),
                  _buildChartCard(),
                  const SizedBox(height: 16),
                  if (_score != null) _buildScoreCard(),
                  const SizedBox(height: 16),
                  _buildInfoCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A7C5A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _detail?.code ?? '',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _detail?.name ?? '',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Guncel Fiyat', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    Text(
                      _currencyFormat.format(_detail?.price ?? 0),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0A7C5A)),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Kategori', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                    Text(
                      _detail?.categoryLabel ?? '',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReturnsCard() {
    final returns = _detail?.returns ?? {};
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Getiriler', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                _returnItem('1 Hafta', returns['7d']),
                _returnItem('1 Ay', returns['30d']),
                _returnItem('3 Ay', returns['90d']),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _returnItem('6 Ay', returns['180d']),
                _returnItem('1 Yil', returns['365d']),
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _returnItem(String label, dynamic value) {
    final pct = value?.toDouble();
    final isPositive = (pct ?? 0) >= 0;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          Text(
            pct != null ? '${_pctFormat.format(pct)}%' : '-',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isPositive ? Colors.green : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Fiyat Grafisi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                _buildPeriodSelector(),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: _history.length < 2
                  ? const Center(child: Text('Grafik verisi yok'))
                  : LineChart(_buildLineChartData()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [7, 30, 90, 180, 365].map((days) {
        final isSelected = _selectedDays == days;
        final label = days < 30 ? '${days}G' : days < 365 ? '${days ~/ 30}A' : '1Y';
        return Padding(
          padding: const EdgeInsets.only(left: 4),
          child: GestureDetector(
            onTap: () => _changePeriod(days),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF0A7C5A) : Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected ? Colors.white : Colors.grey[700],
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  LineChartData _buildLineChartData() {
    if (_history.isEmpty) return LineChartData();

    final prices = _history.map((h) => h.price).toList();
    final minPrice = prices.reduce((a, b) => a < b ? a : b);
    final maxPrice = prices.reduce((a, b) => a > b ? a : b);
    final range = maxPrice - minPrice;

    return LineChartData(
      gridData: const FlGridData(show: false),
      titlesData: const FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: _history.asMap().entries.map((e) {
            return FlSpot(e.key.toDouble(), e.value.price);
          }).toList(),
          isCurved: true,
          color: const Color(0xFF0A7C5A),
          barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF0A7C5A).withValues(alpha: 0.1),
          ),
        ),
      ],
      minY: minPrice - range * 0.1,
      maxY: maxPrice + range * 0.1,
    );
  }

  Widget _buildScoreCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('AI Fon Skoru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                _scoreItem('Performans', _score?['performance']),
                _scoreItem('Risk', _score?['risk']),
                _scoreItem('Istikrar', _score?['consistency']),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _scoreItem('Boyut', _score?['size']),
                _scoreItem('Genel', _score?['overall']),
                const Expanded(child: SizedBox()),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _scoreItem(String label, dynamic value) {
    final v = value?.toDouble() ?? 0;
    final color = v >= 7 ? Colors.green : v >= 5 ? Colors.orange : Colors.red;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          Row(
            children: [
              Text(
                v.toStringAsFixed(1),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
              ),
              Text('/10', style: TextStyle(fontSize: 12, color: Colors.grey[500])),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Fon Bilgileri', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _infoRow('Portfoy Buyuklugu', _formatSize(_detail?.portfolioSize ?? 0)),
            _infoRow('Yatirimci Sayisi', '${_detail?.investorCount ?? 0}'),
            _infoRow('Kategori', _detail?.categoryLabel ?? '-'),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  String _formatSize(double size) {
    if (size >= 1e9) return '${(size / 1e9).toStringAsFixed(2)} Milyar TL';
    if (size >= 1e6) return '${(size / 1e6).toStringAsFixed(2)} Milyon TL';
    return '${size.toStringAsFixed(0)} TL';
  }

  void _showAddToWalletDialog(BuildContext context) {
    final unitsController = TextEditingController();
    final costController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${widget.fundCode} - Cuzdana Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: unitsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kac adet aldiniz?',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: costController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Ortalama alis maliyeti (TL)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Iptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final units = double.tryParse(unitsController.text) ?? 0;
              final cost = double.tryParse(costController.text) ?? 0;
              await _api.addFundToWallet(widget.fundCode, units, cost);
              if (ctx.mounted) Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$widget.fundCode cuzdana eklendi')),
              );
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }
}
