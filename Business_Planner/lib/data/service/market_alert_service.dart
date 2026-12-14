import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/plan_model.dart';
import 'storage_service.dart';
import 'gemini_service.dart';
import 'notification_service.dart';

class MarketAlertService {
  static const String _groqBaseUrl =
      'https://api.groq.com/openai/v1/chat/completions';
  // static const String _groqModel = 'llama-3.3-70b-versatile';
  static const String _groqModel = 'openai/gpt-oss-120b';
  static const String _businessTypeKey = 'market_alert_business_type';
  static const String _locationKey = 'market_alert_location';

  final NotificationService _notificationService = NotificationService.instance;
  final GeminiProvider _provider = GeminiProvider();

  /// Fetches market alerts for all enabled businesses and shows local notifications.
  Future<void> fetchAndNotifyAll() async {
    try {
      final SharedPreferences preferences = await SharedPreferences.getInstance();
      final bool isEnabled = preferences.getBool('market_alerts_master') ?? true;
      if (!isEnabled) return;

      final String? togglesJson = preferences.getString('business_market_toggles');
      Map<String, bool> businessToggles = {};
      if (togglesJson != null) {
        businessToggles = Map<String, bool>.from(json.decode(togglesJson));
      }

      final List<BusinessPlanReport> plans = PlanStorageService().getAllPlans();
      
      for (final plan in plans) {
        final bool isBusinessEnabled = businessToggles[plan.businessName] ?? true;
        if (isBusinessEnabled) {
          final alerts = await fetchThreeAlerts(plan.businessName, plan.location);
          if (alerts != null) {
            for (final alert in alerts) {
              await _notificationService.showInstantNotification(
                id: (plan.businessName + alert['title']).hashCode,
                title: '${alert['title']} - ${plan.businessName}',
                body: alert['message'],
              );
            }
          }
        }
      }
    } catch (_) {}
  }

