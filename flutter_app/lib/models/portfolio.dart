class WalletFund {
  final String fundCode;
  final double units;
  final double avgCost;
  final int isFavorite;
  final double currentPrice;
  final String fundName;
  final double currentValue;
  final double totalCost;
  final double gain;
  final double gainPct;

  WalletFund({
    required this.fundCode,
    required this.units,
    required this.avgCost,
    required this.isFavorite,
    required this.currentPrice,
    required this.fundName,
    required this.currentValue,
    required this.totalCost,
    required this.gain,
    required this.gainPct,
  });

  factory WalletFund.fromJson(Map<String, dynamic> json) {
    return WalletFund(
      fundCode: json['fund_code'] ?? '',
      units: (json['units'] ?? 0).toDouble(),
      avgCost: (json['avg_cost'] ?? 0).toDouble(),
      isFavorite: json['is_favorite'] ?? 0,
      currentPrice: (json['current_price'] ?? 0).toDouble(),
      fundName: json['fund_name'] ?? '',
      currentValue: (json['current_value'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      gain: (json['gain'] ?? 0).toDouble(),
      gainPct: (json['gain_pct'] ?? 0).toDouble(),
    );
  }
}

class WalletSummary {
  final double totalValue;
  final double totalCost;
  final double totalGain;
  final double gainPct;
  final int fundCount;
  final List<WalletFund> funds;

  WalletSummary({
    required this.totalValue,
    required this.totalCost,
    required this.totalGain,
    required this.gainPct,
    required this.fundCount,
    required this.funds,
  });

  factory WalletSummary.fromJson(Map<String, dynamic> json) {
    return WalletSummary(
      totalValue: (json['total_value'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      totalGain: (json['total_gain'] ?? 0).toDouble(),
      gainPct: (json['gain_pct'] ?? 0).toDouble(),
      fundCount: json['fund_count'] ?? 0,
      funds: (json['funds'] as List? ?? [])
          .map((e) => WalletFund.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Contribution {
  final int id;
  final String fundCode;
  final String date;
  final double amountTl;
  final String note;

  Contribution({
    required this.id,
    required this.fundCode,
    required this.date,
    required this.amountTl,
    required this.note,
  });

  factory Contribution.fromJson(Map<String, dynamic> json) {
    return Contribution(
      id: json['id'] ?? 0,
      fundCode: json['fund_code'] ?? '',
      date: json['date'] ?? '',
      amountTl: (json['amount_tl'] ?? 0).toDouble(),
      note: json['note'] ?? '',
    );
  }
}
