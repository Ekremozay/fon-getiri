import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../services/api_service.dart';
import '../../models/ai_report.dart';

class AiReportsScreen extends StatefulWidget {
  const AiReportsScreen({super.key});

  @override
  State<AiReportsScreen> createState() => _AiReportsScreenState();
}

class _AiReportsScreenState extends State<AiReportsScreen> {
  final _api = ApiService();
  List<AiReport> _reports = [];
  bool _loading = true;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() => _loading = true);
    final resp = await _api.getLatestReports(limit: 20);
    setState(() {
      if (resp.containsKey('reports')) {
        _reports = (resp['reports'] as List)
            .map((e) => AiReport.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      _loading = false;
    });
  }

  Future<void> _generateReport(String type) async {
    setState(() => _generating = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(type == 'weekly' ? 'Haftalik rapor olusturuluyor...' : 'Aylik rapor olusturuluyor...')),
    );

    if (type == 'weekly') {
      await _api.generateWeeklyReport();
    } else {
      await _api.generateMonthlyReport();
    }

    setState(() => _generating = false);
    _loadReports();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Rapor olusturuldu!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Raporlar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadReports,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadReports,
              child: Column(
                children: [
                  _buildActionButtons(),
                  Expanded(
                    child: _reports.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _reports.length,
                            itemBuilder: (context, index) => _buildReportCard(_reports[index]),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _generating ? null : () => _generateReport('weekly'),
              icon: const Icon(Icons.calendar_view_week),
              label: const Text('Haftalik Rapor'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: _generating ? null : () => _generateReport('monthly'),
              icon: const Icon(Icons.calendar_month),
              label: const Text('Aylik Rapor'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.smart_toy, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text('Henüz AI raporu yok', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 8),
          Text(
            'Yukaridaki butonlarla rapor olusturabilirsin',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildReportCard(AiReport report) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _showReportDetail(report),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(report.icon, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${report.typeLabel} Rapor',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          report.date,
                          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                report.content.length > 150
                    ? '${report.content.substring(0, 150)}...'
                    : report.content,
                style: TextStyle(fontSize: 13, color: Colors.grey[700], height: 1.4),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showReportDetail(AiReport report) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReportDetailScreen(report: report),
      ),
    );
  }
}

class ReportDetailScreen extends StatelessWidget {
  final AiReport report;

  const ReportDetailScreen({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${report.icon} ${report.typeLabel} Rapor'),
      ),
      body: Markdown(
        data: report.content,
        padding: const EdgeInsets.all(16),
        styleSheet: MarkdownStyleSheet(
          h1: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF0A7C5A)),
          h2: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          h3: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          p: const TextStyle(fontSize: 15, height: 1.6),
          tableHead: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tableBody: const TextStyle(fontSize: 13),
        ),
      ),
    );
  }
}
