class BusinessChatFormatter {
  const BusinessChatFormatter._();

  static String format({
    required String businessType,
    required String location,
    required String query,
    required String raw,
  }) {
    final business = businessType.toLowerCase();
    final q = query.toLowerCase().trim();

    final formatted = _formatStructuredAnswer(
      business: business,
      location: location,
      query: q,
    );
    if (formatted != null) {
      return formatted;
    }

    return _cleanup(raw);
  }

  static String? _formatStructuredAnswer({
    required String business,
    required String location,
    required String query,
  }) {
    if (_isSalon(business)) {
      return _formatSalon(query, location);
    }
    if (_isPanipuri(business)) {
      return _formatPanipuri(query, location);
    }
    if (_isXerox(business)) {
      return _formatXerox(query, location);
    }
    if (_isJewelry(business)) {
      return _formatJewelry(query, location);
    }
    if (_isCafe(business)) {
      return _formatCafe(query, location);
    }
    return _formatGenericBusiness(query, location);
  }

  static bool _isSalon(String business) =>
      business.contains('salon') ||
      business.contains('parlour') ||
      business.contains('parlor');

  static bool _isPanipuri(String business) =>
      business.contains('panipuri') ||
      business.contains('pani puri') ||
      business.contains('golgappa') ||
      business.contains('chaat');

  static bool _isXerox(String business) =>
      business.contains('xerox') ||
      business.contains('print') ||
      business.contains('photocopy');

  static bool _isJewelry(String business) =>
      business.contains('jewelry') ||
      business.contains('jewellery') ||
      business.contains('gold') ||
      business.contains('silver');

  static bool _isCafe(String business) =>
      business.contains('cafe') ||
      business.contains('coffee') ||
      business.contains('tea') ||
      business.contains('restaurant');

  static String? _formatSalon(String q, String location) {
    if (q.contains('minimum price') && q.contains('haircut')) {
      return 'Haircut - ₹100';
    }
    if (_asksPriceList(q) || q.contains('all service')) {
      return 'Haircut - ₹150\nBeard - ₹50\nHaircut + Beard - ₹200';
    }
    if (q.contains('beard') || q.contains('bread')) {
      return 'Beard - ₹50';
    }
    if (q.contains('haircut') && (q.contains('beard') || q.contains('bread'))) {
      return 'Haircut + Beard - ₹200';
    }
    if (q.contains('haircut')) {
      return 'Haircut - ₹150';
    }
    if (_asksBestLocation(q)) {
      if (location.toLowerCase().contains('ahmedabad')) {
        return 'Sindhu Bhavan Road, Vastrapur, Prahlad Nagar';
      }
      return 'Main road, premium residential area, market road';
    }
    if (_asksDailyProfit(q)) {
      return '₹1,500 - ₹2,000/day\nProfit margin: 10% - 18%';
    }
    if (_asksFixedExpenses(q)) {
      return '₹8,000 - ₹15,000/month (rent, electricity, products, helper)';
    }
    if (_asksStockFirst(q) || _asksMostSelling(q)) {
      return '| Item name | Price | Rank | Daily demand |\n|---|---|---|---|\n| Haircut | ₹150 | 1 | 12-20/day |\n| Beard | ₹50 | 2 | 8-15/day |\n| Haircut + Beard | ₹200 | 3 | 6-10/day |';
    }
    return null;
  }

  static String? _formatPanipuri(String q, String location) {
    if (_asksPriceList(q) || q.contains('all item') || q.contains('all service')) {
      return 'Panipuri - ₹20\nDahi Puri - ₹30\nBhel - ₹30';
    }
    if (q.contains('minimum price') && q.contains('pani')) {
      return 'Panipuri - ₹20';
    }
    if (q.contains('raw material')) {
      return '₹300 - ₹700/day';
    }
    if (_asksBestLocation(q)) {
      if (location.toLowerCase().contains('ahmedabad')) {
        return 'Law Garden, Sindhu Bhavan Road, University area';
      }
      return 'Market area, school zone, evening food street';
    }
    if (_asksDailyProfit(q)) {
      return '₹1,500 - ₹3,000/day\nProfit margin: 15% - 25%';
    }
    if (_asksFixedExpenses(q)) {
      return '₹8,000 - ₹15,000/month (rent, gas, water, electricity)';
    }
    if (_asksStockFirst(q) || _asksMostSelling(q)) {
      return '| Item name | Price | Rank | Daily demand |\n|---|---|---|---|\n| Panipuri | ₹20 | 1 | 80-120/day |\n| Dahi Puri | ₹30 | 2 | 25-40/day |\n| Bhel | ₹30 | 3 | 20-35/day |';
    }
    return null;
  }

