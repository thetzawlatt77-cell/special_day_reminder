import 'package:flutter/material.dart';
import 'color_theme.dart';

enum SpecialDayCategory {
  birthday,
  anniversary,
  graduation,
  custom,
}

class SpecialDay {
  final String id;
  final String title;
  final String personName;
  final DateTime date;
  final bool isRecurring;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SpecialDayCategory category;
  final ColorTheme colorTheme;

  SpecialDay({
    required this.id,
    required this.title,
    required this.personName,
    required this.date,
    this.isRecurring = true,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.category = SpecialDayCategory.custom,
    this.colorTheme = const ColorTheme(
      type: ColorThemeType.classic,
      name: 'Classic',
      cardColor: Color(0xFFF5F5F5),
      textColor: Color(0xFF333333),
      wishButtonColor: Color(0xFFFF5722),
      wishButtonTextColor: Colors.white,
    ),
  });

  // Convert to Map for storage
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'personName': personName,
      'date': date.millisecondsSinceEpoch,
      'isRecurring': isRecurring,
      'notes': notes,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
      'category': category.index,
      'colorTheme': colorTheme.toMap(),
    };
  }

  // Create from Map
  factory SpecialDay.fromMap(Map<String, dynamic> map) {
    return SpecialDay(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      personName: map['personName'] ?? '',
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] ?? 0),
      isRecurring: map['isRecurring'] ?? true,
      notes: map['notes'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] ?? 0),
      category: SpecialDayCategory.values[map['category'] ?? 3], // Default to custom
      colorTheme: map['colorTheme'] != null 
          ? ColorTheme.fromMap(Map<String, dynamic>.from(map['colorTheme']))
          : ColorTheme.predefinedThemes.first, // Default to classic
    );
  }

  // Copy with method for updates
  SpecialDay copyWith({
    String? id,
    String? title,
    String? personName,
    DateTime? date,
    bool? isRecurring,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    SpecialDayCategory? category,
    ColorTheme? colorTheme,
  }) {
    return SpecialDay(
      id: id ?? this.id,
      title: title ?? this.title,
      personName: personName ?? this.personName,
      date: date ?? this.date,
      isRecurring: isRecurring ?? this.isRecurring,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      colorTheme: colorTheme ?? this.colorTheme,
    );
  }

  // Calculate days until next occurrence
  int get daysUntilNext {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final thisYear = DateTime(today.year, date.month, date.day);
    
    print('Debug daysUntilNext: today=$today, date=$date, thisYear=$thisYear');
    
    if (isRecurring) {
      if (thisYear.isAfter(today) || thisYear.isAtSameMomentAs(today)) {
        final days = thisYear.difference(today).inDays;
        print('Recurring this year: $days days');
        return days;
      } else {
        // Next year
        final nextYear = DateTime(today.year + 1, date.month, date.day);
        final days = nextYear.difference(today).inDays;
        print('Recurring next year: $days days');
        return days;
      }
    } else {
      final days = date.difference(today).inDays;
      print('Non-recurring: $days days');
      return days;
    }
  }

  // Check if it's today
  bool get isToday {
    final now = DateTime.now();
    return date.month == now.month && date.day == now.day;
  }

  // Check if it's tomorrow
  bool get isTomorrow {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    return date.month == tomorrow.month && date.day == tomorrow.day;
  }

  // Get formatted date string
  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Get next occurrence date
  DateTime get nextOccurrence {
    final now = DateTime.now();
    final thisYear = DateTime(now.year, date.month, date.day);
    
    if (isRecurring) {
      if (thisYear.isAfter(now) || thisYear.isAtSameMomentAs(now)) {
        return thisYear;
      } else {
        return DateTime(now.year + 1, date.month, date.day);
      }
    } else {
      return date;
    }
  }

  // Calculate age based on birth date
  int get age {
    final now = DateTime.now();
    int age = now.year - date.year;
    
    // Adjust if birthday hasn't occurred this year
    if (now.month < date.month || (now.month == date.month && now.day < date.day)) {
      age--;
    }
    
    return age;
  }

  // Get descriptive message for the event
  String get descriptiveMessage {
    switch (category) {
      case SpecialDayCategory.birthday:
        return "It's $personName's ${age}th birthday. Go to Wish Generator and send awesome wish.";
      case SpecialDayCategory.anniversary:
        return "It's your anniversary. Go to Wish Generator and send awesome wish to your partner.";
      case SpecialDayCategory.graduation:
        return "It's $personName's graduation day. Go to Wish Generator and send awesome wish.";
      case SpecialDayCategory.custom:
        return "It's $personName's special day. Go to Wish Generator and send awesome wish.";
    }
  }

  // Get category-specific bottom text
  String get categoryBottomText {
    switch (category) {
      case SpecialDayCategory.birthday:
        return '$age Years Old';
      case SpecialDayCategory.anniversary:
        return _getAnniversaryDuration();
      case SpecialDayCategory.graduation:
        return _getGraduationYearsAgo();
      case SpecialDayCategory.custom:
        return '$age Years Old';
    }
  }

  // Calculate anniversary duration (Years, Months, Days)
  String _getAnniversaryDuration() {
    final now = DateTime.now();
    final years = now.year - date.year;
    final months = now.month - date.month;
    final days = now.day - date.day;
    
    int totalMonths = years * 12 + months;
    if (days < 0) totalMonths--;
    
    final finalYears = totalMonths ~/ 12;
    final finalMonths = totalMonths % 12;
    final finalDays = days < 0 ? 30 + days : days;
    
    String result = '';
    if (finalYears > 0) result += '$finalYears Year${finalYears > 1 ? 's' : ''}';
    if (finalMonths > 0) {
      if (result.isNotEmpty) result += ',';
      result += '$finalMonths Month${finalMonths > 1 ? 's' : ''}';
    }
    if (finalDays > 0) {
      if (result.isNotEmpty) result += ' and ';

      result += '$finalDays Day${finalDays > 1 ? 's' : ''}';
    }
   // result += ' Anni';
    
    return result;
  }

  // Calculate graduation years ago
  String _getGraduationYearsAgo() {
    final now = DateTime.now();
    int years = now.year - date.year;
    
    // Adjust if graduation hasn't occurred this year
    if (now.month < date.month || (now.month == date.month && now.day < date.day)) {
      years--;
    }
    
    return '$years Year${years > 1 ? 's' : ''} Ago';
  }
}
