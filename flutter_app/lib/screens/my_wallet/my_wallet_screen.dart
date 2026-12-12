import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api_service.dart';
import '../../models/portfolio.dart';

class MyWalletScreen extends StatefulWidget {
  const MyWalletScreen({super.key});

  @override
  State<MyWalletScreen> createState() => _MyWalletScreenState();
}

class _MyWalletScreenState extends State<MyWalletScreen> {
  final _api = ApiService();
  WalletSummary? _wallet;
  List<Contribution> _contributions = [];
  List<dynamic> _projections = [];
  bool _loading = true;

  double _initialAmount = 64000;
  double _monthlyContribution = 27000;
  double _annualPct = 48;

  final _currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0);
  final _pctFormat = NumberFormat('+#,##0.00;-#,##0.00', 'tr_TR');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    final walletResp = await _api.getWallet();
    final contribResp = await _api.getContributions();
    final projResp = await _api.getMultiPeriod(
      initial: _initialAmount,
      monthly: _monthlyContribution,
      annualPct: _annualPct,
    );

    setState(() {
      if (walletResp.containsKey('total_value')) {
        _wallet = WalletSummary.fromJson(walletResp);
      }
      if (contribResp.containsKey('contributions')) {
        _contributions = (contribResp['contributions'] as List)
            .map((e) => Contribution.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      if (projResp.containsKey('projections')) {
        _projections = projResp['projections'] as List;
      }
      _loading = false;
    });
  }

  Future<void> _updateProjection() async {
    final projResp = await _api.getMultiPeriod(
      initial: _initialAmount,
      monthly: _monthlyContribution,
      annualPct: _annualPct,
    );
    setState(() {
      if (projResp.containsKey('projections')) {
        _projections = projResp['projections'] as List;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuzdanim'),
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
                  _buildSummaryCard(),
                  const SizedBox(height: 16),
                  _buildProjectionSettingsCard(),
                  const SizedBox(height: 16),
                  _buildProjectionCard(),
                  const SizedBox(height: 16),
                  _buildContributionsCard(),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PORTFOY DEGERI', style: TextStyle(fontSize: 13, color: Colors.grey[600], fontWeight: FontWeight.w600, letterSpacing: 1)),
            const SizedBox(height: 8),
            Text(
              _currencyFormat.format(_wallet?.totalValue ?? 0),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0A7C5A)),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _summaryItem('Toplam Maliyet', _currencyFormat.format(_wallet?.totalCost ?? 0)),
                _summaryItem('Toplam Kazanc', _currencyFormat.format(_wallet?.totalGain ?? 0)),
                _summaryItem('Getiri %', '${_pctFormat.format(_wallet?.gainPct ?? 0)}%'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Colors.grey[600])),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildProjectionSettingsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Birikim Projeksiyonu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _sliderRow(
              'Baslangic Tutari',
              _initialAmount,
              0,
              500000,
              1000,
              (v) => setState(() => _initialAmount = v),
            ),
            _sliderRow(
              'Aylik Ekleme',
              _monthlyContribution,
              0,
              100000,
              500,
              (v) => setState(() => _monthlyContribution = v),
            ),
            _sliderRow(
              'Yillik Getiri %',
              _annualPct,
              0,
              100,
              1,
              (v) => setState(() => _annualPct = v),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _updateProjection,
                child: const Text('Projeksiyonu Guncelle'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sliderRow(String label, double value, double min, double max, double step, Function(double) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: TextStyle(fontSize: 14, color: Colors.grey[700])),
              Text(
                label.contains('Getiri') ? '%${value.toStringAsFixed(0)}' : _currencyFormat.format(value),
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0A7C5A)),
              ),
            ],
          ),
          Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) / step).round(),
            activeColor: const Color(0xFF0A7C5A),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildProjectionCard() {
    if (_projections.isEmpty) return const SizedBox.shrink();

    final maxValue = (_projections.last['final_balance'] as num).toDouble();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Gelecek Projeksiyonu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: true, drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= _projections.length) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              _projections[idx]['label'],
                              style: const TextStyle(fontSize: 10),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _projections.asMap().entries.map((e) {
                        return FlSpot(e.key.toDouble(), (e.value['final_balance'] as num).toDouble());
                      }).toList(),
                      isCurved: true,
                      color: const Color(0xFF0A7C5A),
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: const Color(0xFF0A7C5A).withValues(alpha: 0.1),
                      ),
                    ),
                  ],
                  minY: 0,
                  maxY: maxValue * 1.1,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ..._projections.map((p) => _projectionRow(p)),
          ],
        ),
      ),
    );
  }

  Widget _projectionRow(dynamic p) {
    final balance = (p['final_balance'] as num).toDouble();
    final contributed = (p['total_contributed'] as num).toDouble();
    final gain = (p['total_gain'] as num).toDouble();

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(p['label'], style: const TextStyle(fontSize: 15)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _currencyFormat.format(balance),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0A7C5A)),
              ),
              Text(
                '+${_currencyFormat.format(gain)}',
                style: TextStyle(fontSize: 12, color: Colors.green[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContributionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ekleme Gecmisi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton(
                  onPressed: () => _showAddContributionDialog(context),
                  child: const Text('+ Ekle'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_contributions.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Henutz ekleme yok', style: TextStyle(color: Colors.grey[500])),
                ),
              )
            else
              ..._contributions.map((c) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.add_circle, color: Color(0xFF0A7C5A)),
                    title: Text(_currencyFormat.format(c.amountTl)),
                    subtitle: Text('${c.fundCode} - ${c.date}'),
                  )),
          ],
        ),
      ),
    );
  }

  void _showAddContributionDialog(BuildContext context) {
    final amountController = TextEditingController();
    String fundCode = _wallet?.funds.first.fundCode ?? 'KLU';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Yeni Ekleme'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButton<String>(
                value: fundCode,
                items: (_wallet?.funds ?? [])
                    .map((f) => DropdownMenuItem(value: f.fundCode, child: Text(f.fundCode)))
                    .toList(),
                onChanged: (val) => setState(() => fundCode = val!),
              ),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Tutar (TL)',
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
                final amount = double.tryParse(amountController.text) ?? 0;
                if (amount > 0) {
                  await _api.addContribution(fundCode, amount, DateTime.now().toIso8601String().split('T')[0]);
                  if (ctx.mounted) Navigator.pop(ctx);
                  _loadData();
                }
              },
              child: const Text('Ekle'),
            ),
          ],
        ),
      ),
    );
  }
}