  static String? _formatXerox(String q, String location) {
    if (_asksPriceList(q) || q.contains('all service')) {
      return 'Xerox - ₹2/page\nColor Print - ₹10/page\nLamination - ₹30';
    }
    if (_asksBestLocation(q)) {
      if (location.toLowerCase().contains('ahmedabad')) {
        return 'Near colleges, courts, coaching classes';
      }
      return 'Near college, office area, court, coaching centre';
    }
    if (_asksDailyProfit(q)) {
      return '₹800 - ₹1,500/day\nProfit margin: 12% - 20%';
    }
    if (_asksFixedExpenses(q)) {
      return '₹10,000 - ₹20,000/month (rent, toner, paper, electricity)';
    }
    if (_asksStockFirst(q) || _asksMostSelling(q)) {
      return '| Item name | Price | Rank | Daily demand |\n|---|---|---|---|\n| Xerox | ₹2/page | 1 | 150-300/day |\n| Color Print | ₹10/page | 2 | 20-40/day |\n| Lamination | ₹30 | 3 | 8-15/day |';
    }
    return null;
  }

  static String? _formatJewelry(String q, String location) {
    if (_asksPriceList(q) || q.contains('all item')) {
      return 'Silver Ring - ₹500\nBracelet - ₹1,500\nGold Chain - ₹25,000+';
    }
    if (_asksBestLocation(q)) {
      if (location.toLowerCase().contains('ahmedabad')) {
        return 'CG Road, Manek Chowk, Satellite';
      }
      return 'Main jewellery market, high-income area, wedding market zone';
    }
    if (_asksDailyProfit(q)) {
      return '₹3,000 - ₹8,000/day\nProfit margin: 8% - 15%';
    }
    if (_asksStockFirst(q) || _asksMostSelling(q)) {
      return '| Item name | Price | Rank | Daily demand |\n|---|---|---|---|\n| Silver Ring | ₹500 | 1 | 5-10/day |\n| Bracelet | ₹1,500 | 2 | 3-6/day |\n| Gold Chain | ₹25,000+ | 3 | 1-3/day |';
    }
    return null;
  }

  static String? _formatCafe(String q, String location) {
    if (_asksPriceList(q) || q.contains('menu')) {
      return 'Tea - ₹20\nCoffee - ₹40\nSandwich - ₹80';
    }
    if (_asksBestLocation(q)) {
      if (location.toLowerCase().contains('ahmedabad')) {
        return 'Sindhu Bhavan Road, CG Road, Vastrapur';
      }
      return 'College road, office area, premium main road';
    }
    if (_asksDailyProfit(q)) {
      return '₹2,000 - ₹4,000/day\nProfit margin: 12% - 20%';
    }
    if (_asksStockFirst(q) || _asksMostSelling(q)) {
      return '| Item name | Price | Rank | Daily demand |\n|---|---|---|---|\n| Tea | ₹20 | 1 | 60-100/day |\n| Coffee | ₹40 | 2 | 30-50/day |\n| Sandwich | ₹80 | 3 | 20-35/day |';
    }
    return null;
  }

  static String? _formatGenericBusiness(String q, String location) {
    if (_asksBestLocation(q)) {
      if (location.toLowerCase().contains('ahmedabad')) {
        return 'Sindhu Bhavan Road, Prahlad Nagar, Vastrapur';
      }
      return 'Main road, market area, residential commercial zone';
    }
    if (_asksDailyProfit(q)) {
      return '₹1,500 - ₹3,000/day\nProfit margin: 10% - 18%';
    }
    if (_asksFixedExpenses(q)) {
      return '₹8,000 - ₹20,000/month';
    }
    return null;
  }

  static bool _asksPriceList(String q) =>
      q.contains('price list') ||
      q.contains('rate list') ||
      q.contains('all price') ||
      q.contains('service price') ||
      q.contains('menu price');

  static bool _asksBestLocation(String q) =>
      q.contains('best location') || q.contains('which location');

  static bool _asksDailyProfit(String q) =>
      q.contains('profit per day') ||
      q.contains('daily profit') ||
      q.contains('per day profit');

  static bool _asksFixedExpenses(String q) =>
      q.contains('fixed expense') || q.contains('monthly expense');

  static bool _asksStockFirst(String q) =>
      q.contains('stock first') || q.contains('order first');

  static bool _asksMostSelling(String q) =>
      q.contains('sell most') ||
      q.contains('most user buy') ||
      q.contains('popular item') ||
      q.contains('best selling');

  static String _cleanup(String raw) {
    final normalized = raw
        .replaceAll(RegExp(r'\[From:[^\]]+\]'), '')
        .replaceAll('•', '\n')
        .replaceAll('|', '|')
        .trim();
    final lines = normalized
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (lines.length <= 2) {
      return lines.join('\n');
    }
    return lines.take(2).join('\n');
  }
}
