import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../models/portfolio.dart';
import '../../models/ai_report.dart';
import '../fund_detail/fund_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _api = ApiService();
  WalletSummary? _wallet;
  MarketOverview? _market;
  List<AiReport> _reports = [];
  bool _loading = true;
  String? _error;

  final _currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);
  final _percentFormat = NumberFormat('+#,##0.00;-#,##0.00', 'tr_TR');

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    final walletResp = await _api.getWallet();
    final marketResp = await _api.getMarketOverview();
    final reportsResp = await _api.getLatestReports(limit: 3);

    setState(() {
      if (walletResp.containsKey('total_value')) {
        _wallet = WalletSummary.fromJson(walletResp);
      }
      if (marketResp.containsKey('usd_try')) {
        _market = MarketOverview.fromJson(marketResp);
      }
      if (reportsResp.containsKey('reports')) {
        _reports = (reportsResp['reports'] as List)
            .map((e) => AiReport.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fon Cuzdanim'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildTotalCard(),
                      const SizedBox(height: 16),
                      _buildMarketCard(),
                      const SizedBox(height: 16),
                      ..._buildWalletFunds(),
                      const SizedBox(height: 16),
                      _buildAiReportCard(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildTotalCard() {
    final total = _wallet?.totalValue ?? 0;
    final gain = _wallet?.totalGain ?? 0;
    final gainPct = _wallet?.gainPct ?? 0;
    final isPositive = gain >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOPLAM PORTFOY',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _currencyFormat.format(total),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0A7C5A),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  isPositive ? Icons.trending_up : Icons.trending_down,
                  color: isPositive ? Colors.green : Colors.red,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_currencyFormat.format(gain)} (${_percentFormat.format(gainPct)}%)',
                  style: TextStyle(
                    color: isPositive ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${_wallet?.fundCount ?? 0} fon | Toplam maliyet: ${_currencyFormat.format(_wallet?.totalCost ?? 0)}',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarketCard() {
    if (_market == null) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.trending_up, size: 18, color: Color(0xFF0A7C5A)),
                const SizedBox(width: 8),
                Text(
                  'Piyasa Ozeti',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _marketItem('USD/TRY', _market!.usdTry, '₺')),
                Expanded(child: _marketItem('EUR/TRY', _market!.eurTry, '₺')),
                Expanded(child: _marketItem('Altin/gr', _market!.goldGram, '₺')),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _marketItem('Faiz', _market!.tcmbPolicyRate, '%')),
                Expanded(child: _marketItem('Enflasyon', _market!.inflationYoy, '%')),
                Expanded(child: _marketItem('Reel', _market!.realRate, '%')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _marketItem(String label, double value, String symbol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        Text(
          '$symbol${value.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildWalletFunds() {
    if (_wallet == null || _wallet!.funds.isEmpty) {
      return [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(Icons.account_balance_wallet, size: 48, color: Colors.grey[400]),
                const SizedBox(height: 12),
                const Text('Cuzdanda fon yok'),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, '/explore'),
                  child: const Text('Fon Kesfet'),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Fonlarim (${_wallet!.funds.length})',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      const SizedBox(height: 8),
      ..._wallet!.funds.map((f) => _buildFundCard(f)),
    ];
  }

  Widget _buildFundCard(WalletFund fund) {
    final isPositive = fund.gain >= 0;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FundDetailScreen(fundCode: fund.fundCode),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF0A7C5A).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    fund.fundCode,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0A7C5A),
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fund.fundName.isNotEmpty ? fund.fundName : fund.fundCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${fund.units.toStringAsFixed(0)} adet | ${_currencyFormat.format(fund.currentValue)}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fund.fundCode,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    '${_percentFormat.format(fund.gainPct)}%',
                    style: TextStyle(
                      color: isPositive ? Colors.green : Colors.red,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAiReportCard() {
    if (_reports.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(Icons.smart_toy, size: 40, color: Colors.grey[400]),
              const SizedBox(height: 12),
              const Text('Henüz AI raporu yok'),
              const SizedBox(height: 4),
              Text(
                'AI raporlari haftalik ve aylik otomatik olusur',
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final latest = _reports.first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.smart_toy, color: Color(0xFF0A7C5A)),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${latest.icon} ${latest.typeLabel} AI Raporu',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              latest.content.length > 200
                  ? '${latest.content.substring(0, 200)}...'
                  : latest.content,
              style: TextStyle(fontSize: 14, color: Colors.grey[700], height: 1.5),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () {},
                child: const Text('Raporun Tamamini Oku →'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
