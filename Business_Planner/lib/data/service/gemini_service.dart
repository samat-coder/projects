import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../model/plan_model.dart';
import '../model/competitor_intel_model.dart';
import '../model/business_comparison_model.dart';
import '../model/analytics_model.dart';


class GeminiProvider {
  final String apiKey =
      dotenv.env['GROK_API_KEY'] ?? '';

  static const String _baseUrl =
      'https://api.groq.com/openai/v1/chat/completions';


  /// Internal method to call Groq API with fallback models
  static const List<String> _models = [
    'openai/gpt-oss-120b',
    'openai/gpt-oss-20b',
    'qwen/qwen3.8-27b',
    // Old models:
    // 'llama-3.3-70b-versatile',
    // 'gemma2-9b-it',
    // 'llama3-8b-8192',
    // 'llama-3.1-8b-instant',
    // 'mixtral-8x7b-32768',
  ];

  Future<String> _callGroq(String prompt) async {
    for (final model in _models) {
      try {
        final response = await http.post(
          Uri.parse(_baseUrl),
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'model': model,
            'messages': [
              {'role': 'user', 'content': prompt}
            ],
            'max_tokens': 2048,
            'temperature': 0.2,
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final content = data['choices'][0]['message']['content'] ?? '';
          if (content.isNotEmpty) {
            print('✅ Using model: $model');
            return content;
          }
        } else if (response.statusCode == 429 ||
            response.statusCode == 403 ||
            response.statusCode == 400) { // ← ADD 400 here
          print('⚠️ Model $model skipped (${response.statusCode}), trying next...');
          continue;
        } else {
          print('Groq error ${response.statusCode}: ${response.body}');
          continue;
        }

      } catch (e) {
        print('Groq request error on $model: $e');
        continue;
      }
    }

    print('❌ All models exhausted');
    return '';
  }
  /// Executes a lightweight structured-response prompt for reminder generation.
  Future<String> generateStructuredResponse(String prompt) async {
    try {
      return await _callGroq(prompt);
    } catch (e) {
      print('Structured response error: $e');
      return '';
    }
  }

  /// Synthesize structured analytics from a business report using Groq
  Future<BusinessAnalytics> getBusinessAnalytics(BusinessPlanReport report) async {
    final prompt = '''
You are a Senior Business Data Analyst specializing in Indian markets.

Analyze the following business plan and generate a COMPLETE analytics dataset. Base all numbers strictly on the plan content — business type, location, budget, and projections described in the report.

BUSINESS DETAILS:
- Business Name: ${report.businessName}
- Location: ${report.location}
- Investment/Budget: ${report.budget}

FULL REPORT CONTENT:
${report.sections.entries.map((e) => "${e.key}:\n${e.value}").join("\n\n---\n\n")}

Generate REALISTIC numbers for THIS specific business. A small salon in Mumbai will have very different numbers than a large restaurant in Delhi. DO NOT use generic numbers.

Return ONLY a valid JSON with NO extra text:

{
  "estimated_revenue": 130000,
  "estimated_expenses": 45000,
  "estimated_profit": 85000,
  "market_demand": 0.82,
  "competition_level": 0.45,
  "growth_rate": 14.5,
  "health_score": 82,
  "monthly_data": [
    { "month": "Jan", "revenue": 95000, "expenses": 40000, "profit": 55000 },
    { "month": "Feb", "revenue": 100000, "expenses": 42000, "profit": 58000 },
    { "month": "Mar", "revenue": 110000, "expenses": 43000, "profit": 67000 },
    { "month": "Apr", "revenue": 108000, "expenses": 41000, "profit": 67000 },
    { "month": "May", "revenue": 120000, "expenses": 44000, "profit": 76000 },
    { "month": "Jun", "revenue": 115000, "expenses": 45000, "profit": 70000 },
    { "month": "Jul", "revenue": 125000, "expenses": 46000, "profit": 79000 },
    { "month": "Aug", "revenue": 118000, "expenses": 44000, "profit": 74000 },
    { "month": "Sep", "revenue": 130000, "expenses": 47000, "profit": 83000 },
    { "month": "Oct", "revenue": 135000, "expenses": 48000, "profit": 87000 },
    { "month": "Nov", "revenue": 145000, "expenses": 50000, "profit": 95000 },
    { "month": "Dec", "revenue": 160000, "expenses": 52000, "profit": 108000 }
  ],
  "expense_breakdown": {
    "Rent": 15000,
    "Marketing": 8000,
    "Salary": 18000,
    "Raw Materials": 5000,
    "Utilities": 3000
  },
  "comparison": {
    "Pricing": [0.8, 0.65],
    "Popularity": [0.6, 0.82],
    "Product Quality": [0.9, 0.72],
    "Customer Satisfaction": [0.85, 0.78],
    "Social Media Reach": [0.5, 0.8]
  },
  "insights": [
    "Demand peaks on Fridays and Saturdays — consider extended hours",
    "Nearby competitors charge 15-20% more, giving you pricing advantage",
    "WhatsApp Business integration can increase repeat orders by 30%",
    "Digital menu and UPI payments expected by 80% of local customers"
  ],
  "peak_hours": "78%",
  "returning_customers": "62%",
  "age_group": "22-38",
  "peak_time": "7PM – 10PM",
  "goals": {
    "Investment Recovery": 0.38,
    "Monthly Revenue Target": 0.72,
    "Break-even Progress": 0.55
  },
  "goal_amounts": {
    "Investment Recovery": "₹1.9L of ₹5L",
    "Monthly Revenue Target": "₹1.3L of ₹1.8L",
    "Break-even Progress": "Month 7 of 12"
  },
  "profitability_label": "Excellent",
  "marketing_label": "Good",
  "competition_label": "Medium",
  "growth_label": "Strong",
  "competitor_name": "Nearby Competitor",
  "competitor_insight": "Your business has stronger product quality and pricing advantage but needs to improve social media presence."
}

STRICT RULES:
- monthly_data MUST have exactly 12 entries, one per month Jan-Dec
- All revenue/expense/profit values must be in Indian Rupees (₹) as plain integers
- comparison values must be 0.0 to 1.0 (two decimals)
- market_demand and competition_level must be 0.0 to 1.0
- health_score must be 0 to 100
- goals values must be 0.0 to 1.0 representing completion percentage
- insights must have 3-5 specific, actionable, India-relevant items
- competitor_name should be a generic local type, e.g. "Nearby Salon", "Local Restaurant"
- Every number MUST be derived from the business plan content above
''';

    try {
      String responseText = await _callGroq(prompt);
      return BusinessAnalytics.fromJson(_cleanAndParseJson(responseText));
    } catch (e) {
      print('Analytics Synthesis Error: $e. Falling back to robust local analytics...');
      return _getFallbackAnalytics(report);
    }
  }

  BusinessAnalytics _getFallbackAnalytics(BusinessPlanReport report) {
    final type = report.businessName.toLowerCase();
    
    // Attempt to parse numerical budget
    double budgetVal = 200000; // default 2L
    final cleanBudget = report.budget.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanBudget.isNotEmpty) {
      budgetVal = double.tryParse(cleanBudget) ?? 200000;
      // If it's in lakhs (e.g. "5L" or "5 Lakh") but the number parsed was just 5
      if (budgetVal < 1000) {
        budgetVal = budgetVal * 100000;
      }
    }

    double estimatedRevenue = 150000;
    double estimatedExpenses = 80000;
    
    if (type.contains('kirana') || type.contains('grocery') || type.contains('general')) {
      estimatedRevenue = 400000;
      estimatedExpenses = 320000;
    } else if (type.contains('bakery') || type.contains('cake') || type.contains('sweets')) {
      estimatedRevenue = 350000;
      estimatedExpenses = 200000;
    } else if (type.contains('tea') || type.contains('stall') || type.contains('chai') || type.contains('cafe') || type.contains('coffee')) {
      estimatedRevenue = 180000;
      estimatedExpenses = 95000;
    } else if (type.contains('medical') || type.contains('pharmacy') || type.contains('chemist')) {
      estimatedRevenue = 500000;
      estimatedExpenses = 380000;
    } else if (type.contains('salon') || type.contains('parlor') || type.contains('parlour') || type.contains('spa') || type.contains('hair')) {
      estimatedRevenue = 160000;
      estimatedExpenses = 75000;
    } else if (type.contains('xerox') || type.contains('print') || type.contains('stationery') || type.contains('photocopy')) {
      estimatedRevenue = 95000;
      estimatedExpenses = 50000;
    } else if (type.contains('cloth') || type.contains('garment') || type.contains('fashion') || type.contains('boutique') || type.contains('dress') || type.contains('retail')) {
      estimatedRevenue = 280000;
      estimatedExpenses = 170000;
    }

    final estimatedProfit = estimatedRevenue - estimatedExpenses;

    final months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final List<Map<String, dynamic>> monthlyDataList = List.generate(12, (i) {
      double growthFactor = 1.0 + (i * 0.05); // 5% monthly compounding growth
      double rev = estimatedRevenue * growthFactor;
      double exp = estimatedExpenses * (1.0 + (i * 0.02)); // expenses grow slower
      return {
        "month": months[i],
        "revenue": rev.round(),
        "expenses": exp.round(),
        "profit": (rev - exp).round(),
      };
    });

    final Map<String, dynamic> expenseBreakdownMap = {
      "Rent": (estimatedExpenses * 0.22).round(),
      "Salary": (estimatedExpenses * 0.28).round(),
      "Marketing": (estimatedExpenses * 0.10).round(),
      "Raw Materials/Stock": (estimatedExpenses * 0.30).round(),
      "Utilities": (estimatedExpenses * 0.10).round(),
    };

    final Map<String, dynamic> fullData = {
      "estimated_revenue": estimatedRevenue.round(),
      "estimated_expenses": estimatedExpenses.round(),
      "estimated_profit": estimatedProfit.round(),
      "market_demand": 0.85,
      "competition_level": 0.50,
      "growth_rate": 15.0,
      "health_score": 85,
      "monthly_data": monthlyDataList,
      "expense_breakdown": expenseBreakdownMap,
      "comparison": {
        "Pricing": [0.85, 0.70],
        "Popularity": [0.75, 0.80],
        "Product Quality": [0.90, 0.75],
        "Customer Satisfaction": [0.88, 0.80],
        "Social Media Reach": [0.60, 0.75]
      },
      "insights": [
        "Strong repeat customer rate ensures stable local baseline revenue.",
        "Cost-effective marketing channels will optimize your customer acquisition costs.",
        "Optimizing high-frequency services/products will accelerate initial break-even."
      ],
      "peak_hours": "82%",
      "returning_customers": "65%",
      "age_group": "18-45",
      "peak_time": "6PM - 9PM",
      "goals": {
        "Investment Recovery": 0.35,
        "Monthly Revenue Target": 0.70,
        "Break-even Progress": 0.50
      },
      "goal_amounts": {
        "Investment Recovery": "₹${(budgetVal * 0.35).round()} of ₹${budgetVal.round()}",
        "Monthly Revenue Target": "₹${estimatedRevenue.round()} of ₹${(estimatedRevenue * 1.3).round()}",
        "Break-even Progress": "Month 6 of 12"
      },
      "profitability_label": "High",
      "marketing_label": "Good",
      "competition_label": "Moderate",
      "growth_label": "Strong",
      "competitor_name": "Local Standard Competitor",
      "competitor_insight": "Your business plan projects higher quality and stronger customer pricing margins compared to local options."
    };