  Future<List<dynamic>?> fetchThreeAlerts(String businessType, String location) async {
    try {
      final String prompt = '''
You are a real-time market analyst for a "$businessType" business located in "$location", India.
Generate exactly 3 DISTINCT, HIGHLY SPECIFIC, and REALISTIC market alerts for today.
DO NOT use generic examples. The alerts MUST be tailored specifically to the products, services, and daily operations of a "$businessType".
Use ONLY Simple English. No Hindi, No Hinglish.
The alerts must cover these three categories:
1. Competition Alert: A specific action taken by a local competitor affecting a $businessType.
2. Discount Alert: A specific promotional offer or discount in the local market relevant to a $businessType.
3. Market Price/Trend: A specific price change or supply chain issue affecting $businessType inventory.

Return JSON only as a list of objects:
[
  {
    "title": "Competition Alert",
    "message": "Specific detail in simple English...",
    "priority": "high",
    "type": "warning"
  },
  {
    "title": "Discount Alert",
    "message": "Specific detail in simple English...",
    "priority": "medium",
    "type": "opportunity"
  },
  {
    "title": "Market Price Alert",
    "message": "Specific detail in simple English...",
    "priority": "high",
    "type": "trend"
  }
]
''';

      final http.Response response = await http.post(
        Uri.parse(_groqBaseUrl),
        headers: <String, String>{
          'Authorization': 'Bearer ${_provider.apiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': _groqModel,
          'messages': [{'role': 'user', 'content': prompt}],
          'max_tokens': 400,
          'temperature': 0.85,
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String rawText = data['choices'][0]['message']['content'];
        final String jsonString = _extractJsonArray(rawText);
        return jsonDecode(jsonString) as List<dynamic>;
      }
    } catch (_) {}
    return _getLocalFallbackAlerts(businessType, location);
  }

  List<Map<String, dynamic>> _getLocalFallbackAlerts(String businessType, String location) {
    final type = businessType.toLowerCase();
    
    if (type.contains('kirana') || type.contains('grocery') || type.contains('general')) {
      return [
        {
          "title": "Competition Alert",
          "message": "A nearby wholesale supermarket in $location has announced a weekend price drop on staple foods, temporarily reducing local footfall. Offer free home delivery to retain regulars.",
          "priority": "high",
          "type": "warning"
        },
        {
          "title": "Discount Alert",
          "message": "Local dairy distributors are running a 3-day promotional scheme: Buy 10 crates of premium milk/paneer and get 1 crate free.",
          "priority": "medium",
          "type": "opportunity"
        },
        {
          "title": "Market Price Alert",
          "message": "Edible oil prices have experienced a minor hike of 4% due to state-level supply transport challenges. Consider adjusting selling margins slightly.",
          "priority": "high",
          "type": "trend"
        }
      ];
    } else if (type.contains('bakery') || type.contains('cake') || type.contains('sweets')) {
      return [
        {
          "title": "Competition Alert",
          "message": "A rival bakery in $location has launched a trendy 'Buy 1 Get 1 Free' campaign on all artisanal sourdough bread and fresh cupcakes after 7 PM.",
          "priority": "high",
          "type": "warning"
        },
        {
          "title": "Discount Alert",
          "message": "A major local packaging vendor is offering a flat 15% discount on custom-printed eco-friendly pastry boxes for orders above 500 units.",
          "priority": "medium",
          "type": "opportunity"
        },
        {
          "title": "Market Price Alert",
          "message": "Premium unsalted butter prices have surged by 6% in local markets. Plan bulk purchasing early to secure current rates.",
          "priority": "high",
          "type": "trend"
        }
      ];
    } else if (type.contains('tea') || type.contains('stall') || type.contains('chai') || type.contains('cafe') || type.contains('coffee')) {
      return [
        {
          "title": "Competition Alert",
          "message": "A new modern tea chain has opened within 300 meters, offering comfortable indoor seating and playing ambient music. Counter this with friendly customer service and quick service.",
          "priority": "high",
          "type": "warning"
        },
        {
          "title": "Discount Alert",
          "message": "Local kulhad (clay cup) suppliers are offering a bulk discount: 20% off on eco-friendly clay cups for orders exceeding 2,000 units.",
          "priority": "medium",
          "type": "opportunity"
        },
        {
          "title": "Market Price Alert",
          "message": "Standard milk supply prices are holding stable, but premium cardamom/ginger prices have risen by 8% in $location wholesale markets.",
          "priority": "high",
          "type": "trend"
        }
      ];
    } else if (type.contains('medical') || type.contains('pharmacy') || type.contains('chemist')) {
      return [
        {
          "title": "Competition Alert",
          "message": "An online pharmacy is targeting $location with advertisements for guaranteed 10% cashbacks and free delivery. Highlight your instant 15-minute home delivery option.",
          "priority": "high",
          "type": "warning"
        },
        {
          "title": "Discount Alert",
          "message": "A major pharmaceutical distributor is offering an extra 8% margin scheme on standard multi-vitamin and immune-booster wellness products.",
          "priority": "medium",
          "type": "opportunity"
        },
        {
          "title": "Market Price Alert",
          "message": "Seasonal increase in cough, cold, and allergy medicine demand is expected over the next two weeks. Maintain sufficient buffer stock.",
          "priority": "high",
          "type": "trend"
        }
      ];
    } else if (type.contains('salon') || type.contains('parlor') || type.contains('parlour') || type.contains('spa') || type.contains('hair')) {
      return [
        {
          "title": "Competition Alert",
          "message": "A beauty franchise in $location is running pre-bridal and grooming packages with active local social media ads. Showcase your hair spa styling options.",
          "priority": "high",
          "type": "warning"
        },
        {
          "title": "Discount Alert",
          "message": "A high-end cosmetic brand distributor is offering a salon-only flat 18% discount on professional hair coloring and spa treatment products.",
          "priority": "medium",
          "type": "opportunity"
        },
        {
          "title": "Market Price Alert",
          "message": "Commercial electricity tariff adjustments might increase salon utility costs by 5%. Consider upgrading to energy-efficient LED spot lighting.",
          "priority": "high",
          "type": "trend"
        }
      ];
    } else if (type.contains('xerox') || type.contains('print') || type.contains('stationery') || type.contains('photocopy')) {
      return [
        {
          "title": "Competition Alert",
          "message": "A close-by stationery shop has installed a brand new high-speed color printer. Compete on cheap spiral binding and prompt PDF printing via email/WhatsApp.",
          "priority": "high",
          "type": "warning"
        },
        {
          "title": "Discount Alert",
          "message": "A regional paper mill supplier is offering a premium paper bundle deal: Buy 20 cartons of A4 paper and get 2 cartons free.",
          "priority": "medium",
          "type": "opportunity"
        },
        {
          "title": "Market Price Alert",
          "message": "Imported print toner and ink cartilage prices have risen by 5%. Negotiate custom refills early with local vendors.",
          "priority": "high",
          "type": "trend"
        }
      ];
    } else if (type.contains('cloth') || type.contains('garment') || type.contains('fashion') || type.contains('boutique') || type.contains('dress') || type.contains('retail')) {
      return [
        {
          "title": "Competition Alert",
          "message": "A rival apparel shop has launched an aggressive seasonal clearance sale with heavy banner signage, capturing passing footfall. Launch new weekend custom fits.",
          "priority": "high",
          "type": "warning"
        },
        {
          "title": "Discount Alert",
          "message": "Wholesale clothing manufacturers are giving a flat 12% cash discount on early booking of premium festive apparel.",
          "priority": "medium",
          "type": "opportunity"
        },
        {
          "title": "Market Price Alert",
          "message": "High-quality cotton fabric sourcing prices have slightly hardened due to seasonal yarn production delays. Plan your stock replenishments accordingly.",
          "priority": "high",
          "type": "trend"
        }
      ];
    } else {
      return [
        {
          "title": "Competition Alert",
          "message": "Local competitor has increased standard operating hours, gaining traction with early commuters. Optimize your service responsiveness to counter this.",
          "priority": "high",
          "type": "warning"
        },
        {
          "title": "Discount Alert",
          "message": "A primary supplier is running a promotional clearance: Buy standard equipment or inventory and receive a flat 10% cashback.",
          "priority": "medium",
          "type": "opportunity"
        },
        {
          "title": "Market Price Alert",
          "message": "General supply chain and logistics costs in $location have risen by 3%. Optimize inventory management to reduce unnecessary transport fees.",
          "priority": "high",
          "type": "trend"
        }
      ];
    }
  }

  /// Extracts the first JSON array from a model response string.
  String _extractJsonArray(String input) {
    final String cleaned = input.replaceAll('```json', '').replaceAll('```', '');
    final int start = cleaned.indexOf('[');
    final int end = cleaned.lastIndexOf(']');

    if (start == -1 || end == -1 || end < start) {
      return '[]';
    }

    return cleaned.substring(start, end + 1);
  }

  /// Reads the last saved business context for background market alerts.
  Future<Map<String, String>> getSavedContext() async {
    try {
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      return <String, String>{
        'businessType': preferences.getString(_businessTypeKey) ?? '',
        'location': preferences.getString(_locationKey) ?? '',
      };
    } catch (_) {
      return <String, String>{'businessType': '', 'location': ''};
    }
  }

  /// Extracts the first JSON object from a model response string.
  String _extractJsonObject(String input) {
    final String cleaned = input.replaceAll('```json', '').replaceAll('```', '');
    final int start = cleaned.indexOf('{');
    final int end = cleaned.lastIndexOf('}');

    if (start == -1 || end == -1 || end < start) {
      return '{}';
    }

    return cleaned.substring(start, end + 1);
  }
}
