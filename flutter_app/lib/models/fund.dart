class Fund {
  final String code;
  final String name;
  final double price;
  final double portfolioSize;
  final int investorCount;
  final String category;

  Fund({
    required this.code,
    required this.name,
    required this.price,
    required this.portfolioSize,
    required this.investorCount,
    required this.category,
  });

  factory Fund.fromJson(Map<String, dynamic> json) {
    return Fund(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      portfolioSize: (json['portfolio_size'] ?? 0).toDouble(),
      investorCount: json['investor_count'] ?? 0,
      category: json['category'] ?? 'diger',
    );
  }

  String get categoryLabel {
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
    return labels[category] ?? 'Diger';
  }
}

class FundDetail {
  final String code;
  final String name;
  final double price;
  final double portfolioSize;
  final int investorCount;
  final String category;
  final Map<String, dynamic> returns;

  FundDetail({
    required this.code,
    required this.name,
    required this.price,
    required this.portfolioSize,
    required this.investorCount,
    required this.category,
    required this.returns,
  });

  factory FundDetail.fromJson(Map<String, dynamic> json) {
    return FundDetail(
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      portfolioSize: (json['portfolio_size'] ?? 0).toDouble(),
      investorCount: json['investor_count'] ?? 0,
      category: json['category'] ?? 'diger',
      returns: json['returns'] ?? {},
    );
  }

  String get categoryLabel {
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
    return labels[category] ?? 'Diger';
  }
}

class FundHistoryPoint {
  final String date;
  final double price;

  FundHistoryPoint({required this.date, required this.price});

  factory FundHistoryPoint.fromJson(Map<String, dynamic> json) {
    return FundHistoryPoint(
      date: json['date'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
    );
  }
}

class FundScore {
  final String fundCode;
  final double performance;
  final double risk;
  final double consistency;
  final double size;
  final double overall;
  final int? overallRank;
  final int? categoryRank;
  final double? returnPct;

  FundScore({
    required this.fundCode,
    required this.performance,
    required this.risk,
    required this.consistency,
    required this.size,
    required this.overall,
    this.overallRank,
    this.categoryRank,
    this.returnPct,
  });

  factory FundScore.fromJson(Map<String, dynamic> json) {
    return FundScore(
      fundCode: json['fund_code'] ?? '',
      performance: (json['performance'] ?? 0).toDouble(),
      risk: (json['risk'] ?? 0).toDouble(),
      consistency: (json['consistency'] ?? 0).toDouble(),
      size: (json['size'] ?? 0).toDouble(),
      overall: (json['overall'] ?? 0).toDouble(),
      overallRank: json['overall_rank'],
      categoryRank: json['category_rank'],
      returnPct: (json['return_pct'] ?? 0).toDouble(),
    );
  }
}