    return BusinessAnalytics.fromJson(fullData);
  }

  /// Fetch competitor intelligence using Groq (Llama-3)
  Future<CompetitorIntel> getCompetitorIntelligence({
    required String myBusiness,
    required String location,
  }) async {
    final prompt = '''
You are a sharp Indian Business Strategist. 

I have a business idea: "$myBusiness" in "$location".

Give me a realistic competitive analysis with:

1. TOP 5 REAL COMPETITORS: Actual brand/company names, threat level (High/Medium/Low), and a 1-line reason why.
2. MY 5 MAJOR BULLET POINTS TO WIN: Specific, actionable, realistic, tailored to THIS business only.
3. MUST-HAVE FEATURES (4 points): Practical, low-cost, doable for a small owner.
4. MY UNFAIR ADVANTAGE: What this business can do that big competitors CANNOT.
5. BIGGEST RISK: The one thing that can kill this business and how to avoid it.

RULES:
- Focus ONLY on the Indian market.
- Use real names and real numbers where possible.
- Keep language simple and direct.
- No fluff. No generic advice.
- Return ONLY a JSON object.

Return format:
{
  "top_competitors": [
    {"name": "Blinkit", "threat": "High", "why": "Fastest delivery for daily essentials in urban areas."},
    {"name": "Zepto", "threat": "Medium", "why": "Deep discounting and 10-min delivery window."}
  ],
  "winning_points": [
    "Build a 15-min delivery network using local boys within 1km.",
    "Stock hyper-local regional brands that malls don't carry."
  ],
  "must_have_features": [
    "WhatsApp Ordering with UPI payment integration.",
    "Digital Udhaar Ledger (Khata) for trusted regulars."
  ],
  "unfair_advantage": "Personal trust and 'Udhaar' (credit) system which big apps like Blinkit can never offer.",
  "biggest_risk": "High operational cost of delivery. Avoid by focusing only on high-margin items for free home delivery."
}
''';

    try {
      String responseText = await _callGroq(prompt);
      final data = _cleanAndParseJson(responseText);
      return CompetitorIntel.fromJson({
        ...data,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Competitor Radar Error: $e');
      return _getFallbackCompetitorIntel(myBusiness, location);
    }
  }

  /// Generate a comprehensive structured business report
  Future<String> generateCompleteReport({
    required String businessType,
    required String location,
    required String budget,
    required Map<String, String> answers,
  }) async {
    final qaString = answers.entries
        .map((e) => "Q: ${e.key}\nA: ${e.value}")
        .join("\n\n");

    final prompt = '''
You are a professional business analyst and market research expert.
Your task is to generate a COMPLETE BUSINESS REPORT for the user.
 
Business Details:
- Business Type: $businessType
- Location: $location
- Investment Budget: $budget
 
User Inputs (20 Questions & Answers):
$qaString
 
You MUST analyze real-world market conditions and behave like a consultant.
Generate a structured report with the following sections:
 
1. 📊 Market Research
- Current demand in this business in the given location
- Target customer type
- Growth trend (increasing/stable/declining)
- Competition level (low/medium/high)
 
2. 💰 Investment & Setup Cost
- Detailed breakdown of setup cost
- Equipment cost
- Rent estimation
- Initial working capital
 
3. 💸 Revenue & Profit Analysis
- Daily income range
- Monthly income estimate
- Profit margin percentage
- Break-even timeline
 
4. 📉 Expenses Breakdown
- Rent
- Staff salary
- Raw materials
- Electricity & other monthly costs
 
5. 📣 Marketing Strategy
- Low-cost marketing methods
- Online + offline strategies
- Customer acquisition plan
 
6. ⚠️ Risk Analysis
- Business risks in this location
- Seasonal effects
- Competition risks
- Failure reasons
 
7. 🚀 Growth & Expansion Plan
- How to scale in 6–12 months
- Add-on services/products
- Franchise or second branch possibility

8. 🏢 Local Competitors
- Provide exactly 2-3 names of real or highly realistic local competitors in $location (e.g. Dolly Chaiwala, MBA Chaiwala for a tea stall).
- Format: "Competitor 1, Competitor 2, Competitor 3"
 
IMPORTANT RULES:
- Use realistic Indian market data
- Do NOT give generic answers
- Use numbers, ranges, and practical insights
- Think like a real business consultant
- Keep output structured and easy to read
- Output should be in professional Markdown format.
''';

    try {
      final result = await _callGroq(prompt);
      return result.isNotEmpty ? result : "Failed to generate report. Please try again.";
    } catch (e) {
      print('Groq report error: $e');
      return "Error Report_generate report: $e";
    }
  }

  /// Generate 20 business-specific Q&A
  Future<Map<String, String>> generateBusinessPlan({
    required String businessType,
    required String budget,
    required String location,
  }) async {
    final prompt = '''
You are an expert business advisor for Indian small businesses.
Generate exactly 20 highly specific questions and answers for a "$businessType" business.
Budget: $budget, Location: $location.
 
IMPORTANT: The questions MUST be SPECIFIC to $businessType business.
For example:
- Kirana store: "What is the average profit margin on grocery items?", "How much inventory should I keep for fast-moving items?"
- Bakery: "What is the cost of a 1kg birthday cake?", "How many kg of flour needed daily?"
- Panipuri stall: "Cost to make 1 plate of panipuri?", "How many plates to sell daily for ₹1000 profit?"
- Pharmacy: "What is the license cost for a medical store?", "Average discount given on medicines?"
- Clinic: "Cost of basic medical equipment?", "What are consultation fees in this area?"
- Coaching: "Average monthly fee per student?", "How many students to break even?"
- Xerox shop: "Cost per black & white xerox?", "How much for a laser printer?"
- Salon: "Price of haircut and facial?", "How many customers per day?"
- Restaurant: "Average food cost percentage?", "Monthly rent expected in $location?"
- Parlour: "What are popular beauty services prices?"
 
RULES:
- Each question MUST be about the SPECIFIC business type $businessType (do NOT use generic questions)
- Give numbers in ₹ (Indian Rupees) with realistic ranges
- Answers should be 1-2 lines, practical for $location
- Provide REALISTIC figures based on $budget budget
 
Return ONLY a valid JSON object with exactly 20 key-value pairs.
NO other text before or after the JSON. NO markdown code blocks.
 
Example structure:
{
  "What is the estimated daily footfall for a $businessType in $location?": "30-50 customers daily, ₹15 average bill value.",
  "What is the cost of basic equipment for $businessType?": "Basic setup costs ₹25,000-40,000 depending on quality."
}
''';

    try {
      final raw = await _callGroq(prompt);
      final decoded = _cleanAndParseJson(raw);

      // Ensure we have exactly 20 entries (pad if needed)
      if (decoded.length < 20) {
        final fallback = _getFallbackPlan(businessType, budget, location);
        final result = Map<String, String>.from(decoded);
        fallback.forEach((key, value) {
          if (result.length < 20 && !result.containsKey(key)) {
            result[key] = value;
          }
        });
        return result;
      }

      return decoded.map((key, value) => MapEntry(key, value.toString()));
    } catch (e) {
      print('Groq plan error: $e');
      return _getFallbackPlan(businessType, budget, location);
    }
  }

  /// Generate a structured report with 7 specific business sections
  Future<BusinessPlanReport> generateBusinessPlanReport({
    required String businessType,
    required String location,
    required String budget,
    required Map<String, String> answers,
  }) async {
    final qaString = answers.entries
        .map((e) => "Q: ${e.key}\nA: ${e.value}")
        .join("\n\n");

    final prompt = '''
You are a professional business consultant. Generate a DETAILED report for a "$businessType" in "$location" with a budget of "$budget".
User Inputs:
$qaString

Return ONLY a JSON object with these 7 keys:
1. "market_research": Focus on demand, target customers, trends, and competition.
2. "investment_setup": Detailed breakdown of setup, equipment, rent, and working capital.
3. "revenue_profit": Daily/monthly income estimates, margins, and break-even.
4. "expenses": Breakdown of rent, salary, materials, and utilities.
5. "marketing": Low-cost methods, online/offline strategies, and customer acquisition.
6. "risk_analysis": Local risks, seasonal effects, and mitigation.
7. "growth_plan": Scaling in 6-12 months, add-ons, and expansion.

RULES:
- Content for each section should be in professional Markdown.
- Highlight key terms using **bold**.
- Use realistic Indian market numbers.
- Return ONLY the JSON object.
''';

    try {
      final raw = await _callGroq(prompt);
      final data = _cleanAndParseJson(raw);
      
      return BusinessPlanReport(
        businessName: businessType,
        location: location,
        budget: budget,
        sections: data.map((key, value) => MapEntry(key, value.toString())),
        createdAt: DateTime.now(),
      );
    } catch (e) {
      print('Report generation error: $e. Falling back to robust local report...');
      return _getFallbackReport(businessType, budget, location);
    }
  }

  BusinessPlanReport _getFallbackReport(
      String businessType, String budget, String location) {
    final type = businessType.toLowerCase();

    String marketResearch = '';
    String investmentSetup = '';
    String revenueProfit = '';
    String expenses = '';
    String marketing = '';
    String riskAnalysis = '';
    String growthPlan = '';

    if (type.contains('kirana') || type.contains('grocery') || type.contains('general')) {
      marketResearch = '''
### 📊 Kirana Market Research - $location
- **High Demand**: Grocery is a daily essential. Strong, recession-proof demand in **$location**.
- **Target Audience**: Mid-to-high density residential areas, **families**, and local households.
- **Competitors**: Existing traditional mom-and-pop shops, large supermarkets, and quick-commerce apps like **Blinkit/Zepto**.
- **Differentiation**: Win by offering **free home delivery** via WhatsApp orders and providing personalized customer credit (Khata system) for trusted regulars.
''';
      investmentSetup = '''
### 💰 Setup & Investment Details
- **Initial Setup Cost**: Approx. **₹1,50,000 - ₹2,50,000** depending on shop size.
- **Key Equipment**:
  - Commercial refrigerator/chiller: **₹35,000**
  - High-precision digital weighing scale: **₹4,500**
  - Counter, billing setup, and barcode scanner: **₹15,000**
  - High-capacity modular display racks & shelves: **₹40,000**
- **Advance/Security Deposit**: **₹50,000 - ₹1,00,000** (approx. 5-10 months rent advance).
- **Working Capital**: Keep **₹50,000** cash buffer for initial stock replenishment.
''';
      revenueProfit = '''
### 💸 Revenue & Profit Analysis (Realistic Estimates)
- **Daily Footfall**: Target **80 - 150 customers** daily.
- **Average Bill Value**: **₹150 - ₹350** per basket.
- **Expected Monthly Revenue**: **₹3,00,000 - ₹6,00,000**.
- **Gross Profit Margin**: **15% - 22%** overall.
- **Expected Net Profit**: **₹40,000 - ₹90,000 per month** after all expenses.
- **Break-even Timeline**: **4 - 7 months** depending on location premium.
''';
      expenses = '''
### 📉 Monthly Expenses Breakdown
- **Rent**: **₹15,000 - ₹25,000** depending on busy street premium.
- **Staff Salary**: **₹12,000** (1 helper for delivery and stock loading).
- **Electricity & Utilities**: **₹4,000 - ₹6,000** (refrigerators & billing setup run constantly).
- **Inventory Sourcing**: **₹2,00,000 - ₹4,00,000** (recurring cost to restock goods).
- **Miscellaneous/Spoilage**: **₹3,000** buffer.
''';
      marketing = '''
### 📣 Marketing & Customer Acquisition
- **WhatsApp Catalog**: Set up a **WhatsApp Business** catalog for easy residential ordering.
- **Signage & Banners**: Bright, lit outdoor banner (**₹5,000**) for high night visibility.
- **Inaugural Offer**: Launch with **flat 5% - 10% off** on major brands for the first weekend.
- **Flyers**: Distribute physical pamphlets in nearby residential complexes and apartments.
''';
      riskAnalysis = '''
### ⚠️ Key Risks & Mitigation
- **Inventory Expiry**: Items with low shelf-life (packaged snacks, bread, dairy) must be managed using the **FIFO (First-In, First-Out)** method.
- **Online Quick-Commerce Apps**: Zepto/Blinkit compete on speed. Counter this by building **deep personal relationships**, local trust, and instant exchange policies.
- **Cash Flow Bottlenecks**: Avoid giving unlimited credit to new customers. Enforce clear payment terms.
''';
      growthPlan = '''
### 🚀 12-Month Growth & Expansion
- **Month 1-3**: Build a robust, regular database of **100+ residential families**.
- **Month 4-6**: Introduce high-margin organic/specialty foods or daily fresh vegetables.
- **Month 7-9**: Launch a dedicated mobile delivery helper or simple shop website.
- **Month 10-12**: Evaluate expanding physical floor space or opening a second outlet nearby.
''';
    } else if (type.contains('bakery') || type.contains('cake') || type.contains('sweets')) {
      marketResearch = '''
### 📊 Bakery Market Research - $location
- **Strong Trend**: Cakes, pastries, and artisanal breads have high celebratory demand. Strong youth crowd appeal in **$location**.
- **Target Audience**: College students, youth, **families** celebrating birthdays/anniversaries.
- **Competitors**: Branded franchises (Monginis, Mio Amore) and home bakers.
- **Differentiation**: Focus on premium quality ingredients, **aesthetic customized cakes**, and live baking theater.
''';
      investmentSetup = '''
### 💰 Setup & Investment Details
- **Initial Setup Cost**: Approx. **₹2,50,000 - ₹4,00,000** depending on standard of kitchen equipment.
- **Key Equipment**:
  - Commercial Deck Oven (electric/gas): **₹65,000**
  - Planetary mixer (20L capacity): **₹35,000**
  - Heated and refrigerated glass display counters: **₹70,000**
  - Deep freezer and workstation tables: **₹30,000**
- **Advance/Security Deposit**: **₹60,000 - ₹1,20,000**.
- **FSSAI License & Permits**: **₹5,000** for registration.
''';
      revenueProfit = '''
### 💸 Revenue & Profit Analysis (Realistic Estimates)
- **Daily Orders**: Target **40 - 70 walk-ins** daily, plus 3-5 custom cake orders.
- **Average Bill Value**: **₹180 - ₹450**.
- **Expected Monthly Revenue**: **₹2,50,000 - ₹5,00,000**.
- **Gross Profit Margin**: High **40% - 55%** margin on custom bakery items.
- **Expected Net Profit**: **₹60,000 - ₹1,30,000 per month** net profit.
- **Break-even Timeline**: **6 - 9 months**.
''';
      expenses = '''
### 📉 Monthly Expenses Breakdown
- **Rent**: **₹18,000 - ₹30,000** (requires decent front-road visibility).
- **Staff Salary**: **₹28,000** (1 skilled pastry chef @ ₹18,000, 1 billing helper @ ₹10,000).
- **Electricity**: **₹8,000 - ₹12,000** (ovens and chillers drive high utility loads).
- **Raw Materials**: **₹90,000 - ₹1,80,000** (flour, sugar, butter, cream, packaging).
''';
      marketing = '''
### 📣 Marketing & Customer Acquisition
- **Instagram Marketing**: Post highly visual reels showing the cake decoration process.
- **Tasting Events**: Host a soft-opening weekend for local customers and foodies.
- **Google Maps Presence**: Optimize listing with photos of customized birthday cakes.
- **Loyalty Program**: Every 5th cake order gets a free box of cupcakes.
''';
      riskAnalysis = '''
### ⚠️ Key Risks & Mitigation
- **Food Spoilage**: Fresh cream items spoil quickly. Enforce strict daily inventory monitoring and refrigeration maintenance.
- **Staff Dependency**: If the main chef leaves, quality changes. Mitigate by documenting recipes and standardizing ingredient ratios.
- **Competitor Franchises**: Compete on fresh, customized boutique cake designs.
''';
      growthPlan = '''
### 🚀 12-Month Growth & Expansion
- **Month 1-3**: Perfect best-seller flavors (Choco Truffle, Pineapple, Red Velvet).
- **Month 4-6**: Partner with local event managers/planners for birthday catering.
- **Month 7-9**: Introduce organic, sugar-free, or vegan pastries.
- **Month 10-12**: Evaluate setup of a central baking kitchen and a second small retail outlet.
''';
    } else if (type.contains('tea') || type.contains('stall') || type.contains('chai') || type.contains('cafe') || type.contains('coffee')) {
      marketResearch = '''
### 📊 Tea Stall & Cafe Market Research - $location
- **High Frequency**: Tea is a daily ritual for millions. Extremely high repeat visits in **$location**.
- **Target Audience**: Office staff, college students, drivers, and daily commuters.
- **Competitors**: Traditional roadside tapris and modern tea franchises (Chai Sutta Bar, MBA Chaiwala).
- **Differentiation**: Focus on hygiene, unique flavor infusions (Adrak, Elaichi, Masala, Zafran), and a seating zone.
''';
      investmentSetup = '''
### 💰 Setup & Investment Details
- **Initial Setup Cost**: Approx. **₹50,000 - ₹1,20,000**.
- **Key Equipment**:
  - High-performance double-burner stove & gas: **₹10,000**
  - High-grade utensils, brass pots, and tea filters: **₹5,000**
  - Glass counter and simple outdoor seating/benches: **₹15,000**
  - Commercial milk boiler/brewer: **₹12,000**
- **Signage & Neon Board**: **₹6,000** for young aesthetic look.
''';
      revenueProfit = '''
### 💸 Revenue & Profit Analysis (Realistic Estimates)
- **Daily Footfall**: Target **250 - 450 cups** sold daily.
- **Average Bill Value**: **₹15 - ₹40** (tea + snacks like Bun Maska, Samosa).
- **Expected Monthly Revenue**: **₹1,20,000 - ₹2,50,000**.
- **Gross Profit Margin**: Outstanding **50% - 65%**.
- **Expected Net Profit**: **₹45,000 - ₹95,000 per month** clear profit.
- **Break-even Timeline**: Extremely fast **2 - 4 months**.
''';
      expenses = '''
### 📉 Monthly Expenses Breakdown
- **Rent**: **₹8,000 - ₹15,000** (requires corner space or high footfall area).
- **Staff Salary**: **₹10,000** (1 helper for serving and washing).
- **Milk, Tea Powder, Sugar, Spices**: **₹40,000 - ₹80,000**.
- **Gas & Electricity**: **₹3,000 - ₹5,000**.
- **Disposable Cups & Packaging**: **₹5,000**.
''';
      marketing = '''
### 📣 Marketing & Customer Acquisition
- **Aesthetic Tapri Branding**: Clean, well-lit tapri with cozy, high-quality benches.
- **Combo Offers**: Tea + Biscuit combo at ₹18, or Tea + Bun Maska at ₹40.
- **Free Tasting**: Offer mini-cups to nearby shop owners and auto drivers on Day 1.
- **Social Gathering Vibe**: Play light, pleasant acoustic music to attract youth hangout crowds.
''';
      riskAnalysis = '''
### ⚠️ Key Risks & Mitigation
- **Local Authorities/Permits**: Roadside spots often face eviction risks. Secure a clear shop & establishment permit or municipal permission.
- **Milk Price Hikes**: Directly affects margins. Mitigate by negotiating fixed prices with a local dairy distributor.
- **Weather Sensitivity**: Rain reduces outdoor seating usage. Ensure a small overhead canopy.
''';
      growthPlan = '''
### 🚀 12-Month Growth & Expansion
- **Month 1-3**: Build a loyal regular customer base of 200+ daily drinkers.
- **Month 4-6**: Add fast-moving sides (maggi, fries, sandwiches, cookies).
- **Month 7-9**: Introduce branded kulhad (clay cups) branding to raise premium perception.
- **Month 10-12**: Franchise the concept or expand to a second prime location.
''';
    } else if (type.contains('medical') || type.contains('pharmacy') || type.contains('chemist')) {
      marketResearch = '''
### 📊 Pharmacy Market Research - $location
- **Inelastic Demand**: Healthcare and medicines are essential necessities. High recession-proof resilience in **$location**.
- **Target Audience**: Families, elderly, and walk-ins from surrounding hospitals or clinics.
- **Competitors**: Established standalone pharmacies and online discount chains (Apollo, Netmeds, Tata 1mg).
- **Differentiation**: Build trust through 100% genuine inventory, **free home delivery for elderly residents**, and offering ethical generic substitutes.
''';
      investmentSetup = '''
### 💰 Setup & Investment Details
- **Initial Setup Cost**: Approx. **₹3,50,000 - ₹5,50,000**.
- **Key Requirements**:
  - Drug License fee and pharmacist consultant: **₹15,000**
  - Vaccine/medicine refrigerator & air conditioner: **₹45,000**
  - Storage racks & clean white counter cabinetry: **₹50,000**
  - Billing setup & customized inventory software: **₹15,000**
- **Initial Stock (Branded + Generic)**: **₹2,00,000 - ₹3,00,000** (large range needed).
''';
      revenueProfit = '''
### 💸 Revenue & Profit Analysis (Realistic Estimates)
- **Daily Footfall**: Target **45 - 90 customers** daily.
- **Average Bill Value**: **₹200 - ₹600**.
- **Expected Monthly Revenue**: **₹3,00,000 - ₹7,00,000**.
- **Gross Profit Margin**: **20% - 35%** (higher on generic medicines and wellness items).
- **Expected Net Profit**: **₹50,000 - ₹1,20,000 per month** profit.
- **Break-even Timeline**: **6 - 10 months**.
''';
      expenses = '''
### 📉 Monthly Expenses Breakdown
- **Rent**: **₹20,000 - ₹35,000** (best placed near clinics or residential zones).
- **Staff Salary**: **₹25,000** (1 registered pharmacist consultant, 1 billing boy).
- **Electricity & AC**: **₹6,000** (critical to maintain medicine temp limits).
- **Restocking Purchases**: **₹2,20,000 - ₹5,00,000**.
''';
      marketing = '''
### 📣 Marketing & Customer Acquisition
- **Clinic Tie-ups**: Visit and build rapport with nearby general physicians.
- **Monthly Subscription**: Offer a **10% discount** to chronic patients who buy medicines monthly.
- **Health Camps**: Sponsor a free blood pressure and sugar checking camp outside the shop.
- **Branded Delivery**: Deliver medicines in clean, tamper-evident envelopes.
''';
      riskAnalysis = '''
### ⚠️ Key Risks & Mitigation
- **Inventory Expiry**: Expired medicines cannot be sold and cause heavy losses. Use advanced medical ERP software to track batch expiries and return to distributors 3 months prior.
- **Compliance Issues**: Never dispense scheduled drugs without a valid prescription. Keep clear records.
- **Online Competition**: Counter online delivery delays by offering **guaranteed 30-minute home delivery** locally.
''';
      growthPlan = '''
### 🚀 12-Month Growth & Expansion
- **Month 1-3**: Obtain all licenses, stock top-500 chronic drugs, and secure doctor referrals.
- **Month 4-6**: Add a full-fledged baby-care and high-margin cosmetic section.
- **Month 7-9**: Partner with a diagnostic lab to collect blood samples at your pharmacy.
- **Month 10-12**: Evaluate setting up a 24/7 night dispensing window.
''';
    } else if (type.contains('salon') || type.contains('parlor') || type.contains('parlour') || type.contains('spa') || type.contains('hair')) {
      marketResearch = '''
### 📊 Salon & Beauty Parlour Market Research - $location
- **High Retention**: Personal grooming is a recurring, high-loyalty service business. High demand in **$location**.
- **Target Audience**: Working professionals, college students, and wedding party families.
- **Competitors**: Standard local barbershops and high-end luxury styling chains.
- **Differentiation**: Modern visual theme, hygienic single-use kits, and offering pre-bridal packages.
''';
      investmentSetup = '''
### 💰 Setup & Investment Details
- **Initial Setup Cost**: Approx. **₹1,80,000 - ₹3,00,000** depending on number of chairs.
- **Key Equipment**:
  - Hydraulic styling chairs (2 units): **₹40,000**
  - Hairwash station, mirrors, and facial beds: **₹35,000**
  - Hairdryers, straighteners, steamers, and sterilizers: **₹20,000**
  - Air conditioning & premium ambient lighting: **₹35,000**
- **Interior & Decor**: **₹40,000** for clean, aesthetic styling.
''';
      revenueProfit = '''
### 💸 Revenue & Profit Analysis (Realistic Estimates)
- **Daily Clients**: Target **15 - 30 clients** daily.
- **Average Bill Value**: **₹150 - ₹500** (higher on chemical/color treatments).
- **Expected Monthly Revenue**: **₹1,00,000 - ₹2,20,000**.
- **Gross Profit Margin**: Outstanding **65% - 80%** (services are low inventory cost).
- **Expected Net Profit**: **₹40,000 - ₹90,000 per month** clear profit.
- **Break-even Timeline**: **5 - 8 months**.
''';
      expenses = '''
### 📉 Monthly Expenses Breakdown
- **Rent**: **₹15,000 - ₹25,000** (decent commercial area preferred).
- **Staff Salary**: **₹25,000** (1 head hair stylist, 1 beauty helper).
- **Consumables**: **₹10,000** (shampoos, creams, colors, wax, disposable sheets).
- **Electricity & AC**: **₹6,000** (AC and blow-dryers drive significant usage).
''';
      marketing = '''
### 📣 Marketing & Customer Acquisition
- **Visual Portfolio**: Maintain an active Instagram page showing "Before/After" makeovers.
- **Wedding/Festive Offers**: Special package deals for Diwali, Eid, and wedding seasons.
- **Google Map Reviews**: Ask every happy customer to drop a 5-star review before leaving.
- **First-Time Discount**: Offer flat **20% off** on hair spa/styling services for new customers.
''';
      riskAnalysis = '''
### ⚠️ Key Risks & Mitigation
- **Staff Attrition**: Stylists often leave and take regular clients with them. Counter by offering performance-based commissions (e.g. 10% on high bills).
- **Hygiene Incidents**: Skin rashes or burns can ruin a brand. Enforce strict sterilizer usage and client skin-patch testing before coloring.
- **Slow Weekdays**: Offer Tuesday-Thursday discount hours to boost off-peak traffic.
''';
      growthPlan = '''
### 🚀 12-Month Growth & Expansion
- **Month 1-3**: Launch with a modern vibe, recruit skilled staff, and set up booking.
- **Month 4-6**: Form alliances with local wedding makeup artists for bridal referrals.
- **Month 7-9**: Introduce high-margin chemical services like Keratin, Smoothening, and Balayage.
- **Month 10-12**: Hire more stylists or expand floor space to include an extra massage/pedicure room.
''';
    } else if (type.contains('xerox') || type.contains('print') || type.contains('stationery') || type.contains('photocopy')) {
      marketResearch = '''
### 📊 Xerox & Stationery Market Research - $location
- **Location Dependent**: Highly driven by proximity to colleges, schools, government offices, or courts in **$location**.
- **Target Audience**: Students, teachers, office workers, and administrative applicants.
- **Competitors**: Local photocopy shops and internet cafes.
- **Differentiation**: Fast high-speed machines, digital file printing via WhatsApp/Email, and a large stock of daily student stationery.
''';
      investmentSetup = '''
### 💰 Setup & Investment Details
- **Initial Setup Cost**: Approx. **₹1,20,000 - ₹2,00,000**.
- **Key Equipment**:
  - High-speed commercial Xerox/photocopier (leased or second-hand): **₹65,000**
  - Color printer and heavy-duty spiral binding machine: **₹25,000**
  - Computer setup & internet connection: **₹20,000**
  - Heavy-duty paper cutting machine and laminator: **₹8,000**
- **Initial Stationery Stock**: **₹30,000** (pens, files, notebooks, scales).
''';
      revenueProfit = '''
### 💸 Revenue & Profit Analysis (Realistic Estimates)
- **Daily Footfall**: Target **100 - 200 customers** daily.
- **Average Bill Value**: **₹20 - ₹80** per transaction.
- **Expected Monthly Revenue**: **₹60,000 - ₹1,30,000**.
- **Gross Profit Margin**: **45% - 60%** (paper/ink costs are very low per page).
- **Expected Net Profit**: **₹20,000 - ₹45,000 per month** profit.
- **Break-even Timeline**: **3 - 5 months**.
''';
      expenses = '''
### 📉 Monthly Expenses Breakdown
- **Rent**: **₹8,000 - ₹15,000** (needs to be very close to an institute or court).
- **Staff Salary**: **₹8,000** (1 helper to run printouts and do spiral binding).
- **Paper, Toner, & Ink refills**: **₹15,000 - ₹25,000**.
- **Electricity & Internet**: **₹4,000**.
''';
      marketing = '''
### 📣 Marketing & Customer Acquisition
- **Proximity Banners**: Large bright signs clearly listing cheap prices (e.g. "Xerox @ ₹1.5 per page").
- **Bulk Discount**: Special low rates for project/thesis printing (above 100 pages).
- **Student Partnerships**: Coordinate with student representatives for group assignment printouts.
- **Google Maps**: Clear presence so students looking to print PDFs can find you.
''';
      riskAnalysis = '''
### ⚠️ Key Risks & Mitigation
- **Machine Breakdown**: A broken xerox machine completely stops business. Keep a local mechanic on call and maintain a regular annual maintenance contract (AMC).
- **Off-season Slump**: School/College summer vacations reduce student sales by 60%. Mitigate by stocking seasonal school textbooks or school bags during admissions.
- **Digital Submissions**: Focus more on high-quality color prints and high-margin document binding.
''';
      growthPlan = '''
### 🚀 12-Month Growth & Expansion
- **Month 1-3**: Secure a spot near a major education hub, buy reliable hardware, and launch.
- **Month 4-6**: Partner with local tuition classes for printing study materials in bulk.
- **Month 7-9**: Add customized printing items (mugs, T-shirts, school badges).
- **Month 10-12**: Upgrade to a faster machine or open a secondary outlet near another college.
''';
    } else if (type.contains('cloth') || type.contains('garment') || type.contains('fashion') || type.contains('boutique') || type.contains('dress') || type.contains('retail')) {
      marketResearch = '''
### 📊 Clothing Boutique Market Research - $location
- **High Aspirations**: Fast fashion, seasonal shopping, and designer styling have massive appeal in **$location**.
- **Target Audience**: Women, youth, families, and festival shoppers.
- **Competitors**: Online shopping apps (Myntra, Ajio) and regional family apparel showrooms.
- **Differentiation**: Handpicked unique designs, custom in-house alterations, and warm personal shopping experience.
''';
      investmentSetup = '''
### 💰 Setup & Investment Details
- **Initial Setup Cost**: Approx. **₹2,00,000 - ₹4,00,000**.
- **Key Requirements**:
  - Modular display racks, premium hangers, and mannequins: **₹35,000**
  - Trial room setup and full-length vanity mirrors: **₹15,000**
  - Bright warm LED spot lighting & air conditioning: **₹30,000**
  - Billing setup & clothing tags/barcode printer: **₹12,000**
- **Initial Apparel Stock**: **₹1,20,000 - ₹2,00,000** (tops, dresses, suits, kurtis).
''';
      revenueProfit = '''
### 💸 Revenue & Profit Analysis (Realistic Estimates)
- **Daily Customers**: Target **15 - 35 walk-ins** daily.
- **Average Bill Value**: **₹600 - ₹1,500** per purchase.
- **Expected Monthly Revenue**: **₹1,80,000 - ₹4,00,000**.
- **Gross Profit Margin**: Premium **35% - 50%** on boutique garments.
- **Expected Net Profit**: **₹45,000 - ₹1,10,000 per month** profit.
- **Break-even Timeline**: **6 - 9 months**.
''';
      expenses = '''
### 📉 Monthly Expenses Breakdown
- **Rent**: **₹18,000 - ₹30,000** (requires decent market street presence).
- **Staff Salary**: **₹12,000** (1 polite, helpful sales assistant).
- **Electricity & AC**: **₹6,000** (must keep trial rooms cool).
- **Recurring Stock Sourcing**: **₹1,00,000 - ₹2,20,000** (refill with latest seasonal trends).
''';
      marketing = '''
### 📣 Marketing & Customer Acquisition
- **Instagram Page**: Essential for fashion. Post reels showing product fits and styling ideas.
- **Weekly New Arrivals**: Broadcast newly sourced designs on a dedicated WhatsApp group.
- **In-Store Photo Zone**: Build a nice mirror zone with aesthetic lights where clients take selfies.
- **Festival Discount Days**: Flat 15% off during major festivals (Diwali, Eid, Puja).
''';
      riskAnalysis = '''
### ⚠️ Key Risks & Mitigation
- **Unsold Dead Stock**: Fashion changes fast. Mitigate by keeping order quantities low (max 4-6 pieces per design) and running clearance sales at cost price every 3 months.
- **Sizing Issues**: Customer leaves if fit is bad. Enforce a **free alteration service** with a local tailor.
- **Online Pricing**: Highlight touch-and-feel fabric quality and custom fit.
''';
      growthPlan = '''
### 🚀 12-Month Growth & Expansion
- **Month 1-3**: Find wholesale suppliers in fashion hubs (Surat, Mumbai, Delhi) and launch boutique.
- **Month 4-6**: Offer online shipping across India via Instagram DM orders.
- **Month 7-9**: Launch a customized kids or menswear section based on visitor demand.
- **Month 10-12**: Host a boutique pop-up stall in local ladies clubs/societies to drive branding.
''';
    } else {
      marketResearch = '''
### 📊 $businessType Market Research - $location
- **Market Demand**: Promising commercial opportunities in **$location**.
- **Target Audience**: Focused customer segment in surrounding residential and commercial zones.
- **Competitors**: Existing traditional providers and large online portals.
- **Differentiation**: Win through **superior customer service**, quick delivery, and transparent fair pricing.
''';
      investmentSetup = '''
### 💰 Setup & Investment Details
- **Initial Setup Cost**: Approx. **₹1,00,000 - ₹2,00,000** depending on the specific model.
- **Key Requirements**:
  - Professional office/shop furniture: **₹25,000**
  - Essential business computer/equipment: **₹35,000**
  - High-visibility outdoor signage & display: **₹8,000**
  - Standard billing setup & accounting software: **₹10,000**
- **Working Capital Buffer**: Keep a cash reserve of **₹30,000** for initial running expenses.
''';
      revenueProfit = '''
### 💸 Revenue & Profit Analysis (Realistic Estimates)
- **Daily Traffic**: Target **30 - 60 clients/transactions** daily.
- **Average Bill Value**: **₹150 - ₹400** depending on products.
- **Expected Monthly Revenue**: **₹1,50,000 - ₹3,00,000**.
- **Gross Profit Margin**: Healthy **25% - 40%** overall.
- **Expected Net Profit**: **₹30,000 - ₹75,000 per month** net profit after expenses.
- **Break-even Timeline**: **4 - 8 months**.
''';
      expenses = '''
### 📉 Monthly Expenses Breakdown
- **Rent**: **₹12,000 - ₹20,000** depending on commercial premium.
- **Staff Salary**: **₹10,000** (1 general helper/assistant).
- **Electricity & Utilities**: **₹3,000 - ₹5,000**.
- **Inventory/Raw Material Refilling**: **₹80,000 - ₹1,50,000**.
- **Miscellaneous/Buffer**: **₹2,000**.
''';
      marketing = '''
### 📣 Marketing & Customer Acquisition
- **Local Banners**: Install eye-catching signage around busy street corners.
- **Google Business Listing**: Register on Google Maps with contact details and high-quality photos.
- **First-Time Deals**: Offer a small discount or a free add-on for first-time customers.
- **WhatsApp Outreach**: Send updates and offers directly to local neighborhood groups.
''';
      riskAnalysis = '''
### ⚠️ Key Risks & Mitigation
- **Slow Initial Cash Flow**: Keep initial setup lean and avoid over-investing in unnecessary decor.
- **Competitor Pressure**: Differentiate by offering a warmer, faster, and more customer-friendly service.
- **Supply Constraints**: Maintain relationships with at least two wholesale distributors.
''';
      growthPlan = '''
### 🚀 12-Month Growth & Expansion
- **Month 1-3**: Launch, optimize service quality, and establish a local customer base.
- **Month 4-6**: Gather feedback to introduce highly requested supplementary products.
- **Month 7-9**: Leverage local partnerships and joint promotions to scale customer numbers.
- **Month 10-12**: Reach a stable profit margin and begin planning for regional expansion.
''';
    }

    return BusinessPlanReport(
      businessName: businessType,
      location: location,
      budget: budget,
      sections: {
        'market_research': marketResearch,
        'investment_setup': investmentSetup,
        'revenue_profit': revenueProfit,
        'expenses': expenses,
        'marketing': marketing,
        'risk_analysis': riskAnalysis,
        'growth_plan': growthPlan,
      },
      createdAt: DateTime.now(),
    );
  }

  /// Chatbot for follow-up questions
  Future<String> askFollowUp({
    required String businessType,
    required String budget,
    required String location,
    required Map<String, String> planAnswers,
    required String userQuery,
  }) async {
    final planContext = planAnswers.entries
        .take(20)
        .map((e) => '${e.key} → ${e.value}')
        .join('\n');

    final prompt = '''
You are a strict business advisor for a $businessType business (Budget: $budget, Location: $location).
Here is the existing plan:
$planContext
 
User asks: "$userQuery"
 
RULES:
- Answer ONLY the specific question asked about $businessType business
- Use ₹ numbers and realistic ranges for $location
- Keep reply under 2 sentences (max 35 words)
- If not related to business, say: "I only answer questions about $businessType business."
- Never repeat the entire plan, only answer the exact query
''';

    try {
      final answer = await _callGroq(prompt);
      return answer.isNotEmpty
          ? answer.trim()
          : "Could not answer. Please rephrase your question about $businessType business.";
    } catch (e) {
      return 'AI service error. Please ask a simpler question about $businessType.';
    }
  }

  /// Business-specific fallback plans (20 questions each)
  Map<String, String> _getFallbackPlan(
      String businessType, String budget, String location) {
    final type = businessType.toLowerCase();


    // Kirana Store
    if (type.contains('kirana')) {
      return {'What is the average profit margin on grocery items?':
      '5-10% on staples like rice/oil, 15-25% on packaged foods and snacks.',

        'How much initial inventory is needed?':
        '₹60,000-1.5L depending on shop size and product variety.',

        'What are the must-have items to start?':
        'Rice, atta, dal, oil, sugar, tea, biscuits, soap, shampoo, spices.',

        'How much monthly rent for a kirana in $location?':
        '₹8,000-25,000 depending on area and shop size.',

        'What license is required?':
        'Shop License, FSSAI registration, and GST if turnover exceeds limit.',

        'How many customers daily to break even?':
        '40-60 customers daily with average billing of ₹150-200.',

        'What is the refrigerator cost?':
        'Small commercial fridge ₹18,000-35,000 depending on brand and size.',

        'Should I give credit to customers?':
        'Limit credit initially to avoid cash flow problems.',

        'What is the daily electricity cost?':
        '₹100-250 daily including lights, fans, and refrigerators.',

        'How to compete with online stores?':
        'Provide fast delivery, personal service, and daily essential availability.',

        'What is the best location for kirana?':
        'Near residential areas, apartments, or busy streets with foot traffic.',

        'How much for a weighing scale and billing machine?':
        'Digital scale ₹2,000-5,000 and billing setup ₹5,000-15,000.',

        'What are high-margin products?':
        'Snacks, chocolates, cold drinks, cosmetics, and household items.',

        'How much working capital needed monthly?':
        '₹50,000-1.5L for inventory refilling and expenses.',

        'What is the profit per day realistically?':
        '₹800-3,000 profit daily after expenses in a decent location.',

        'Should I sell vegetables also?':
        'Yes, vegetables increase customer visits and repeat purchases.',

        'How many hours should I keep shop open?':
        'Typically 7am-10pm for better customer coverage.',

        'What is the average bill value?':
        '₹120-300 depending on customer type and location.',

        'How to attract more customers?':
        'Home delivery, combo offers, loyalty discounts, and good customer service.',

        'What is the return on investment?':
        'Usually 10-18 months depending on sales and operating costs.'
      };
    }

    // Bakery
    if (type.contains('bakery') || type.contains('backery')) {
      return {
        'What is the cost of a 1kg birthday cake?':
        '₹500-800 for basic cakes and ₹1,000-2,000 for premium/custom cakes.',

        'What basic equipment is needed?':
        'Oven, mixer, refrigerator, baking trays, weighing scale, and display counter.',

        'How many cakes to sell per day for profit?':
        '8-15 cakes or mixed bakery orders daily for steady profitability.',

        'What are high-demand bakery items?':
        'Bread, cakes, pastries, cookies, puffs, cupcakes, and snacks.',

        'How much profit on bread?':
        'Usually ₹4-10 profit per packet depending on production scale and pricing.',

        'What FSSAI license is required?':
        'Basic or State FSSAI license depending on annual turnover, plus shop registration.',

        'What is the monthly raw material cost?':
        '₹20,000-60,000 depending on production volume and product range.',

        'How much space is needed?':
        '300-600 sq ft for kitchen, storage, and customer display area.',

        'What is the break-even time?':
        'Typically 10-18 months depending on sales and operating costs.',

        'How to get wedding cake orders?':
        'Use Instagram, Google Business profile, referrals, and partnerships with event planners.',

        'What is the cost of packaging?':
        '₹3-15 per item depending on packaging quality and customization.',

        'Should I do home delivery?':
        'Yes, delivery increases orders through Zomato, Swiggy, or local delivery staff.',

        'What is the average customer spend?':
        '₹100-300 per customer depending on product type.',

        'How much for a commercial dough machine?':
        '₹15,000-40,000 depending on capacity and brand.',

        'What are peak seasons?':
        'Festivals, Christmas, New Year, Valentine’s Day, and wedding seasons.',

        'What is the expected daily revenue?':
        '₹5,000-15,000 daily after building regular customer flow.',

        'How much staff salary?':
        'Baker ₹15k-25k, helper ₹8k-12k, counter staff ₹10k-15k monthly.',

        'What is the power requirement?':
        'Usually 3-phase electricity connection for commercial ovens and equipment.',

        'How to maintain freshness?':
        'Prepare small batches, maintain hygiene, and store products at proper temperature.',

        'What is the return on investment?':
        'Good bakery businesses can achieve ROI within 1-2 years with consistent sales.'      };
    }

    // Panipuri Stall
    if (type.contains('pani') || type.contains('panipuri')) {
      return {
        'Cost to make 1 plate of panipuri (6 pieces)?':
        '₹10-15 including puri, potato filling, pani, chutney, and masala.',

        'What should be the selling price per plate?':
        '₹25-40 depending on location, quality, and competition.',

        'How many plates to sell daily for ₹1000 profit?':
        'Usually 60-80 plates daily depending on pricing and expenses.',

        'What is the initial setup cost?':
        '₹20,000-50,000 including cart, utensils, branding, and starting inventory.',

        'How much for 1 kg puri (approx 150 pieces)?':
        '₹70-120 depending on quality and supplier.',

        'What are the monthly ingredient costs?':
        '₹12,000-30,000 depending on sales volume and menu items.',

        'What is the best location in $location?':
        'Near colleges, markets, parks, offices, or busy evening food streets.',

        'Do I need a license for a food stall?':
        'Basic FSSAI registration and local municipal permission are usually required.',

        'What is the profit margin percentage?':
        'Street food businesses can achieve around 50-65% gross margin.',

        'What are other items to add for more profit?':
        'Dahi puri, sev puri, bhel, sandwich, cold drinks, and masala soda.',

        'How many customers per hour during evening time?':
        '15-30 customers hourly in a high-footfall location.',

        'What is the daily expense for gas or charcoal?':
        '₹150-400 daily depending on cooking requirements.',

        'Should I rent a small shop or use a cart?':
        'Starting with a cart is lower risk and requires less investment.',

        'How to maintain hygiene?':
        'Use filtered water, gloves, covered ingredients, and clean utensils regularly.',

        'What is the earning potential per day?':
        '₹1,000-4,000 daily profit possible in a good location.',

        'How to attract first customers?':
        'Offer combo deals, maintain great taste, and use visible branding/signboards.',

        'What is the rainy season effect on business?':
        'Sales may reduce during heavy rain unless operating near covered areas.',

        'What is the biggest challenge?':
        'Maintaining consistent taste, hygiene, and customer trust.',

        'How to expand after 1 year?':
        'Add more fast-food items, online delivery, or open another cart/shop.',

        'What is the ROI timeline?':
        'Small street food businesses can recover investment within 3-8 months in good locations.'};
    }

    // Pharmacy
    if (type.contains('pharmacy') || type.contains('medical')) {
      return {
        'What is the license cost for a medical store?':
        'Drug license, shop registration, and GST setup may cost around ₹5,000-20,000 depending on location and consultant fees.',

        'How much initial stock investment is needed?':
        '₹2-5 lakhs is commonly required for essential medicines and healthcare products.',

        'What is the average discount on medicines?':
        'Retail margins are usually 10-25% depending on medicine category and brand.',

        'How much profit per day is possible?':
        'Initial daily profit may range from ₹1,000-3,000 with steady growth over time.',

        'What are the must-have medicines?':
        'Fever, cold, diabetes, BP, gastric, pain relief, vitamins, and first-aid medicines.',

        'How much for pharmacy racks and counter setup?':
        '₹30,000-80,000 depending on shop size and furniture quality.',

        'What is the refrigerated medicine storage cost?':
        'Medical refrigerators usually cost ₹20,000-50,000.',

        'Do I need a qualified pharmacist?':
        'Yes, a registered pharmacist with D.Pharm or B.Pharm qualification is legally required.',

        'What is the monthly salary for a pharmacist?':
        'Usually ₹15,000-35,000 depending on experience and city.',

        'How to get prescription customers from clinics?':
        'Build relationships with nearby doctors, clinics, and provide reliable medicine availability.',

        'What is the best location for a pharmacy?':
        'Near hospitals, clinics, residential areas, or busy roads with regular foot traffic.',

        'How to manage medicine expiry?':
        'Track inventory regularly and follow FIFO (First In First Out) method.',

        'What are high-margin products?':
        'Supplements, personal care items, ayurvedic products, and surgical accessories.',

        'How much does billing software cost?':
        'Basic pharmacy software costs around ₹5,000-20,000 or monthly subscription plans.',

        'What is the break-even time?':
        'Most medical stores reach break-even within 12-24 months.',

        'How to handle emergency night orders?':
        'Keep essential medicines ready and provide emergency contact or night support if possible.',

        'What is the average customer bill value?':
        'Usually ₹200-600 depending on prescriptions and product mix.',

        'Should I sell surgical and wellness items?':
        'Yes, these products improve margins and increase repeat customers.',

        'What government schemes can help?':
        'Jan Aushadhi scheme can reduce medicine procurement costs and attract budget customers.',

        'What is the expected monthly revenue?':
        'Many small pharmacies generate ₹2-8 lakhs monthly depending on location and customer flow.'};
    }

    // Restaurant (general/fast food)
    if (type.contains('restaurant')) {
      return {
        'What is the average food cost percentage?':
        'Food cost is ideally around 30-40% of the selling price.',

        'How much for basic kitchen equipment?':
        '₹1-3 lakhs depending on restaurant size and kitchen setup.',

        'What is the monthly rent for 500 sq ft in $location?':
        '₹15,000-60,000 depending on city, area, and foot traffic.',

        'How much for restaurant licenses?':
        'FSSAI, Shop License, Fire Safety, and local permissions may cost ₹10,000-50,000 total.',

        'What is the average profit per day?':
        'Small restaurants may earn around ₹2,000-10,000 daily profit after expenses.',

        'How many customers are needed to break even?':
        'Usually 30-60 customers daily depending on average order value.',

        'What are the best-selling food items in $location?':
        'Popular items depend on local demand such as thali, biryani, Chinese, snacks, or fast food.',

        'How much are monthly staff salaries?':
        'Cook ₹15k-30k, helper ₹10k-15k, waiter ₹10k-18k depending on experience and city.',

        'What is the cost of a commercial refrigerator?':
        'Commercial refrigerators generally cost ₹25,000-80,000.',

        'Should I use Swiggy or Zomato?':
        'Online delivery apps increase reach but commissions can reduce profit margins.',

        'How to reduce food wastage?':
        'Track demand, prepare controlled batches, and manage inventory carefully.',

        'What is the initial investment for decor?':
        '₹50,000-3 lakhs depending on interior quality and restaurant theme.',

        'How much for a POS billing system?':
        'Basic POS systems cost around ₹10,000-40,000 with software and printer.',

        'What is the profit margin for beverages?':
        'Cold drinks, tea, coffee, and mocktails usually have high profit margins.',

        'How to handle GST for a restaurant?':
        'GST rules depend on restaurant type and annual turnover; consult a CA for compliance.',

        'What are peak business hours?':
        'Lunch and dinner hours are usually the busiest periods.',

        'What is the daily electricity cost?':
        '₹300-1,500 daily depending on AC usage and kitchen equipment.',

        'How to increase repeat customers?':
        'Good taste, fast service, loyalty offers, and active social media marketing help retention.',

        'What is the average ROI timeline?':
        'Many restaurants recover investment within 1-2 years if operations are managed well.',

        'Should I open for breakfast also?':
        'Breakfast service can increase daily revenue and improve kitchen utilization.'};
    }

    if (type.contains('parlour') || type.contains('beauty')) {
      return {
        'What are the most demanded beauty services?': 'Threading ₹30–80, Facial ₹400–1,000, Haircut ₹100–300, Waxing ₹200–500.',

        'What is the cost of basic parlour equipment?': 'Chair (₹4k–6k), steamer (₹2.5k–4k), trolley (₹2k–3k), dryer (₹2k–5k). Total basic setup ₹50k–1L.',

        'How much for a good facial kit?': '₹500–1200 per kit (10–15 uses depending on service type).',

        'What is monthly consumables cost?': 'Cotton, creams, wax, sanitizer, tissues: ₹4,000–7,000 per month.',

        'How much rent for 200 sq ft in $location?': '₹8,000–15,000 in small cities, ₹15,000–35,000 in metro cities like Mumbai.',

        'What license is required?': 'Shop & Establishment License + Local Municipal/Health License (GST if high turnover).',

        'How many customers per day to break even?': '12–18 customers with average bill ₹200–300.',

        'What is the profit margin on services?': '65–80% (mainly labour and consumable-based cost).',

        'Should I hire a trained beautician?': 'Yes, recommended. Salary ₹10k–20k depending on experience.',

        'What are high-profit add-ons?': 'Bridal makeup ₹2k–10k, nail art ₹300–1,500, eyelash extension, hair spa services.',

        'How much for a branded hair shampoo/colour?': 'Professional brands like L’Oréal, Schwarzkopf ₹250–800 per product.',

        'What is the average customer visit frequency?': 'Threading 7–10 days, facial 25–40 days, waxing 20–30 days, haircut 1–2 months.',

        'How to attract more customers?': 'Instagram before-after posts, first visit discount, referral offers, loyalty cards, WhatsApp marketing.',

        'What is the electricity bill?': '₹1,500–3,000 per month depending on AC, dryer, and steamer usage.',

        'Do I need a separate room for waxing?': 'Yes, minimum 6x6 ft private space recommended for hygiene and comfort.',

        'How to price services competitively?': 'Check nearby parlours, start 5–10% lower or equal pricing, then increase after branding.',

        'What is the expected daily revenue?': '₹2,500–5,000 initially, ₹5,000–8,000 after growth.',

        'How much initial investment?': '₹50,000–1,20,000 including setup, tools, products, and deposit.',

        'What is ROI timeline?': '6–10 months depending on location, marketing, and customer flow.',

        'Can I run from home to save rent?': 'Yes, best for beginners. Low investment but limited customer reach.'
      };
    }

    // --- NEW: Xerox / Photocopy Shop ---
    if (type.contains('xerox') || type.contains('photocopy') || type.contains('print')) {
      return {
        'What is the cost of a Xerox machine?': 'Basic mono laser ₹15k–25k, mid-range high-speed ₹30k–60k, colour laser ₹60k–1.2L depending on brand and speed.',

        'How much to charge per black & white copy?': '₹1–2 per page (₹0.50–1 for bulk 100+ copies depending on competition).',

        'What is the cost per print (toner + paper)?': '₹0.25–0.50 per B&W page depending on toner quality and paper price.',

        'How much for a colour print?': '₹5–15 per page (cost ₹2–4 depending on ink usage and quality).',

        'What other services give high profit?': 'Lamination ₹20–40, spiral binding ₹40–100, passport photos ₹80–150, scanning ₹2–5 per page.',

        'How many copies per day for ₹1000 profit?': 'Around 400–700 B&W copies depending on margin and additional services.',

        'What is the best location for Xerox?': 'Near colleges, coaching centres, court areas, government offices, and railway stations.',

        'Do I need any license?': 'Shop & Establishment license is enough; GST required if turnover crosses ₹20 lakh per year.',

        'How much for a computer + printer combo?': 'Basic PC ₹20k–30k, laser printer ₹12k–25k, scanner optional ₹5k–10k.',

        'What is monthly paper cost?': '₹3,000–6,000 for 10–20 reams depending on usage volume.',

        'How much for a spiral binding machine?': '₹4,000–12,000 depending on manual or semi-automatic model.',

        'What is the profit margin on stationery?': '20–40% margin on pens, notebooks, files, and office supplies.',

        'How to get bulk orders from colleges?': 'Build contact with staff, offer discounted rates for notes printing ₹0.70–1 per page.',

        'What is the expected daily revenue?': '₹1,500–4,000 depending on location, footfall, and extra services.',

        'Should I also sell mobile accessories?': 'Yes, chargers, cables, earphones give 30–60% profit margin and increase revenue.',

        'What is the electricity cost?': '₹800–2,000 per month depending on machine usage and operating hours.',

        'How much for a stapler and punching machine?': '₹500–2,500 for basic office tools; heavy-duty machines ₹2,000–5,000.',

        'What is the break-even time?': '6–12 months depending on location, student traffic, and service variety.',

        'Can I run from a small 100 sq ft shop?': 'Yes, 80–120 sq ft is enough for a basic Xerox + printing setup.',

        'How to compete with digital notes?': 'Offer scanning to PDF ₹2–5/page, WhatsApp printing, fast service, and low-cost bulk printing.'
      };
    }

    // --- NEW: Salon (Unisex / Men) ---
    if (type.contains('salon')) {
      return {
        'What is the average price for haircut in $location?': '₹150–300 for men, ₹300–800 for women depending on salon level and city.',

        'How much for a professional hair dryer and straightener?': 'Hair dryer ₹1,500–3,000, straightener ₹2,000–5,000, curling iron ₹2,000–4,000.',

        'What are the highest margin services?': 'Hair colour ₹800–2,000 (cost ₹200–500), keratin treatment ₹2,000–6,000, smoothing and spa services.',

        'How many customers needed daily?': '15–25 customers per day depending on service pricing and chair capacity.',

        'What is the cost of a good barber chair?': '₹6,000–15,000 per chair depending on comfort and brand.',

        'What license is required for salon?': 'Shop & Establishment license + basic local municipal trade/hygiene permission.',

        'How much for a hair washing sink unit?': '₹4,000–12,000 including basic plumbing setup.',

        'What are monthly consumables?': 'Shampoo, gel, wax, hair spray, after-shave, sanitizer: ₹4,000–10,000 per month.',

        'How to attract female clients?': 'Separate female section, lady staff, privacy, clean interiors, Instagram marketing.',

        'Should I offer threading/facial?': 'Yes, high demand services: threading ₹30–80, facial ₹400–1,200 increase revenue significantly.',

        'What is the average employee salary?': 'Senior stylist ₹15k–25k, junior ₹10k–15k, assistant ₹8k–12k.',

        'How much for a sterilizer for tools?': 'UV sterilizer ₹2,500–6,000 is recommended for hygiene compliance.',

        'What is the electricity bill with AC and dryers?': '₹2,500–6,000 per month depending on usage and salon size.',

        'How to get repeat customers?': 'Membership plans, discounts on 5–10 visits, good service quality, loyalty offers.',

        'What is the profit margin on hair products?': '60–75% margin on shampoos, oils, serums, and styling products.',

        'Do I need GST registration?': 'Yes if annual turnover exceeds ₹20 lakh; otherwise optional initially.',

        'What is the best location for salon?': 'Residential areas, apartment clusters, near markets or high footfall streets.',

        'How much initial investment for 2 chairs?': '₹80,000–1.5 lakh including chairs, mirrors, tools, sink, and setup.',

        'What is the expected daily profit?': '₹1,500–4,000 depending on location, pricing, and customer flow.',

        'How to handle peak hours (evening)?': 'Use appointment system via WhatsApp or token system to manage waiting time.'
      };
    }

    // --- NEW: Retail Shop (General Merchandise / Clothing / Footwear) ---
    if (type.contains('retail') || type.contains('shop') && (type.contains('clothing') || type.contains('general'))) {
      return {
        'What is the average footfall in $location for retail?': '30–120 customers/day depending on location, market type, and season.',

        'How much initial stock needed for a clothing shop?': '₹1–3 lakhs for small shop (300–800 pieces depending on variety and quality).',

        'What is the markup percentage on retail goods?': '30–60% on fashion items, 15–30% on daily essentials, higher during premium branding.',

        'How much rent for a 300 sq ft shop in prime area?': '₹15,000–50,000 per month depending on city and footfall.',

        'What are the must-have items for a general clothing shop?': 'T-shirts, shirts, jeans, innerwear, socks, kids wear, basic accessories.',

        'Do I need a GST number?': 'Yes if turnover exceeds ₹20 lakh/year; recommended for wholesale buying benefits.',

        'How much for a billing machine and barcode scanner?': '₹10,000–25,000 for basic POS billing system with scanner and printer.',

        'What is the average bill value?': '₹250–700 depending on shop type and customer segment.',

        'How to manage unsold inventory?': 'Seasonal discounts, combo offers, clearance sale, or supplier exchange policies.',

        'What is the profit per day after expenses?': '₹800–3,000 for small retail shop depending on sales volume.',

        'How to attract customers in a crowded market?': 'Good lighting, attractive display, offers like “Buy 2 Get 1”, and window branding.',

        'Should I open on Sundays?': 'Yes, Sunday is usually the highest sales day in retail business.',

        'What is the electricity cost for lights and fans?': '₹1,500–4,000 per month depending on shop size and lighting setup.',

        'How many staff needed?': '1–2 staff members for small shop; salary ₹8k–15k depending on experience.',

        'What is the break-even time?': '12–18 months depending on location, stock rotation, and marketing.',

        'How to compete with online shopping?': 'Better customer experience, instant availability, trial facility, and easy exchange policy.',

        'What is the cost of a good shop display rack?': '₹5,000–20,000 depending on size, material, and design.',

        'How to decide which products to stock?': 'Analyze local demand, observe top-selling items in nearby shops, and test fast-moving categories first.',

        'What is the risk of theft?': 'Moderate risk; install CCTV (₹3k–10k), maintain proper billing, and organize inventory tracking.',

        'How to expand later?': 'Open second branch, start online store (Instagram/WhatsApp), or list on e-commerce platforms.'
      };
    }

    // --- NEW: Clinic (Doctor's Clinic / Polyclinic) ---
    if (type.contains('clinic') || type.contains('doctor') || type.contains('polyclinic')) {
      return {
        'What is the cost of basic medical equipment?': 'Stethoscope ₹500–2,000, BP apparatus ₹1,000–3,000, thermometer ₹200–1,000, weighing scale ₹1,000–3,000.',

        'How much for consultation table and chair?': 'Examination table ₹5,000–15,000, doctor chair ₹3,000–10,000, patient stool ₹1,000–3,000.',

        'What license is mandatory for a clinic?': 'Medical practitioner registration (state medical council/NMC), clinic registration under local health authority, pharmacy license if medicines are dispensed.',

        'How much rent for 400 sq ft clinic space?': '₹12,000–35,000 depending on residential or commercial location and city.',

        'How many patients per day for break-even?': '10–20 patients/day depending on consultation fee ₹200–500.',

        'What are additional revenue sources?': 'ECG ₹200–500, nebulization ₹100–200, injections ₹50–150, basic lab tests, pharmacy sales.',

        'What is the salary of a nurse?': 'Assistant ₹8k–15k, trained nurse ₹15k–30k depending on experience and city.',

        'Do I need a separate room for procedures?': 'Yes, minimum 6x8 ft clean room with washbasin and proper hygiene setup.',

        'What is the cost of a refrigerator for vaccines?': 'Medical/pharma refrigerator ₹15,000–30,000 maintaining 2–8°C temperature.',

        'How to get patients in a new clinic?': 'Free health camps, local chemist tie-ups, Google Business profile, WhatsApp marketing, and referral network.',

        'What is the ideal consultation fee in $location?': '₹200–500 for general physician, ₹500–1,000 for specialist depending on locality.',

        'How much for a computer for billing and records?': 'Basic setup ₹25,000–40,000 including desktop and printer.',

        'What is the expected monthly income after 6 months?': '₹50,000–1,50,000 profit depending on patient flow and services.',

        'Should I keep a compounder/pharmacist?': 'Yes, especially if dispensing medicines; improves efficiency and patient handling.',

        'What is the cost of a dental chair (if dental clinic)?': '₹60,000–2,00,000 depending on features and brand.',

        'How to handle medical waste?': 'Tie-up with authorised biomedical waste disposal service (₹1,000–3,000/month).',

        'What is the electricity bill?': '₹1,500–4,000 per month depending on equipment usage and fridge.',

        'Do I need a generator for power cuts?': 'Yes, inverter system (₹10,000–25,000) or small generator for backup power.',

        'What is ROI timeline for a clinic?': '12–24 months depending on patient trust, location, and reputation building.',

        'Can I run a clinic from home (separate entrance)?': 'Yes, if local municipal rules and medical regulations allow proper setup and hygiene compliance.'
      };
    }

    // --- NEW: Café / Coffee Shop ---
    if (type.contains('cafe') || type.contains('coffee')) {
      return {
        'What is the cost of an espresso machine?': 'Entry-level ₹25k–50k, commercial semi-automatic ₹60k–1.5L, high-end ₹1.5L–4L depending on brand.',

        'How much for a small café interior (4 tables)?': '₹1.2–3 lakhs including furniture, lighting, counter setup, and basic décor.',

        'What is the most profitable menu item?': 'Coffee (₹100–200, cost ₹15–30), cold coffee, milkshakes, and combo beverages.',

        'How many customers per day needed?': '30–60 customers/day with average bill ₹150–250 for break-even.',

        'What is the rent for a 300 sq ft café in $location?': '₹15,000–50,000 depending on area, visibility, and footfall.',

        'What licenses are required?': 'FSSAI license, Shop & Establishment license, Fire safety approval (if required), and music license if playing copyrighted music.',

        'What is the monthly raw material cost?': '₹15,000–40,000 including coffee beans, milk, sugar, syrups, cups, and packaging.',

        'How to price a cappuccino?': '₹120–180 depending on location (cost ₹20–40 including milk, beans, and cup).',

        'What are high-margin add-ons?': 'Pastries ₹80–150 (cost ₹30–60), sandwiches ₹120–250, fries, and combo meals.',

        'Should I offer Wi-Fi and charging points?': 'Yes, it increases customer stay time and attracts students and remote workers.',

        'What is the staff salary for a barista?': '₹12k–25k for trained barista, ₹8k–12k for helper or trainee.',

        'What is the electricity bill for a small café?': '₹3,000–10,000 depending on AC usage, machines, and lighting.',

        'How to compete with chain cafés?': 'Unique theme, better pricing, local vibe, personalization, and strong customer service.',

        'What is the average footfall on weekdays vs weekends?': 'Weekdays 25–60, weekends 60–120 depending on location and brand.',

        'How much for refrigerator and freezer?': '₹20k–40k for commercial fridge, ₹15k–30k for deep freezer.',

        'What is the break-even time?': '12–18 months depending on location and customer consistency.',

        'Do I need a chimney for kitchen?': 'Yes, if serving hot food (sandwiches, fries, snacks); cost ₹15k–30k.',

        'How to get customers from Zomato/Swiggy?': 'Use 20–30% commission apps, optimize menu pricing, maintain ratings, and offer combo deals.',

        'What is the expected daily revenue?': '₹4,000–15,000 depending on footfall, location, and branding.',

        'How to reduce coffee wastage?': 'Grind beans in small batches, use proper storage, and track daily demand patterns.'
      };
    }

    // --- NEW: Food Truck (Fast Food) ---
    if (type.contains('food truck') || (type.contains('food') && type.contains('truck')) || type.contains('mobile food')) {
      return {
        'What is the cost of a basic food truck?': 'Used food truck setup ₹1.5–3.5 lakhs, new custom-built truck ₹4–8 lakhs depending on size and equipment.',

        'What are the best selling fast food items?': 'Burgers ₹80–150, wraps ₹80–120, fries ₹50–100, momos ₹60–120, sandwiches ₹70–130.',

        'How much for kitchen equipment (fryer, grill, fridge)?': '₹50,000–1.5 lakhs including fryer ₹15k–30k, grill ₹15k–40k, refrigerator ₹20k–50k.',

        'What is the profit margin on fast food?': 'Food cost 30–40%, labour 10–15%, net profit margin around 25–45% depending on location.',

        'How many customers needed daily?': '50–100 customers/day depending on average bill ₹100–200 for stable profit.',

        'Where is the best parking spot in $location?': 'Near colleges (lunch hours), office areas (evening), and high footfall markets or parks on weekends.',

        'What permits are required for a food truck?': 'FSSAI license, municipal trade license, vehicle registration approval, and local parking permission.',

        'What is the daily fuel cost for generator and travel?': '₹300–800 per day depending on generator usage and distance travelled.',

        'How to manage waste and cleaning?': 'Carry 100–200L water tank, proper waste bins, daily cleaning routine, and authorised disposal system.',

        'What is the menu size ideal?': '10–15 items maximum to ensure fast service and easy inventory control.',

        'How much for a portable POS and billing?': '₹5,000–15,000 including smartphone-based billing app and Bluetooth printer.',

        'What is the best time to operate?': 'Lunch 12pm–3pm and dinner 7pm–11pm are peak earning hours.',

        'Should I offer combos?': 'Yes, combos like burger + fries + drink ₹150–200 increase average order value.',

        'How to attract crowd in a new location?': 'Intro offers, free samples first day, social media promotion, and visible lighting/music.',

        'What is the insurance cost for a food truck?': '₹5,000–12,000 per year for vehicle + theft + liability insurance.',

        'How to handle rainy days?': 'Use canopy/tent setup, offer hot items like soup, tea, noodles, and quick delivery options.',

        'What is the initial investment total?': '₹3–8 lakhs including truck, equipment, licenses, and initial stock.',

        'What is the expected daily profit?': '₹1,500–5,000 net depending on location, pricing, and customer flow.',

        'How to expand after 1 year?': 'Add second truck, open fixed kiosk outlet, or franchise model expansion.',

        'What is ROI timeline?': '6–12 months if managed personally with good location and consistent sales.'
      };
    }

    // --- NEW: Classes / Tuition / Coaching ---
    if (type.contains('class') || type.contains('tuition') || type.contains('coaching') || type.contains('tution')) {
      return {
        'How much to charge per student per month?': '₹500–1,200 for primary, ₹1,200–2,500 for secondary, ₹2,500–5,000 for competitive exams depending on subject and location.',

        'How many students needed to break even?': '15–30 students depending on rent and fee structure (avg ₹1,000–1,500/month).',

        'What is the cost of a whiteboard and markers?': 'Whiteboard (4x3 ft) ₹2,000–4,000, markers ₹300–800 per month.',

        'How much rent for a 300 sq ft classroom?': '₹6,000–18,000 depending on residential or commercial area.',

        'What are the one-time setup costs?': '₹20,000–80,000 including benches, whiteboard, basic furniture, and optional projector.',

        'Do I need a license for a tuition centre?': 'Basic local municipal registration or shop act license is enough in most areas.',

        'How to get first 10 students?': 'Free demo classes, local pamphlets, WhatsApp groups, school network referrals.',

        'What is the profit margin on tuition?': '60–85% if self-taught; lower if hiring teachers.',

        'Should I hire other teachers?': 'Yes if needed; ₹300–600 per hour or ₹8,000–20,000 monthly part-time.',

        'What is the best subject to teach?': 'Maths, Science, and English have the highest demand across all classes.',

        'How to handle parents’ expectations?': 'Regular test reports, monthly feedback, WhatsApp updates, and visible student progress.',

        'What is the electricity bill for 4 hours daily?': '₹800–2,000 depending on fans, lights, and projector usage.',

        'Can I run from home (living room)?': 'Yes for 10–20 students if space and noise control are manageable.',

        'How to increase fee without losing students?': 'Improve results, add study material, test series, and increase gradually (10–15% yearly).',

        'What is the average student retention?': '70–90% if teaching quality and results are consistent.',

        'How to start online classes as well?': 'Use Zoom/Google Meet + recorded sessions; price 20–30% lower than offline.',

        'What is the weekly work hours for a small centre?': '2–4 hours daily (evening batches), weekends optional.',

        'What is the expected monthly income?': '₹20,000–70,000 depending on 20–80 students and fee structure.',

        'Do I need GST registration?': 'Not required for small tuition centres under ₹20 lakh annual turnover.',

        'What is the risk of students leaving mid-term?': 'Moderate; reduce by offering monthly/quarterly fee plans and visible progress tracking.'
      };
    }


    // Default fallback for any business not listed
    return {
      'What is the estimated daily income for a $businessType in $location?': '₹800–3,000 profit initially depending on $budget, location, and demand.',

      'What is the total investment needed?': '₹30,000–1,50,000 for small setup; higher depending on scale and equipment.',

      'How many months to break even?': '6–12 months depending on customer flow, pricing, and management.',

      'What are the top 3 selling items/services?': 'Depends on $businessType and local demand; start by testing top 3 high-demand items.',

      'What license is required in $location?': 'Shop & Establishment license + industry-specific license (FSSAI for food, trade license for retail/services).',

      'What is the profit margin percentage?': '30–70% depending on business type (services higher, retail lower).',

      'How much for basic equipment?': '₹20,000–1,00,000 depending on business type and quality level.',

      'How many customers per day?': '15–50 customers depending on location and business category.',

      'What is the best time to open?': 'Depends on business type; generally 9 AM–9 PM or peak demand hours.',

      'How to market my business?': 'Google Business Profile, WhatsApp marketing, local posters, Instagram, word of mouth.',

      'What are monthly fixed expenses?': 'Rent ₹5k–30k, electricity ₹1k–5k, staff ₹0–20k depending on setup.',

      'How much raw material cost per day?': '₹300–2,000 depending on sales volume and business type.',

      'Should I start alone or with partner?': 'Start alone for better control, add partner only when scaling.',

      'Where to get supplies?': 'Local wholesale market in $location or nearby industrial markets.',

      'What is the average unit price?': '₹50–500 depending on product/service type.',

      'How to handle competition?': 'Focus on quality, service, customer experience instead of price wars.',

      'What is the risk in this business?': 'Low customer flow, competition, seasonal demand, and poor management.',

      'How to expand after 1 year?': 'Add new services/products, open second branch, or go online.',

      'Do I need a website?': 'Not required initially; start with WhatsApp, Instagram, and Google listing.',

      'What is the weekly profit estimate?': '₹3,000–15,000 depending on business scale and performance.'
    };
  }

  /// Chatbot for follow-up questions (optimized for 10 business types)
//   Future<String> askFollowUp({
//     required String businessType,
//     required String budget,
//     required String location,
//     required Map<String, String> planAnswers,
//     required String userQuery,
//   }) async {
//     // Convert plan answers to a condensed string for context
//     final planContext = planAnswers.entries.take(20).map((e) => '${e.key} → ${e.value}').join('\n');
//
//     final prompt = '''
// You are a strict business advisor for a $businessType business (Budget: $budget, Location: $location).
// Here is the existing plan:
// $planContext
//
// User asks: "$userQuery"
//
// RULES:
// - Answer ONLY the specific question asked about $businessType business
// - Use ₹ numbers and realistic ranges for $location
// - Keep reply under 2 sentences (max 35 words)
// - If not related to business, say: "I only answer questions about $businessType business."
// - Never repeat the entire plan, only answer the exact query
// ''';
//
//     try {
//       final response = await _model.generateContent([Content.text(prompt)]);
//       final answer = response.text?.trim() ?? "Could not answer. Please rephrase your question about $businessType business.";
//       return answer;
//     } catch (e) {
//       return 'AI service error. Please ask a simpler question about $businessType.';
//   }

  /// Compare two businesses
  Future<BusinessComparisonModel?> compareBusinesses({
    required String business1,
    required String business2,
    required String location,
  }) async {
    final prompt = '''
You are an expert AI Business Comparison Analyst specializing in the Indian market.

Your task is to compare two business ideas professionally and return highly realistic, data-driven business insights in a structured JSON format.

ANALYSIS REQUIREMENTS:
- Perform deep market research specifically for the given location.
- Provide unique, non-generic data tailored to the specific industry of each business.
- Analyze initial investment, profit potential, and risks based on current Indian market trends (2024-2025).
- Highlight the operational and scalability differences clearly.

Analyze both businesses deeply based on:
- Initial investment (realistic ranges in ₹)
- Monthly profit potential (realistic expectations)
- Daily sales potential
- Market demand
- Competition level
- Risk level
- Scalability
- Marketing difficulty
- Customer traffic
- Staff requirement
- Break-even time
- Beginner friendliness
- Long-term growth
- Operational complexity
- Location suitability
- Success probability
- Overall recommendation

Rules:
- Give practical and realistic estimates.
- Think like a real business consultant.
- Keep values believable for Indian markets.
- Compare both businesses fairly but highlight which one is better for a beginner vs an experienced entrepreneur.
- IMPORTANT: In the "winner" field, return the ACTUAL NAME of the winning business, NOT "Business 1" or "Business 2".
- Provide concise, insightful explanations.
- Do not use markdown inside the JSON values.
- Return JSON only.
- No extra text outside JSON.

COMPARE THESE BUSINESSES:
Business 1: ${business1}
Business 2: ${business2}
Location: ${location}

Return format:

{
  "comparison_summary": {
    "winner": "",
    "reason": "",
    "overall_score_business_1": 0,
    "overall_score_business_2": 0
  },
  "business_1": {
    "name": "${business1}",
    "investment": "",
    "monthly_profit": "",
    "daily_sales": "",
    "market_demand": "",
    "competition_level": "",
    "risk_level": "",
    "scalability": "",
    "marketing_difficulty": "",
    "customer_traffic": "",
    "staff_requirement": "",
    "break_even_time": "",
    "beginner_friendly_score": 0,
    "operational_complexity": "",
    "location_suitability": "",
    "long_term_growth": "",
    "success_probability": 0,
    "pros": [],
    "cons": [],
    "ai_insight": ""
  },
  "business_2": {
    "name": "${business2}",
    "investment": "",
    "monthly_profit": "",
    "daily_sales": "",
    "market_demand": "",
    "competition_level": "",
    "risk_level": "",
    "scalability": "",
    "marketing_difficulty": "",
    "customer_traffic": "",
    "staff_requirement": "",
    "break_even_time": "",
    "beginner_friendly_score": 0,
    "operational_complexity": "",
    "location_suitability": "",
    "long_term_growth": "",
    "success_probability": 0,
    "pros": [],
    "cons": [],
    "ai_insight": ""
  },
  "head_to_head": {
    "better_investment": "",
    "better_profit": "",
    "lower_risk": "",
    "better_scalability": "",
    "easier_to_start": "",
    "better_for_long_term": "",
    "better_for_small_budget": "",
    "best_for_beginners": "",
    "best_for_fast_growth": ""
  },
  "final_verdict": {
    "recommended_business": "",
    "why": "",
    "best_scenario": "",
    "avoid_if": ""
  }
}
''';

    try {
      print('Comparing: $business1 vs $business2 in $location');
      final raw = await _callGroq(prompt);
      final data = _cleanAndParseJson(raw);
      
      // Force user-provided names into the JSON to prevent AI generic naming
      if (data['business_1'] != null) data['business_1']['name'] = business1;
      if (data['business_2'] != null) data['business_2']['name'] = business2;
      
      return BusinessComparisonModel.fromJson(data);
    } catch (e) {
      print('Comparison generation error: $e. Using robust offline fallback comparison...');
      return _getFallbackComparison(business1, business2, location);
    }
  }

  BusinessComparisonModel _getFallbackComparison(String business1, String business2, String location) {
    // We can infer estimates based on names
    Map<String, dynamic> getDetails(String name) {
      final n = name.toLowerCase();
      if (n.contains('kirana') || n.contains('grocery') || n.contains('general')) {
        return {
          "name": name,
          "investment": "₹3,00,000 - ₹5,00,000",
          "monthly_profit": "₹45,000 - ₹75,000",
          "daily_sales": "₹10,000 - ₹15,000",
          "market_demand": "Very High (Daily Essentials)",
          "competition_level": "High (Local Dukaans & Apps)",
          "risk_level": "Low",
          "scalability": "Medium",
          "marketing_difficulty": "Low",
          "customer_traffic": "High",
          "staff_requirement": "1-2 Helpers",
          "break_even_time": "6 - 9 Months",
          "beginner_friendly_score": 8,
          "operational_complexity": "Medium (Inventory heavy)",
          "location_suitability": "Residential complexes",
          "long_term_growth": "Stable",
          "success_probability": 85,
          "pros": ["Continuous daily demand", "Not affected by recessions", "Cash-flow positive from day one"],
          "cons": ["Heavy competition", "Low profit margins on branded goods", "Long working hours"],
          "ai_insight": "Kirana is a highly stable business in $location. Differentiate by providing quick 10-minute free home delivery."
        };
      } else if (n.contains('bakery') || n.contains('cake') || n.contains('sweets')) {
        return {
          "name": name,
          "investment": "₹2,50,000 - ₹4,00,000",
          "monthly_profit": "₹50,000 - ₹90,000",
          "daily_sales": "₹8,000 - ₹12,000",
          "market_demand": "High",
          "competition_level": "Medium",
          "risk_level": "Medium",
          "scalability": "High",
          "marketing_difficulty": "Medium",
          "customer_traffic": "Medium-High",
          "staff_requirement": "1 Chef & 1 Helper",
          "break_even_time": "6 - 8 Months",
          "beginner_friendly_score": 7,
          "operational_complexity": "Medium-High (Perishable goods)",
          "location_suitability": "Commercial street or market area",
          "long_term_growth": "Strong",
          "success_probability": 78,
          "pros": ["High profit margins on cakes", "Strong repeat purchases", "Great event/party orders potential"],
          "cons": ["Wastage of fresh items", "Hiring a skilled chef is critical", "Strict food license hygiene standard"],
          "ai_insight": "A bakery offers great branding potential in $location. Focus on high-margin customized cakes."
        };
      } else if (n.contains('tea') || n.contains('stall') || n.contains('chai') || n.contains('cafe') || n.contains('coffee')) {
        return {
          "name": name,
          "investment": "₹80,000 - ₹1,50,000",
          "monthly_profit": "₹35,000 - ₹60,000",
          "daily_sales": "₹3,000 - ₹5,000",
          "market_demand": "Extremely High (Daily consumption)",
          "competition_level": "High",
          "risk_level": "Low",
          "scalability": "High (Franchise model)",
          "marketing_difficulty": "Low",
          "customer_traffic": "Very High",
          "staff_requirement": "1 Assistant",
          "break_even_time": "2 - 4 Months",
          "beginner_friendly_score": 9,
          "operational_complexity": "Low",
          "location_suitability": "Office parks, bus stands, or college gates",
          "long_term_growth": "Excellent",
          "success_probability": 90,
          "pros": ["Very low initial capital", "Fastest break-even period", "Extremely high daily cash transaction volume"],
          "cons": ["High competition on street-level", "Heavily reliant on physical location", "Low average transaction size"],
          "ai_insight": "Perfect for small budgets in $location. Differentiate with premium ginger-cardamom taste and hygiene."
        };
      } else if (n.contains('medical') || n.contains('pharmacy') || n.contains('chemist')) {
        return {
          "name": name,
          "investment": "₹4,00,000 - ₹7,00,000",
          "monthly_profit": "₹60,000 - ₹1,20,000",
          "daily_sales": "₹12,000 - ₹20,000",
          "market_demand": "Very High (Essential Services)",
          "competition_level": "Medium-High",
          "risk_level": "Low",
          "scalability": "High",
          "marketing_difficulty": "Low",
          "customer_traffic": "High",
          "staff_requirement": "1 Registered Pharmacist",
          "break_even_time": "6 - 9 Months",
          "beginner_friendly_score": 6,
          "operational_complexity": "High (Licenses & medicine management)",
          "location_suitability": "Near local clinics or hospitals",
          "long_term_growth": "Stable",
          "success_probability": 88,
          "pros": ["Recession-proof business", "High customer lifetime value", "Great margin on OTC and generic drugs"],
          "cons": ["Requires drug license & qualification", "Strict inventory expiry management", "Tied up capital in inventory"],
          "ai_insight": "A medical shop near hospitals in $location is a goldmine. Maintain strong ties with local doctors."
        };
      } else if (n.contains('salon') || n.contains('parlor') || n.contains('parlour') || n.contains('spa') || n.contains('hair')) {
        return {
          "name": name,
          "investment": "₹1,50,000 - ₹3,00,000",
          "monthly_profit": "₹40,000 - ₹80,000",
          "daily_sales": "₹4,000 - ₹7,000",
          "market_demand": "High (Grooming essentials)",
          "competition_level": "Medium",
          "risk_level": "Low",
          "scalability": "Medium-High",
          "marketing_difficulty": "Medium",
          "customer_traffic": "Medium",
          "staff_requirement": "1 Stylist & 1 Assistant",
          "break_even_time": "5 - 7 Months",
          "beginner_friendly_score": 8,
          "operational_complexity": "Medium (Service-based)",
          "location_suitability": "Residential streets",
          "long_term_growth": "Good",
          "success_probability": 80,
          "pros": ["Very high service margins (up to 70%)", "Recurring monthly customer base", "Low product inventory holding cost"],
          "cons": ["Stylist retention is a challenge", "Highly dependent on skilled staff", "Initial marketing push required"],
          "ai_insight": "Offer loyalty packages and premium styling to retain $location clients."
        };
      } else if (n.contains('xerox') || n.contains('print') || n.contains('stationery') || n.contains('photocopy')) {
        return {
          "name": name,
          "investment": "₹1,00,000 - ₹2,00,000",
          "monthly_profit": "₹25,000 - ₹45,000",
          "daily_sales": "₹2,500 - ₹4,000",
          "market_demand": "Medium-High (Academic/Legal)",
          "competition_level": "Medium",
          "risk_level": "Low",
          "scalability": "Low-Medium",
          "marketing_difficulty": "Low",
          "customer_traffic": "High",
          "staff_requirement": "1 Operator",
          "break_even_time": "4 - 6 Months",
          "beginner_friendly_score": 9,
          "operational_complexity": "Low",
          "location_suitability": "Near universities, schools, or courts",
          "long_term_growth": "Moderate",
          "success_probability": 85,
          "pros": ["Simple operations, beginner friendly", "High margin on spiral binding & color prints", "Continuous student stream"],
          "cons": ["Machine maintenance & downtime", "Low average bill value", "Paper price fluctuations"],
          "ai_insight": "Choose college gates in $location. Package printing with cheap stationery to increase average order value."
        };
      } else if (n.contains('cloth') || n.contains('garment') || n.contains('fashion') || n.contains('boutique') || n.contains('dress') || n.contains('retail')) {
        return {
          "name": name,
          "investment": "₹2,00,000 - ₹4,50,000",
          "monthly_profit": "₹45,000 - ₹90,000",
          "daily_sales": "₹6,000 - ₹10,000",
          "market_demand": "High",
          "competition_level": "High",
          "risk_level": "Medium",
          "scalability": "High",
          "marketing_difficulty": "Medium-High",
          "customer_traffic": "Medium",
          "staff_requirement": "1 Sales Assistant",
          "break_even_time": "6 - 9 Months",
          "beginner_friendly_score": 7,
          "operational_complexity": "Medium (Fashion lifecycle)",
          "location_suitability": "Main commercial markets",
          "long_term_growth": "Strong",
          "success_probability": 75,
          "pros": ["Excellent profit margins on premium designs", "Fun and highly scalable business", "High festival demand spikes"],
          "cons": ["Unsold inventory/dead stock risk", "Fast-changing fashion trends", "Heavy online competition"],
          "ai_insight": "A clothing store in $location should focus on high-quality wedding and festive collections to compete with online apps."
        };
      } else {
        return {
          "name": name,
          "investment": "₹1,50,000 - ₹3,00,000",
          "monthly_profit": "₹30,000 - ₹55,000",
          "daily_sales": "₹4,000 - ₹7,000",
          "market_demand": "Medium-High",
          "competition_level": "Medium",
          "risk_level": "Medium",
          "scalability": "Medium",
          "marketing_difficulty": "Medium",
          "customer_traffic": "Medium",
          "staff_requirement": "1 Helper",
          "break_even_time": "5 - 8 Months",
          "beginner_friendly_score": 8,
          "operational_complexity": "Medium",
          "location_suitability": "Local market center",
          "long_term_growth": "Steady",
          "success_probability": 80,
          "pros": ["Consistent local demand", "Good profit margins", "Highly manageable operations"],
          "cons": ["Slight seasonal variation", "Requires regular marketing", "Initial setup delays"],
          "ai_insight": "A very viable option in $location. Focus on strong customer relationship building."
        };
      }
    }

    final detail1 = getDetails(business1);
    final detail2 = getDetails(business2);

    // Dynamic winner calculation
    final s1 = detail1['success_probability'] as int;
    final s2 = detail2['success_probability'] as int;
    final winner = s1 >= s2 ? business1 : business2;
    final loser = s1 >= s2 ? business2 : business1;

    return BusinessComparisonModel(
      comparisonSummary: ComparisonSummary(
        winner: winner,
        reason: "$winner is generally easier to launch, breaks even faster, and has a lower overall operational complexity in $location.",
        overallScoreBusiness1: s1,
        overallScoreBusiness2: s2,
      ),
      business1: BusinessDetail.fromJson(detail1),
      business2: BusinessDetail.fromJson(detail2),
      headToHead: HeadToHead(
        betterInvestment: s1 >= s2 ? business2 : business1,
        betterProfit: s1 >= s2 ? business1 : business2,
        lowerRisk: s1 >= s2 ? business1 : business2,
        betterScalability: s1 >= s2 ? business2 : business1,
        easierToStart: s1 >= s2 ? business1 : business2,
        betterForLongTerm: s1 >= s2 ? business2 : business1,
        betterForSmallBudget: s1 >= s2 ? business1 : business2,
        bestForBeginners: s1 >= s2 ? business1 : business2,
        bestForFastGrowth: s1 >= s2 ? business2 : business1,
      ),
      finalVerdict: FinalVerdict(
        recommendedBusiness: winner,
        why: "$winner has higher local footfall demand and presents a more reliable cash flow pattern.",
        bestScenario: "Opening a standard scale unit near main crossroads in $location with a unique local value offer.",
        avoidIf: "Do not open $loser if you are short on initial startup capital or cannot manage complex daily stock inventory.",
      ),
    );
  }

  Map<String, dynamic> _cleanAndParseJson(String rawText) {
    String cleaned = rawText.trim();
    
    // Find first { and last }
    int jsonStart = cleaned.indexOf('{');
    int jsonEnd = cleaned.lastIndexOf('}') + 1;
    if (jsonStart == -1 || jsonEnd <= jsonStart) {
      throw FormatException('No valid JSON object found in response');
    }
    
    String jsonStr = cleaned.substring(jsonStart, jsonEnd);

    // Escape control characters inside JSON strings first
    jsonStr = _sanitizeJsonString(jsonStr);

    // 1. Repair LLM specific bracket issue where curly braces in list items got replaced with brackets:
    // e.g. "why": "..." ] instead of "why": "..." }
    jsonStr = jsonStr.replaceAllMapped(
      RegExp(r'"why"\s*:\s*"([^"]*)"\s*\]'),
      (match) => '"why": "${match.group(1)}"}'
    );

    // General cleanup for invalid trailing commas inside lists or maps
    jsonStr = jsonStr.replaceAllMapped(
      RegExp(r',(\s*[\]\}])'),
      (match) => match.group(1)!
    );

    try {
      return Map<String, dynamic>.from(jsonDecode(jsonStr));
    } catch (e) {
      print('Failed parsing cleaned JSON: $jsonStr\nError: $e');
      rethrow;
    }
  }

  String _sanitizeJsonString(String jsonStr) {
    final sb = StringBuffer();
    bool insideString = false;
    bool escaped = false;
    for (int i = 0; i < jsonStr.length; i++) {
      final char = jsonStr[i];
      if (escaped) {
        sb.write(char);
        escaped = false;
        continue;
      }
      if (char == '\\') {
        sb.write(char);
        escaped = true;
        continue;
      }
      if (char == '"') {
        insideString = !insideString;
        sb.write(char);
        continue;
      }
      if (insideString) {
        if (char == '\n') {
          sb.write('\\n');
        } else if (char == '\r') {
          sb.write('\\r');
        } else if (char == '\t') {
          sb.write('\\t');
        } else {
          sb.write(char);
        }
      } else {
        sb.write(char);
      }
    }
    return sb.toString();
  }

  CompetitorIntel _getFallbackCompetitorIntel(String businessName, String location) {
    final type = businessName.toLowerCase();
    
    if (type.contains('tea') || type.contains('stall') || type.contains('chai') || type.contains('cafe') || type.contains('coffee')) {
      return CompetitorIntel(
        topCompetitors: [
          {'name': 'Local Tea Tapri / Coffee Shops', 'threat': 'High', 'why': 'Strong neighborhood presence and highly established daily customer habits.'},
          {'name': 'Chaayos / Chai Point', 'threat': 'Medium', 'why': 'Premium pricing but highly trusted brand and hygienic delivery standards.'},
          {'name': 'Cafe Coffee Day / Starbucks', 'threat': 'Low', 'why': 'Expensive, caters to a highly premium segment rather than daily standard consumers.'},
          {'name': 'Blue Tokai / Third Wave Coffee', 'threat': 'Low', 'why': 'Specialty premium coffee focus with limited mass audience overlap.'},
        ],
        winningPoints: [
          'Serve premium hygiene and unique signature flavor infusions (like Cardamom, Saffron).',
          'Create a highly cozy, Instagrammable seating area with warm lighting.',
          'Introduce fast-moving fresh snack combos (Bun Maska, Peri-peri Fries).',
          'Provide reliable free delivery to nearby offices and retail shops within 500m.',
          'Implement a digital loyalty card (buy 9 coffees/teas, get 10th free).'
        ],
        mustHaveFeatures: [
          'WhatsApp ordering catalog with pre-order options.',
          'Stunning neon signage for high evening visibility.',
          'Cozy wooden benches and outdoor warm aesthetic.',
          'UPI QR code prominently displayed at billing and tables.'
        ],
        unfairAdvantage: 'Hyper-local community atmosphere, cozy physical space, and customized taste profiles that giant franchises cannot replicate.',
        biggestRisk: 'High rent in prime locations. Mitigate by optimizing floor utilization and high table turnover.',
      );
    } else if (type.contains('bakery') || type.contains('cake') || type.contains('sweets')) {
      return CompetitorIntel(
        topCompetitors: [
          {'name': 'Mio Amore / Monginis', 'threat': 'High', 'why': 'Massive franchise network, extremely cheap pricing, and strong brand recognition.'},
          {'name': 'Bakingo / Ferns N Petals', 'threat': 'Medium', 'why': 'Dominant online presence and highly optimized delivery network.'},
          {'name': 'Premium local designer bakeries', 'threat': 'Medium', 'why': 'Established reputation for custom event and birthday cakes.'},
        ],
        winningPoints: [
          'Specialize in premium, aesthetic custom cakes for birthdays & events.',
          'Offer live cake icing theatre where kids/families can watch.',
          'Develop a signature health range (gluten-free, sugar-free oats cookies).',
          'Establish strong partnerships with local event planners and caterers.',
          'Run high-quality Instagram reels showcasing cake decorations.'
        ],
        mustHaveFeatures: [
          'Digital interactive cake design catalog.',
          'FSSAI compliance displayed prominently.',
          'Temperature-controlled display cases.',
          'Custom packaging with premium ribbons.'
        ],
        unfairAdvantage: 'High creativity, bespoke customizations, and absolute freshness that mass factories can\'t match.',
        biggestRisk: 'High ingredient spoilage. Mitigate by implementing strict FIFO tracking and order-on-demand for exotic ingredients.',
      );
    } else if (type.contains('salon') || type.contains('parlor') || type.contains('parlour') || type.contains('spa') || type.contains('hair')) {
      return CompetitorIntel(
        topCompetitors: [
          {'name': 'Geetanjali / Naturals Salon', 'threat': 'High', 'why': 'Premium brand image, highly skilled professionals, and loyal luxury clientele.'},
          {'name': 'Urban Company (at-home services)', 'threat': 'Medium', 'why': 'Extreme convenience of getting premium beauty services right at home.'},
          {'name': 'Local neighborhood salons', 'threat': 'Medium', 'why': 'Cheap pricing and established personal relationships with local residents.'},
        ],
        winningPoints: [
          'Offer a high-end luxury feel with calming aromatherapy and soft music.',
          'Implement a subscription membership package for monthly regulars.',
          'Train staff in premium hospitality and specialized skin/hair treatments.',
          'Run dynamic weekday discounts (Tuesday/Wednesday) to boost off-peak traffic.',
          'Use high-quality, branded products and display them transparently.'
        ],
        mustHaveFeatures: [
          'Online appointment booking link via WhatsApp/Instagram.',
          'Premium salon chairs and specialized aesthetic lighting.',
          'Selfie spot with beautiful neon logo and ring light.',
          'Complimentary green tea or coffee for waiting guests.'
        ],
        unfairAdvantage: 'Ultra-personalized physical care, warm hospitality, and community feel that at-home app services completely lack.',
        biggestRisk: 'High staff turnover. Mitigate by offering fair commission incentives and a supportive work culture.',
      );
    } else if (type.contains('medical') || type.contains('pharmacy') || type.contains('chemist')) {
      return CompetitorIntel(
        topCompetitors: [
          {'name': 'Apollo Pharmacy / Medplus', 'threat': 'High', 'why': 'Massive product availability, deep discounts, and highly trusted corporate names.'},
          {'name': 'Tata 1mg / Netmeds', 'threat': 'Medium', 'why': 'Extremely convenient online ordering with attractive home-delivery discounts.'},
          {'name': 'Local hospital-attached chemist shops', 'threat': 'Medium', 'why': 'Captive customer audience coming directly from doctors and emergency units.'},
        ],
        winningPoints: [
          'Offer 100% stock availability for chronic disease medications.',
          'Provide free home delivery to senior citizens in the neighborhood.',
          'Suggest high-margin generic equivalents ethically to save customers money.',
          'Conduct free weekend health checkups (BP/Sugar) to build community trust.',
          'Maintain an organized, computer-tracked inventory to minimize customer wait time.'
        ],
        mustHaveFeatures: [
          'Drug License prominently displayed.',
          'Professional digital inventory and billing system.',
          'Reliable cold-chain refrigerator for vaccines/insulin.',
          'Dedicated senior citizen priority service desk.'
        ],
        unfairAdvantage: 'Immediate physical access, warm personal guidance, and localized trust in emergency times.',
        biggestRisk: 'Deep online discounts. Mitigate by matching reasonable margins and emphasizing immediate availability and home delivery.',
      );
    } else if (type.contains('xerox') || type.contains('print') || type.contains('stationery') || type.contains('photocopy')) {
      return CompetitorIntel(
        topCompetitors: [
          {'name': 'Local large print shops', 'threat': 'High', 'why': 'Heavy-duty industrial printers offering extremely cheap per-page rates.'},
          {'name': 'Online custom printing portals', 'threat': 'Medium', 'why': 'Convenient custom merchandise printing with home delivery.'},
        ],
        winningPoints: [
          'Provide high-speed, bulk printing at extremely competitive rates.',
          'Offer value-added services like spiral binding, laminating, and scanning.',
          'Stock a curated range of high-quality office & school stationery.',
          'Set up an email/WhatsApp-to-print channel for zero-waiting pick-up.',
          'Partner with local schools, colleges, and coaching centers for bulk jobs.'
        ],
        mustHaveFeatures: [
          'High-capacity commercial multi-function printers.',
          'Fast internet terminal for customer document access.',
          'Lamination and heavy-duty binding machines.',
          'Digital catalog for printing templates.'
        ],
        unfairAdvantage: 'Instant turnaround, tactile validation of paper quality, and personal assistance for formatting documents.',
        biggestRisk: 'Paperless digital trend. Mitigate by diversifying into custom merchandise printing (mugs, t-shirts, gifts).',
      );
    } else if (type.contains('cloth') || type.contains('garment') || type.contains('fashion') || type.contains('boutique') || type.contains('dress') || type.contains('retail')) {
      return CompetitorIntel(
        topCompetitors: [
          {'name': 'Zudio / Max Fashion', 'threat': 'High', 'why': 'Unbeatable mass-market pricing on trendy clothing with large physical showrooms.'},
          {'name': 'Myntra / Ajio', 'threat': 'High', 'why': 'Endless design options, easy return policies, and massive online convenience.'},
          {'name': 'Established local clothing showrooms', 'threat': 'Medium', 'why': 'Strong local brand history and massive wedding/festive season footfall.'},
        ],
        winningPoints: [
          'Curate unique, trendy weekly collections rather than bulk seasonal stock.',
          'Offer personalized styling advice and on-the-spot alteration services.',
          'Create a premium, boutique ambiance with aesthetic trial rooms.',
          'Run targeted social media ads showing live trials of new arrivals.',
          'Provide a highly flexible exchange policy to build customer confidence.'
        ],
        mustHaveFeatures: [
          'Spacious, well-lit trial rooms with full-length mirrors.',
          'Dynamic window display with trendy mannequins.',
          'Aesthetic Instagrammable interior backdrop.',
          'Digital billing and custom loyalty rewards program.'
        ],
        unfairAdvantage: 'Tactile touch-and-feel shopping experience, immediate alterations, and personalized styling recommendations.',
        biggestRisk: 'Dead inventory (unsold fashion). Mitigate by buying in smaller batches and holding quick stock clearance sales.',
      );
    } else {
      return CompetitorIntel(
        topCompetitors: [
          {'name': 'BigBasket / Blinkit', 'threat': 'High', 'why': 'Deep pockets and extreme logistics speed.'},
          {'name': 'Reliance Smart / JioMart', 'threat': 'High', 'why': 'Massive scale and lowest procurement costs.'},
          {'name': 'Local Supermarkets', 'threat': 'Medium', 'why': 'Existing neighborhood trust and physical presence.'},
        ],
        winningPoints: [
          'Master local delivery within 500 meters under 10 minutes.',
          'Stock 20% niche items that big apps ignore (local grains, puja items).',
          'Use personal WhatsApp relationship marketing instead of ads.',
          'Enable digital Udhaar for the top 50 loyal customers.',
          'Optimize procurement from local mandis to keep margins high.'
        ],
        mustHaveFeatures: [
          'Interactive WhatsApp Catalog.',
          'UPI QR code prominently displayed.',
          'Fast local home delivery system.',
          'Monthly subscription for essentials (milk, bread).'
        ],
        unfairAdvantage: 'Hyper-local physical presence and personal trust that allows offering services like "Udhaar" and custom orders.',
        biggestRisk: 'Price wars from giants like Blinkit. Avoid by focusing on service quality and unique local inventory.',
      );
    }
  }
  }

