import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';

class QuoteService {
  static List<Map<String, String>> _quotes = [];

  static Future<void> init() async {
    final String response = await rootBundle.loadString('assets/quotes/quotes.json');
    final data = await json.decode(response);
    _quotes = List<Map<String, String>>.from(
      data.map((item) => Map<String, String>.from(item)),
    );
  }

  static Map<String, String> getRandomQuote() {
    if (_quotes.isEmpty) {
      return {"quote": "Consistency is the key to success.", "author": "Anonymous"};
    }
    return _quotes[Random().nextInt(_quotes.length)];
  }
}
