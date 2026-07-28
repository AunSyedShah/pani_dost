import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pd_tank_order.dart';
import '../models/pd_transaction.dart';
import '../models/pd_user.dart';

class PDLocalStorage {
  PDLocalStorage._();

  static const String _userKey = 'pd_user';
  static const String _ordersKey = 'pd_tank_orders';
  static const String _transactionsKey = 'pd_transactions';

  static Future<void> saveUser(PDUser user) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  static Future<PDUser?> getUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? userJson = prefs.getString(_userKey);

    if (userJson == null || userJson.isEmpty) {
      return null;
    }

    try {
      final Map<String, dynamic> decoded =
      jsonDecode(userJson) as Map<String, dynamic>;

      return PDUser.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearUser() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  static Future<void> saveOrders(List<PDTankOrder> orders) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final List<Map<String, dynamic>> encodedOrders =
    orders.map((order) => order.toJson()).toList();

    await prefs.setString(_ordersKey, jsonEncode(encodedOrders));
  }

  static Future<List<PDTankOrder>> getOrders() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? ordersJson = prefs.getString(_ordersKey);

    if (ordersJson == null || ordersJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded = jsonDecode(ordersJson) as List<dynamic>;

      return decoded
          .map((item) => PDTankOrder.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> clearOrders() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ordersKey);
  }

  static Future<void> saveTransactions(List<PDTransaction> transactions) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    final List<Map<String, dynamic>> encodedTransactions =
    transactions.map((transaction) => transaction.toJson()).toList();

    await prefs.setString(_transactionsKey, jsonEncode(encodedTransactions));
  }

  static Future<List<PDTransaction>> getTransactions() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? transactionsJson = prefs.getString(_transactionsKey);

    if (transactionsJson == null || transactionsJson.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decoded =
      jsonDecode(transactionsJson) as List<dynamic>;

      return decoded
          .map(
            (item) => PDTransaction.fromJson(item as Map<String, dynamic>),
      )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> clearTransactions() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_transactionsKey);
  }
}