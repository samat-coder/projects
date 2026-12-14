import 'dart:convert';

class MarketAlert {
  final String id;
  final String title;
  final String message;
  final String businessType;
  final DateTime date;
  final String priority; // 'high', 'medium', 'low'
  final String type; // 'trend', 'competitor', 'opportunity', 'warning'
  final bool isRead;

  MarketAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.businessType,
    required this.date,
    this.priority = 'medium',
    this.type = 'trend',
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'business_type': businessType,
        'date': date.toIso8601String(),
        'priority': priority,
        'type': type,
        'is_read': isRead,
      };

  factory MarketAlert.fromJson(Map<String, dynamic> json) => MarketAlert(
        id: json['id'],
        title: json['title'],
        message: json['message'],
        businessType: json['business_type'],
        date: DateTime.parse(json['date']),
        priority: json['priority'] ?? 'medium',
        type: json['type'] ?? 'trend',
        isRead: json['is_read'] ?? false,
      );

  MarketAlert copyWith({bool? isRead}) {
    return MarketAlert(
      id: id,
      title: title,
      message: message,
      businessType: businessType,
      date: date,
      priority: priority,
      type: type,
      isRead: isRead ?? this.isRead,
    );
  }
}
