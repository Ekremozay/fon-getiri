class AiReport {
  final int id;
  final String type;
  final String scope;
  final String date;
  final String content;
  final String? fundScoresJson;
  final String createdAt;

  AiReport({
    required this.id,
    required this.type,
    required this.scope,
    required this.date,
    required this.content,
    this.fundScoresJson,
    required this.createdAt,
  });

  factory AiReport.fromJson(Map<String, dynamic> json) {
    return AiReport(
      id: json['id'] ?? 0,
      type: json['type'] ?? '',
      scope: json['scope'] ?? '',
      date: json['date'] ?? '',
      content: json['content'] ?? '',
      fundScoresJson: json['fund_scores_json'],
      createdAt: json['created_at'] ?? '',
    );
  }

  String get typeLabel {
    if (type == 'weekly') return 'Haftalik';
    if (type == 'monthly') return 'Aylik';
    return type;
  }

  String get icon {
    if (type == 'weekly') return '📅';
    if (type == 'monthly') return '📊';
    return '📄';
  }
}

class MarketOverview {
  final String date;
  final double usdTry;
  final double eurTry;
  final double gbpTry;
  final double goldGram;
  final double goldChangePct;
  final double bist100;
  final double bist100ChangePct;
  final double tcmbPolicyRate;
  final double inflationYoy;
  final double realRate;

  MarketOverview({
    required this.date,
    required this.usdTry,
    required this.eurTry,
    required this.gbpTry,
    required this.goldGram,
    required this.goldChangePct,
    required this.bist100,
    required this.bist100ChangePct,
    required this.tcmbPolicyRate,
    required this.inflationYoy,
    required this.realRate,
  });

  factory MarketOverview.fromJson(Map<String, dynamic> json) {
    return MarketOverview(
      date: json['date'] ?? '',
      usdTry: (json['usd_try'] ?? 0).toDouble(),
      eurTry: (json['eur_try'] ?? 0).toDouble(),
      gbpTry: (json['gbp_try'] ?? 0).toDouble(),
      goldGram: (json['gold_gram'] ?? 0).toDouble(),
      goldChangePct: (json['gold_change_pct'] ?? 0).toDouble(),
      bist100: (json['bist100'] ?? 0).toDouble(),
      bist100ChangePct: (json['bist100_change_pct'] ?? 0).toDouble(),
      tcmbPolicyRate: (json['tcmb_policy_rate'] ?? 0).toDouble(),
      inflationYoy: (json['inflation_yoy'] ?? 0).toDouble(),
      realRate: (json['real_rate'] ?? 0).toDouble(),
    );
  }
}
