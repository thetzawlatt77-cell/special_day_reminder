import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class AIService {
  // Using Google Gemini API (free tier available)
  // Get your free API key from: https://makersuite.google.com/app/apikey
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
  static const String _apiKey = 'AIzaSyC-OyHqO_-8p8k018lgdahOe3UnYBiz_sY';

  // Generate wish based on category and person
  static Future<String> generateWish({
    required String personName,
    required String category,
    String? relationship,
    required String date,
    required String specialDayId,
    required DateTime specialDate,
    String language = 'English',
  }) async {
    try {
      // Check if user can generate more wishes today (including bonus wishes)
      final int totalWishesAvailable = await StorageService.getTotalWishesAvailable(specialDayId);
      if (totalWishesAvailable <= 0) {
        final int baseWishes = await StorageService.getRemainingWishes(specialDayId);
        final int bonusWishes = await StorageService.getBonusWishesForToday();
        final int remainingAds = await StorageService.getRemainingRewardedAds();
        final bool canWatchAd = await StorageService.canWatchAd();
        
        if (remainingAds > 0 && canWatchAd) {
          throw Exception('Daily limit reached! Watch an ad to get 1 more wish. You can watch $remainingAds more ads today.');
        } else if (remainingAds > 0 && !canWatchAd) {
          final String cooldownMessage = await StorageService.getAdAvailabilityMessage();
          throw Exception('Daily limit reached! $cooldownMessage');
        } else {
          throw Exception('Daily limit reached! You can generate more wishes tomorrow.');
        }
      }

      final prompt = _buildPrompt(personName, category, relationship, date, specialDate, language);
      
      print('🔍 AI Service Debug:');
      print('  - Person: $personName');
      print('  - Category: $category');
      print('  - Relationship: $relationship');
      print('  - Date: $date');
      print('  - Special Day ID: $specialDayId');
      print('  - Prompt: $prompt');
      print('  - API Key: Hardcoded');
      print('  - API Key length: ${_apiKey.length}');
      
      final response = await http.post(
        Uri.parse('$_baseUrl?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': 'You are a creative wish generator. Generate heartfelt, personalized wishes for special occasions. Write meaningful and complete wishes that express genuine emotions and care.\n\n$prompt'
                }
              ]
            }
          ],
          'generationConfig': {
            'maxOutputTokens': language == 'Myanmar' ? 150 : 100, // Reduced tokens for shorter 2-sentence messages
            'temperature': 0.8,
            'topP': 0.8,
            'topK': 10,
          }
        }),
      );

      print('📡 API Response Status: ${response.statusCode}');
      print('📡 API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['candidates'] != null && data['candidates'].isNotEmpty) {
          final generatedWish = data['candidates'][0]['content']['parts'][0]['text'].trim();
          print('✅ Generated Wish: $generatedWish');
          
          // Record this wish generation
          await StorageService.recordWishGeneration(specialDayId);
          
          return generatedWish;
        } else {
          print('❌ No candidates in response');
          throw Exception('No content generated');
        }
      } else {
        final errorBody = response.body;
        print('❌ API Error: $errorBody');
        throw Exception('API Error ${response.statusCode}: $errorBody');
      }
    } catch (e) {
      print('❌ Exception caught: $e');
      print('🔄 Falling back to predefined wishes');
      // Fallback to predefined wishes if AI service fails
      return _getFallbackWish(personName, category, relationship, language);
    }
  }

  static String _buildPrompt(String personName, String category, String? relationship, String date, DateTime specialDate, String language) {
    String relationshipText = relationship != null ? ' ($relationship)' : '';
    String dateCountText = _getDateCountText(category, specialDate);
    
    // Determine the appropriate pronoun and context
    String pronoun, context;
    if (category.toLowerCase().contains('anniversary')) {
      pronoun = 'our';
      context = 'This is a shared celebration between you and your partner';
    } else {
      pronoun = 'your';
      context = 'This is someone special to you whose special day you are celebrating';
    }
    
    if (language == 'Myanmar') {
      return '''မြန်မာဘာသာဖြင့် $personName$relationshipText အတွက် $pronoun $category အကြောင်း နှလုံးသားနဲ့ရေးသားထားတဲ့ ကိုယ်ပိုင်စာတစ်စောင် ရေးပေးပါ။ $dateCountText

အခြေအနေ: $context။ သင်ကိုယ်တိုင် သူတို့နဲ့အတူ ကျင်းပနေတဲ့ပုံစံနဲ့ ရေးပေးပါ၊ AI လိုမဟုတ်ပါဘူး။

လိုအပ်ချက်များ:
- အနည်းဆုံး 2 ကြောင်းသာ ရေးပါ (အတိုချုပ်တဲ့ စာတစ်စောင်)
- သဘာဝကျပြီး လူသားရေးသားထားတဲ့ပုံစံဖြစ်ပါစေ
- နွေးထွေးပြီး ကိုယ်ပိုင်ပြီး စိတ်လှုပ်ရှားစရာကောင်းပါစေ
- အချိန်ကာလအကြောင်း အသေးစိတ်အချက်အလက်များကို သဘာဝကျကျ ထည့်သွင်းပါ
- စကားပြောဆိုတဲ့ပုံစံ၊ နှလုံးသားနဲ့ရေးသားထားတဲ့ ဘာသာစကားကို သုံးပါ
- သူတို့ကို စစ်မှန်စွာ ဂရုစိုက်တဲ့သူတစ်ယောက်က ရေးသားထားတဲ့ပုံစံဖြစ်ပါစေ
- အထွေထွေစကားများနဲ့ စကားပုံများကို ရှောင်ပါ
- သူတို့ကို တိုက်ရိုက်ပြောနေတဲ့ပုံစံ သို့မဟုတ် သူတို့အကြောင်း စစ်မှန်တဲ့ချစ်ခြင်းမေတ္တာနဲ့ ပြောနေတဲ့ပုံစံဖြစ်ပါစေ
- စာကို ပြည့်စုံစွာ ရေးပါ (အဆုံးမသတ်ဘဲ မထားပါနဲ့)
- **အရေးကြီးသော**: မြန်မာစာတွေမှာ စာကြောင်းတွေကို ' ။ ' နဲ့ အဆုံးသတ်ရပါမယ်။ စာကြောင်းတိုင်းကို မြန်မာစာလုံးအဆုံးသတ်ပုံစံ ' ။ ' နဲ့ ပြီးအောင် ရေးပါ။

ဒီစာကို စစ်မှန်ပြီး ကိုယ်ပိုင်ပြီး အဓိပ္ပာယ်ရှိစွာ ပြည့်စုံစွာ ဖြစ်အောင် ရေးပေးပါ။''';
    } else {
      return '''Write a heartfelt, personal message for $personName$relationshipText on $pronoun $category. $dateCountText

Context: $context. Write this as if you are personally celebrating with them, not as an AI.

Requirements:
- Write exactly 2 sentences (concise message)
- Make it sound natural and human, not AI-generated
- Be warm, personal, and emotionally touching
- Include specific details about the time duration naturally
- Use conversational, heartfelt language
- Make it feel like it comes from someone who truly cares about them
- Avoid generic phrases and clichés
- Write as if you're speaking directly to them or about them with genuine affection
- Write a complete message (do not leave it unfinished)

Make this message feel authentic, personal, deeply meaningful, and complete.''';
    }
  }

  static String _getDateCountText(String category, DateTime specialDate) {
    final now = DateTime.now();
    final lowerCategory = category.toLowerCase();
    
    if (lowerCategory.contains('birthday')) {
      // Calculate age
      int age = now.year - specialDate.year;
      if (now.month < specialDate.month || (now.month == specialDate.month && now.day < specialDate.day)) {
        age--;
      }
      return 'Today is their ${age}th birthday.';
    } else if (lowerCategory.contains('anniversary')) {
      // Calculate anniversary duration
      int years = now.year - specialDate.year;
      int months = now.month - specialDate.month;
      int days = now.day - specialDate.day;
      
      if (days < 0) {
        months--;
        days += DateTime(now.year, now.month, 0).day;
      }
      if (months < 0) {
        years--;
        months += 12;
      }
      
      String duration = '';
      if (years > 0) duration += '$years Year${years > 1 ? 's' : ''}';
      if (months > 0) {
        if (duration.isNotEmpty) duration += ' and ';
        duration += '$months Month${months > 1 ? 's' : ''}';
      }
      if (days > 0) {
        if (duration.isNotEmpty) duration += ' and ';
        duration += '$days Day${days > 1 ? 's' : ''}';
      }
      
      return 'Today is their $duration Anniversary.';
    } else if (lowerCategory.contains('graduation')) {
      // Calculate years since graduation
      int years = now.year - specialDate.year;
      if (now.month < specialDate.month || (now.month == specialDate.month && now.day < specialDate.day)) {
        years--;
      }
      return 'Today marks $years Year${years > 1 ? 's' : ''} since their graduation.';
    } else {
      // For other special days, calculate general duration
      int years = now.year - specialDate.year;
      int months = now.month - specialDate.month;
      int days = now.day - specialDate.day;
      
      if (days < 0) {
        months--;
        days += DateTime(now.year, now.month, 0).day;
      }
      if (months < 0) {
        years--;
        months += 12;
      }
      
      String duration = '';
      if (years > 0) duration += '$years Year${years > 1 ? 's' : ''}';
      if (months > 0) {
        if (duration.isNotEmpty) duration += ' and ';
        duration += '$months Month${months > 1 ? 's' : ''}';
      }
      if (days > 0) {
        if (duration.isNotEmpty) duration += ' and ';
        duration += '$days Day${days > 1 ? 's' : ''}';
      }
      
      return 'Today marks $duration since this special day.';
    }
  }

  static String _getFallbackWish(String personName, String category, String? relationship, String language) {
    final wishes = _getPredefinedWishes(category, language);
    final randomWish = wishes[DateTime.now().millisecondsSinceEpoch % wishes.length];
    return randomWish.replaceAll('{person}', personName);
  }

  static List<String> _getPredefinedWishes(String category, String language) {
    if (language == 'Myanmar') {
      return _getMyanmarWishes(category);
    }
    
    switch (category.toLowerCase()) {
      case 'birthday':
        return [
          'Happy Birthday, {person}! I hope your special day brings you all the joy and happiness you bring to others. You deserve every wonderful moment that comes your way today. May this new year of life be filled with amazing adventures, beautiful memories, and all the love your heart can hold. Here\'s to celebrating the incredible person you are! 🎂🎉',
          'Wishing you the most wonderful birthday, {person}! Today is all about you, and I hope it\'s filled with everything that makes you smile. You have such a beautiful heart and bring so much light into the world. May this new chapter of your life be your best one yet, filled with dreams coming true and moments that take your breath away. You are truly special! 🎈🎁',
          'Happy Birthday to someone who means the world to me, {person}! Another year of your amazing journey around the sun, and I\'m so grateful to be part of it. You have this incredible way of making everyone around you feel loved and valued. May your special day be as wonderful and unique as you are, and may the year ahead bring you endless reasons to smile. Here\'s to you! 🌟🎂',
          'Birthday wishes to the most amazing {person}! Today we celebrate you and all the wonderful things that make you who you are. Your kindness, your laughter, your beautiful spirit - these are gifts to everyone who knows you. I hope your day is filled with all the little moments that make you happiest, surrounded by people who love you dearly. You deserve all the happiness in the world! 🎉🎂',
        ];
      
      case 'anniversary':
        return [
          'Happy Anniversary, {person}! I can\'t believe how much our love has grown and deepened over the years. Every day with you feels like a gift, and I\'m so grateful for all the beautiful memories we\'ve created together. You are my best friend, my greatest love, and my favorite person in the whole world. Here\'s to many more years of laughter, adventures, and growing old together. I love you more than words can express! 💕🎉',
          'Wishing us the most beautiful anniversary, {person}! Looking back on our journey together fills my heart with so much joy and gratitude. You have made my life infinitely better just by being in it. Our love story is my favorite, and I\'m so proud of the life we\'ve built together. May our love continue to grow stronger, deeper, and more beautiful with each passing year. You are my everything! 💖🎂',
          'Happy Anniversary to the love of my life, {person}! Every moment with you feels like a dream come true. You have shown me what true love really means - it\'s in the little things, the quiet moments, the way you make me laugh, and the way you hold me when I need comfort. Our love is my greatest treasure, and I can\'t wait to see what beautiful adventures the future holds for us. I love you endlessly! 💕🌟',
          'Here\'s to celebrating another incredible year of our love story, {person}! You are not just my partner, but my best friend, my confidant, and my greatest source of happiness. Every day I wake up grateful that I get to share my life with someone as amazing as you. Our love has weathered storms and celebrated triumphs, and through it all, you\'ve been my constant source of strength and joy. Here\'s to forever and always! 💖🎉',
        ];
      
      case 'graduation':
        return [
          'Congratulations on your graduation, {person}! I am so incredibly proud of you and all the hard work you\'ve put into reaching this amazing milestone. You have shown such dedication, perseverance, and determination, and it has all paid off beautifully. This is just the beginning of an incredible journey, and I know you\'re going to achieve amazing things. Your future is so bright, and I can\'t wait to see all the wonderful places life takes you! 🎓🎉',
          'Happy Graduation, {person}! What an incredible achievement this is! You have worked so hard to get to this moment, and I am bursting with pride for you. This graduation isn\'t just about the degree - it\'s about the person you\'ve become, the challenges you\'ve overcome, and the bright future that lies ahead. You have such incredible potential, and I know you\'re going to make a real difference in the world. Here\'s to new beginnings and endless possibilities! 🌟🎓',
          'Congratulations on this amazing accomplishment, {person}! Your graduation day is such a special moment, and I am so honored to celebrate it with you. You have shown such strength, intelligence, and determination throughout your academic journey. This is just the first chapter of what I know will be an incredible life story. May your future be filled with success, happiness, and all the wonderful opportunities you deserve. You are going to do amazing things! 🎓✨',
          'Well done on graduating, {person}! I am so proud of you and everything you\'ve accomplished. This graduation represents so much more than just completing your studies - it shows your commitment, your growth, and your readiness to take on whatever comes next. You have such a bright future ahead of you, and I know you\'re going to make the most of every opportunity that comes your way. Here\'s to celebrating you and all the amazing things that are yet to come! 🎓🌟',
        ];
      
      case 'wedding':
        return [
          'Congratulations on your wedding, {person}! What an absolutely beautiful day this is, and I am so honored to be here celebrating with you. You two are such a perfect match, and I can see the love radiating between you. May your marriage be filled with endless laughter, countless adventures, and a love that grows stronger with each passing year. Here\'s to a lifetime of happiness, beautiful memories, and all the wonderful moments that are yet to come! 💒💕',
          'Happy Wedding Day, {person}! I am so incredibly happy for you both on this special day. You have found your perfect person, and I can see how much joy you bring to each other. Your love story is just beginning, and I know it\'s going to be absolutely amazing. May your marriage be filled with love, laughter, adventure, and all the little moments that make life so beautiful. Here\'s to forever and always! 💖🎉',
          'Congratulations on your special day, {person}! This is such a magical moment, and I am so grateful to witness the beginning of your beautiful journey together. You two complement each other perfectly, and I can see the deep love and respect you have for one another. May your marriage be blessed with endless happiness, wonderful adventures, and a love that only grows deeper with time. Here\'s to a lifetime of love and beautiful memories! 💒💕',
          'Happy Wedding, {person}! What an incredible celebration of love this is! You have found your soulmate, and I am so excited to see the amazing life you\'re going to build together. Your love is so pure and genuine, and it\'s truly inspiring to witness. May your journey together be filled with laughter, adventure, growth, and all the beautiful moments that make life worth living. Here\'s to your happily ever after! 💖🌟',
        ];
      
      case 'mother\'s day':
        return [
          'Happy Mother\'s Day, {person}! Thank you for all the love, care, and sacrifices. You\'re truly amazing! 💐💕',
          'Wishing you a wonderful Mother\'s Day, {person}! You deserve all the love and appreciation in the world! 🌸💖',
          'Happy Mother\'s Day, {person}! Your love and dedication inspire us every day. Thank you for everything! 💐🌟',
          'Celebrating you on Mother\'s Day, {person}! You\'re the heart of our family and we love you! 💕🌸',
        ];
      
      case 'father\'s day':
        return [
          'Happy Father\'s Day, {person}! Thank you for being an amazing dad and role model. We love you! 👨‍👧‍👦💙',
          'Wishing you a wonderful Father\'s Day, {person}! Your love and guidance mean everything to us! 👨‍👧‍👦💙',
          'Happy Father\'s Day, {person}! You\'re the best dad and we\'re so grateful for you! 💙🌟',
          'Celebrating you on Father\'s Day, {person}! Thank you for all the love and support! 👨‍👧‍👦💙',
        ];
      
      case 'valentine\'s day':
        return [
          'Happy Valentine\'s Day, {person}! You make every day special with your love. I love you! 💕💖',
          'Wishing you a wonderful Valentine\'s Day, {person}! You\'re my greatest love and my best friend! 💕💖',
          'Happy Valentine\'s Day, {person}! Here\'s to celebrating our love today and always! 💖💕',
          'Celebrating love with you on Valentine\'s Day, {person}! You mean everything to me! 💕💖',
        ];
      
      default:
        return [
          'Wishing you a wonderful day, {person}! Hope your $category is filled with joy and happiness! 🎉🌟',
          'Happy $category, {person}! May this special day bring you lots of love and wonderful memories! 🎂💕',
          'Celebrating you on your $category, {person}! Wishing you all the best! 🎉💖',
          'Hope you have an amazing $category, {person}! You deserve all the happiness in the world! 🌟🎂',
        ];
    }
  }

  static List<String> _getMyanmarWishes(String category) {
    switch (category.toLowerCase()) {
      case 'birthday':
        return [
          'မွေးနေ့မှာ ပျော်ရွှင်ပါစေ၊ {person}! ဒီအထူးနေ့လေးက မင်းဆီကို ပျော်ရွှင်စရာတွေ သယ်ဆောင်လာပေးပါစေ။ အသက်အရွယ်သစ်မှာ အံ့သြစရာစွန့်စားမှုတွေ၊ လှပတဲ့အမှတ်တရတွေနဲ့ မင်းနှလုံးသားထဲမှာ ခံစားနိုင်တဲ့ မေတ္တာတွေ ပြည့်နေပါစေလို့ ဆုတောင်းပေးပါတယ်။ မင်းလို အံ့သြစရာကောင်းတဲ့လူတစ်ယောက်ကို ဂုဏ်ပြုရတာ ဝမ်းသာပါတယ်။',
          'အံ့သြစရာကောင်းတဲ့ မွေးနေ့လေးဖြစ်ပါစေ၊ {person}! ဒီနေ့က မင်းအတွက်ပါ၊ မင်းကိုပြုံးစေမယ့် အရာတွေနဲ့ပဲ ပြည့်နေပါစေ။ မင်းရဲ့လှပတဲ့စိတ်ဓာတ်က ကမ္ဘာကြီးကို အလင်းပေးနေပါတယ်။ ဘဝအသစ်မှာ မင်းရဲ့အိပ်မက်တွေ အကောင်အထည်ပေါ်လာပြီး အချိန်ကောင်းတွေနဲ့ ပြည့်နေပါစေ။ မင်းက တကယ့်ကို ထူးခြားပါတယ်။',
          '{person} အတွက် မွေးနေ့ပျော်ပါစေ! မင်းက ငါ့ရဲ့ကမ္ဘာကြီးကို ပိုပြီးအဓိပ္ပာယ်ရှိစေပါတယ်။ နေပတ်လမ်းမှာ အံ့သြစရာကောင်းတဲ့ ခရီးစဉ်ရဲ့ နောက်တစ်နှစ်ဖြစ်ပြီး ငါလည်း ဒီခရီးစဉ်ရဲ့ တစ်စိတ်တစ်ပိုင်းဖြစ်ရလို့ ဝမ်းသာပါတယ်။င်းမှာ ပတ်ဝန်းကျင်ကလူတွေကို ချစ်ခြင်းမေတ္တာနဲ့ တန်ဖိုးထားတတ်အောင် လုပ်ပေးနိုင်တဲ့ အံ့သြစရာကောင်းတဲ့နည်းလမ်းတွေ ရှိပါတယ်။ မင်းရဲ့ အထူးနေ့လေးက မင်းလိုပဲ အံ့သြစရာကောင်းပြီး ထူးခြားပါစေ။ လာမယ့်နှစ်မှာ ရယ်စရာတွေ အဆုံးမရှိ ဖြစ်လာပါစေ။ မင်းအတွက် အမြဲရှိနေပါတယ်။',
          'အံ့သြစရာအကောင်းဆုံး {person} အတွက် မွေးနေ့ဆုတောင်းတွေ! ဒီနေ့မှာ မင်းကို ဂုဏ်ပြုပါတယ်၊ မင်းကို မင်းဖြစ်စေတဲ့ အံ့သြစရာကောင်းတဲ့ အရာအားလုံးကို ဂုဏ်ပြုပါတယ်။ မင်းရဲ့ကြင်နာမှု၊ မင်းရဲ့ရယ်မောမှု၊ မင်းရဲ့လှပတဲ့ စိတ်ဓာတ်တွေက မင်းကိုသိတဲ့သူတိုင်းအတွက် လက်ဆောင်တွေပါပဲ။ မင်းရဲ့နေ့လေးမှာ မင်းကိုပျော်ရွှင်စေမယ့် အချိန်လေးတွေနဲ့ မင်းကိုချစ်တဲ့လူတွေနဲ့ ဝိုင်းရံနေပါစေ။ မင်းက ကမ္ဘာပေါ်မှာရှိတဲ့ ပျော်ရွှင်မှုအားလုံးကို ရထိုက်ပါတယ်။',
        ];
      
      case 'anniversary':
        return [
          'နှစ်ပတ်လည်ပျော်ပါစေ၊ {person}! နှစ်တွေကြာလာတာနဲ့အမျှ ငါတို့ရဲ့အချစ်တွေ ဘယ်လောက်ကြီးထွားလာလဲဆိုတာ မယုံနိုင်ဘူး။ မင်းနဲ့အတူရှိတဲ့ နေ့တိုင်းက လက်ဆောင်တစ်ခုလို ခံစားရပြီး ကျေးဇူးတင်တယ်။ မင်းက ငါ့ရဲ့အကောင်းဆုံးသူငယ်ချင်း၊ အကြီးမြတ်ဆုံးချစ်သူ၊ အချစ်ဆုံးလူပါ။ ငါတို့ နှစ်ပေါင်းများစွာ အတူတူရယ်မော၊ စွန့်စားပြီး အိုမင်းရပါစေလို့ ဆုတောင်းပေးပါတယ်။ မင်းကို စကားလုံးတွေနဲ့ ဖော်ပြနိုင်တာထက် ပိုချစ်ပါတယ်။',
          'ငါတို့ရဲ့အလှပဆုံး နှစ်ပတ်လည်ကို ဆုတောင်းပေးပါတယ်၊ {person}! ငါတို့ရဲ့ခရီးကို ပြန်ကြည့်လိုက်တဲ့အခါ ပျော်ရွှင်မှုနဲ့ ကျေးဇူးတင်မှုတွေ ငါ့နှလုံးသားထဲမှာ ပြည့်နေတယ်။ မင်းက ငါ့ဘဝကို ပိုကောင်းအောင် လုပ်ပေးတယ်။ ငါတို့ရဲ့အချစ်ဇာတ်လမ်းက ငါ့ရဲ့အကြိုက်ဆုံးဇာတ်လမ်းပါ၊ ငါတို့အတူတူဖန်တီးခဲ့တဲ့ဘဝကို ဂုဏ်ယူတယ်။ ငါတို့ရဲ့အချစ်က နှစ်တွေကြာလာတာနဲ့အမျှ ပိုပြီးအားကောင်း၊ နက်ရှိုင်းပြီး လှပလာပါစေ။ မင်းက ငါ့ရဲ့အရာအားလုံးပါပဲ။',
          'ငါ့ရဲ့အချစ်ဆုံးသူ၊ {person} အတွက် နှစ်ပတ်လည်ပျော်ပါစေ! မင်းနဲ့အတူရှိတဲ့ အချိန်တိုင်းက အိပ်မက်တွေ အကောင်အထည်ပေါ်လာသလို ခံစားရတယ်။ မင်းက ငါ့ကို အချစ်စစ်ဆိုတာ ဘာလဲဆိုတာ ပြသတယ်။ အဲဒါက အသေးအဖွဲကိစ္စလေးတွေ၊ တိတ်ဆိတ်တဲ့အချိန်တွေ၊ မင်းရယ်တတ်တဲ့ပုံစံနဲ့ ငါစိတ်မသက်မသာဖြစ်တဲ့အခါ မင်းရဲ့ရင်ခွင်မှာ ရှိနေတဲ့အချိန်တွေမှာ ရှိနေတယ်။ ငါတို့ရဲ့အချစ်က ငါ့ရဲ့အကြီးမားဆုံးရတနာပါ၊ ငါတို့အတွက် လာမယ့်လှပတဲ့ စွန့်စားခန်းတွေကို စောင့်မဆိုင်းနိုင်ဘူး။ မင်းကို အဆုံးမရှိ ချစ်ပါတယ်။',
          'ငါတို့ရဲ့အချစ်ဇာတ်လမ်းရဲ့ နောက်ထပ်အံ့သြစရာကောင်းတဲ့ တစ်နှစ်ကို ဂုဏ်ပြုပါတယ်၊ {person}! မင်းက ငါ့ရဲ့လက်တွဲဖော်တင်မကဘဲ၊ ငါ့ရဲ့အကောင်းဆုံးသူငယ်ချင်း၊ ငါ့ရဲ့အကြံပေးနဲ့ ငါ့ရဲ့ပျော်ရွှင်မှုရဲ့ အကြီးမားဆုံးရင်းမြစ်ပါပဲ။ နေ့တိုင်းမနက်အိပ်ရာနိုးလာတဲ့အခါ မင်းလို အံ့သြစရာကောင်းတဲ့လူတစ်ယောက်နဲ့ ငါ့ဘဝကို မျှဝေရတာကို ကျေးဇူးတင်ပါတယ်။ ငါတို့ရဲ့အချစ်က မုန်တိုင်းတွေကို ဖြတ်သန်းခဲ့ပြီး အောင်မြင်မှုတွေကိုလည်း ဂုဏ်ပြုခဲ့တယ်။ အဲဒီအရာအားလုံးမှာ မင်းက ငါ့ရဲ့အမြဲတမ်းခွန်အားနဲ့ ပျော်ရွှင်မှုရဲ့ရင်းမြစ်ပါပဲ။ ထာဝရနဲ့ အစဉ်အမြဲရှိနေပါစေ။',
        ];
      
      case 'graduation':
        return [
          'ဘွဲ့ရတဲ့နေ့ ပျော်ရွှင်ပါစေ၊ {person}! ဒီအံ့သြစရာကောင်းတဲ့မှတ်တိုင်ကို ရောက်ဖို့င်းကြိုးစားခဲ့သမျှအတွက် ငါ ဂုဏ်ယူတယ်။ မင်းရဲ့ခိုင်မာတဲ့စိတ်ဓာတ်၊ ဇွဲလုံ့လတွေက လှပတဲ့ရလဒ်တွေကို ဖြစ်စေခဲ့တယ်။ ဒါက အံ့သြစရာကောင်းတဲ့ ခရီးရဲ့အစသာဖြစ်ပြီး မင်းဟာ အံ့သြစရာကောင်းတဲ့ အရာတွေကို လုပ်နိုင်မယ်ဆိုတာ ငါသိတယ်။ မင်းရဲ့အနာဂတ်က အရမ်းတောက်ပပြီး ဘဝက မင်းကို ခေါ်ဆောင်သွားမယ့် အံ့သြစရာကောင်းတဲ့ နေရာတွေကို မြင်တွေ့ဖို့ စိတ်လှုပ်ရှားမိတယ်။',
          'ဘွဲ့ရတဲ့နေ့ ပျော်ရွှင်ပါစေ၊ {person}! ဒါက အံ့သြစရာကောင်းတဲ့ အောင်မြင်မှုတစ်ခုပါပဲ။ ဒီနေ့ကိုရောက်ဖို့ မင်းတကယ်ကို ကြိုးစားခဲ့ရတာ၊ ငါ မင်းကို ဂုဏ်ယူပါတယ်။ ဘွဲ့ဆိုတာ ဒီဂရီတစ်ခုတည်းအကြောင်း မဟုတ်ဘူး၊ မင်းဖြစ်လာတဲ့လူ၊ မင်းရင်ဆိုင်ခဲ့တဲ့စိန်ခေါ်မှုတွေနဲ့ မင်းရဲ့လှပတဲ့အနာဂတ်အကြောင်းပါ။င်းမှာ အံ့သြစရာကောင်းတဲ့ အလားအလာတွေရှိပြီး ကမ္ဘာကြီးအတွက် ကွာခြားမှုတစ်ခုကို တကယ်လုပ်နိုင်မယ်ဆိုတာ ငါသိပါတယ်။ ဒီအစသစ်နဲ့ အလားအလာအသစ်တွေကို ဂုဏ်ပြုကြရအောင်။',
          'ဒီအံ့သြစရာကောင်းတဲ့ အောင်မြင်မှုအတွက် မင်းကို ဂုဏ်ပြုပါတယ်၊ {person}! မင်းရဲ့ဘွဲ့ရတဲ့နေ့ဟာ တကယ့်ကို အထူးနေ့ဖြစ်ပြီး၊ ငါ မင်းနဲ့အတူ ဂုဏ်ပြုရတာ ဂုဏ်ယူပါတယ်။ မင်းရဲ့ပညာရေးခရီးတစ်လျှောက်မှာ မင်းရဲ့စိတ်ဓာတ်ခိုင်မာမှု၊ ဉာဏ်ရည်ဉာဏ်သွေးနဲ့ ဇွဲလုံ့လတွေကိုြသခဲ့တယ်။ ဒါက ငါသိတဲ့ အံ့သြစရာကောင်းတဲ့ ဘဝဇာတ်လမ်းရဲ့ ပထမဆုံးအခန်းပဲရှိသေးတယ်။ မင်းရဲ့အနာဂတ်က အောင်မြင်မှု၊ ပျော်ရွှင်မှုနဲ့င်းခံစားခွင့်ရှိတဲ့ အံ့သြစရာကောင်းတဲ့အခွင့်အလမ်းတွေနဲ့ ပြည့်နေပါစေ။ မင်းဟာ အံ့သြစရာကောင်းတဲ့ အရာတွေကို လုပ်နိုင်လိမ့်မယ်။',
          'ဘွဲ့ရတဲ့နေ့ ပျော်ရွှင်ပါစေ၊ {person}! မင်းကိုရော်းပြီးမြောက်အောင်မြင်ခဲ့တဲ့ အရာအားလုံးကိုရော ဂုဏ်ယူတယ်။ ဒီဘွဲ့ဆိုတာ မင်းရဲ့ပညာရေးကို ပြီးမြောက်အောင်မြင်တာထက် ပိုပါတယ်။ ဒါက မင်းရဲ့ကတိကဝတ်၊ မင်းရဲ့ကြီးထွားမှုနဲ့ ရှေ့ဆက်မယ့်အရာတွေကို လက်ခံဖို့ မင်းရဲ့အဆင်သင့်ဖြစ်မှုကိုြသပါတယ်။ မင်းရဲ့အနာဂတ်က မင်းရှေ့မှာရှိတဲ့ အလားအလာတွေကို အကောင်းဆုံးအသုံးချနိုင်မယ်ဆိုတာ ငါသိတယ်။ မင်းကိုလည်း ဂုဏ်ပြုတယ်၊ လာမယ့်အရာတွေအားလုံးကိုလည်း ဂုဏ်ပြုတယ်။',
        ];
      
      case 'wedding':
        return [
          'မင်္ဂလာဆောင်တာ ပျော်ရွှင်ပါစေ၊ {person}! ဒီနေ့ဟာ တကယ့်ကို လှပတဲ့နေ့ဖြစ်ပြီး ဒီနေ့ကို မင်းနဲ့အတူ ဂုဏ်ပြုရတာ ဂုဏ်ယူပါတယ်။ မင်းတို့နှစ်ယောက်က ပြီးပြည့်စုံတဲ့ လက်တွဲဖော်တွေဖြစ်ပြီး မင်းတို့ကြားက ချစ်ခြင်းမေတ္တာကို မြင်နိုင်တယ်။ မင်းတို့ရဲ့ အိမ်ထောင်ရေးက အဆုံးမရှိတဲ့ရယ်မောမှုတွေ၊ စွန့်စားမှုတွေနဲ့ နှစ်တွေကြာလာတာနဲ့အမျှ ပိုအားကောင်းလာတဲ့ အချစ်တွေနဲ့ ပြည့်နေပါစေ။ တစ်သက်လုံး ပျော်ရွှင်မှုတွေ၊ လှပတဲ့အမှတ်တရတွေနဲ့ လာမယ့်အံ့သြစရာအချိန်တွေအားလုံးကို ဂုဏ်ပြုလိုက်ပါတယ်။',
          'မင်္ဂလာဆောင်တာ ပျော်ရွှင်ပါစေ၊ {person}! ဒီအထူးနေ့လေးမှာ မင်းတို့နှစ်ယောက်အတွက် အရမ်းပျော်ရွှင်ပါတယ်။ မင်းက မင်းရဲ့တစ်သက်လုံးလက်တွဲဖော်ကို တွေ့ရှိခဲ့ပြီး တစ်ယောက်နဲ့တစ်ယောက် ဘယ်လောက်ပျော်ရွှင်မှုပေးလဲဆိုတာ မြင်နိုင်ပါတယ်။ မင်းတို့ရဲ့အချစ်ဇာတ်လမ်းက စတင်နေပြီဖြစ်ပြီး တကယ့်ကို အံ့သြစရာကောင်းမယ်ဆိုတာ ငါသိပါတယ်။ မင်းတို့ရဲ့ အိမ်ထောင်ရေးက ချစ်ခြင်းမေတ္တာ၊ ရယ်မောမှု၊ စွန့်စားမှုနဲ့ ဘဝကို လှပစေတဲ့ အသေးအဖွဲအချိန်လေးတွေအားလုံးနဲ့ ပြည့်နေပါစေ။ ထာဝရနဲ့ အမြဲတမ်းရှိနေပါစေ။',
          'မင်းရဲ့အထူးနေ့ကို ဂုဏ်ပြုပါတယ်၊ {person}! ဒါက မှော်ဆန်တဲ့အချိန်ဖြစ်ပြီး မင်းတို့နှစ်ယောက်ရဲ့ လှပတဲ့ခရီးအစကို မြင်ရတာ ကျေးဇူးတင်ပါတယ်။ မင်းတို့နှစ်ယောက်က တစ်ယောက်နဲ့တစ်ယောက် အပြည့်အဝဖြည့်ဆည်းပေးနိုင်ပြီး တစ်ယောက်နဲ့တစ်ယောက်အပေါ် နက်ရှိုင်းတဲ့ချစ်ခြင်းမေတ္တာနဲ့ လေးစားမှုကို မြင်နိုင်ပါတယ်။ မင်းတို့ရဲ့ အိမ်ထောင်ရေးဟာ အဆုံးမရှိတဲ့ပျော်ရွှင်မှု၊ အံ့သြစရာကောင်းတဲ့ စွန့်စားမှုတွေနဲ့ အချိန်နဲ့အမျှ ပိုနက်ရှိုင်းလာတဲ့ အချစ်တွေနဲ့ ပြည့်နေပါစေ။ တစ်သက်လုံး ချစ်ခြင်းမေတ္တာနဲ့ လှပတဲ့အမှတ်တရတွေကို ဂုဏ်ပြုကြရအောင်။',
          'မင်္ဂလာဆောင်ပြီး ပျော်ရွှင်ပါစေ၊ {person}! ဒီလို ချစ်ခြင်းမေတ္တာအကြောင်း အံ့သြဖွယ်ပွဲတော်လေးက တကယ့်ကို လှပါတယ်။ ကိုယ်ချစ်ရတဲ့သူကို တွေ့ရှိပြီး နှစ်ယောက်အတူတူ တည်ဆောက်သွားမယ့် အနာဂတ်ဘဝလေးကို မြင်ယောင်ရင်း ရင်ခုန်မိပါတယ်။ မင်းတို့နှစ်ယောက်ရဲ့ အချစ်တွေက သန့်စင်ပြီး စစ်မှန်လွန်းလို့ မြင်ရတာတောင် ပီတိဖြစ်မိတယ်။ အတူလျှောက်လှမ်းမယ့်ခရီးမှာ ပျော်ရွှင်စရာတွေ၊ စွန့်စားမှုတွေ၊ ကြီးပြင်းမှုတွေနဲ့ ဘဝကို နွေးထွေးလှပစေမယ့် အချိန်ကောင်းတွေနဲ့ ပြည့်နေပါစေလို့ ဆုတောင်းပေးပါတယ်။ မင်းတို့ရဲ့ ပျော်ရွှင်စရာအဆုံးသတ်ကို ဂုဏ်ပြုလိုက်ပါတယ်။',
        ];
      
      case 'mother\'s day':
        return [
          'မိခင်များနေ့ ပျော်ရွှင်ပါစေ၊ {person}! ကျွန်တော်တို့အပေါ်ထားရှိတဲ့ မေတ္တာတွေ၊ စွန့်လွှတ်မှုတွေ၊ ဂရုစိုက်မှုတွေအားလုံးအတွက် ကျေးဇူးတင်ပါတယ်။ အမေဟာ တကယ့်ကို အံ့သြစရာကောင်းပါတယ်။',
          'အံ့သြစရာကောင်းတဲ့ မိခင်များနေ့လေးဖြစ်ပါစေ၊ {person}! အမေဟာ ကမ္ဘာပေါ်မှာရှိတဲ့ မေတ္တာတွေနဲ့ ချစ်ခြင်းမေတ္တာအားလုံးကို ရထိုက်ပါတယ်။',
          'မိခင်များနေ့ ပျော်ရွှင်ပါစေ၊ {person}! အမေ့ရဲ့ မေတ္တာနဲ့ ခွန်အားတွေက ကျွန်တော်တို့ကို နေ့တိုင်းအားအင်ဖြစ်စေပါတယ်။ အရာရာတိုင်းအတွက် ကျေးဇူးတင်ပါတယ်။',
          'မိခင်များနေ့မှာ အမေ့ကို အထူးဂုဏ်ပြုပါတယ်၊ {person}! အမေဟာ ကျွန်တော်တို့ မိသားစုရဲ့ နှလုံးသားပါပဲ။ အမေ့ကို ကျွန်တော်တို့ ချစ်ပါတယ်။',
        ];
      
      case 'father\'s day':
        return [
          'ဖခင်များနေ့ ပျော်ရွှင်ပါစေ၊ {person}! အံ့သြစရာကောင်းတဲ့ အဖေနဲ့ စံပြပုဂ္ဂိုလ်တစ်ယောက်ဖြစ်တဲ့အတွက် ကျေးဇူးတင်ပါတယ်။ ကျွန်တော်တို့ အဖေ့ကို ချစ်ပါတယ်။',
          'အံ့သြစရာကောင်းတဲ့ ဖခင်များနေ့လေးဖြစ်ပါစေ၊ {person}! အဖေ့ရဲ့ မေတ္တာနဲ့ လမ်းညွှန်မှုတွေက ကျွန်တော်တို့အတွက် အရာရာပါပဲ။',
          'ဖခင်များနေ့ ပျော်ရွှင်ပါစေ၊ {person}! အဖေဟာ ကျွန်တော်တို့အတွက် အကောင်းဆုံးအဖေပါပဲ။ ကျွန်တော်တို့ အဖေ့ကို အမြဲကျေးဇူးတင်ပါတယ်။',
          'ဖခင်များနေ့မှာ အဖေ့ကို ဂုဏ်ပြုပါတယ်၊ {person}! အဖေ့ရဲ့ မေတ္တာနဲ့ ပံ့ပိုးမှုတွေအားလုံးအတွက် ကျေးဇူးတင်ပါတယ်။',
        ];
      
      case 'valentine\'s day':
        return [
          'ချစ်သူများနေ့ ပျော်ရွှင်ပါစေ၊ {person}! မင်းရဲ့ချစ်ခြင်းမေတ္တာကြောင့် နေ့တိုင်းကို အထူးခြားဆုံး ဖြစ်စေပါတယ်။ ငါ မင်းကို ချစ်ပါတယ်။',
          'အံ့သြစရာကောင်းတဲ့ ချစ်သူများနေ့လေးဖြစ်ပါစေ၊ {person}! မင်းက ငါ့ရဲ့အချစ်ဆုံးသူနဲ့ အကောင်းဆုံးသူငယ်ချင်းပါ။',
          'ချစ်သူများနေ့ ပျော်ရွှင်ပါစေ၊ {person}! ဒီနေ့နဲ့ အမြဲတမ်း ငါတို့ရဲ့အချစ်ကို ဂုဏ်ပြုကြရအောင်။',
          'ချစ်သူများနေ့မှာ မင်းနဲ့အတူ ငါ့ရဲ့အချစ်ကို ဂုဏ်ပြုလိုက်ပါတယ်၊ {person}! မင်းက ငါ့အတွက် အရာအားလုံးပါပဲ။',
        ];
      
      default:
        return [
          'အံ့သြစရာကောင်းတဲ့နေ့လေးဖြစ်ပါစေ၊ {person}! မင်းရဲ့ $category ဟာ ပျော်ရွှင်မှုတွေနဲ့ ပြည့်နှက်နေပါစေလို့ ဆုတောင်းပေးပါတယ်။',
          '$category မှာ ပျော်ရွှင်ပါစေ၊ {person}! ဒီအထူးနေ့လေးက ချစ်ခြင်းမေတ္တာနဲ့ အမှတ်တရကောင်းတွေကို ယူဆောင်လာပေးပါစေ။',
          'သင့်ရဲ့ $category မှာ အထူးဂုဏ်ပြုပါတယ်၊ {person}! အကောင်းဆုံးတွေကို ဆုတောင်းပေးလိုက်ပါတယ်။',
          'သင့်ရဲ့ $category မှာ အံ့သြစရာကောင်းတဲ့နေ့လေးဖြစ်ပါစေ၊ {person}! မင်းဟာ ကမ္ဘာပေါ်မှာရှိတဲ့ ပျော်ရွှင်မှုအားလုံးကို ရထိုက်ပါတယ်။',
        ];
    }
  }
}
