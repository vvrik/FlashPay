
//Basic User class to represent the user details
//to avoid the queries overhead.


import 'package:flutter/cupertino.dart';

import 'Cheque.dart';
import 'Transaction.dart';

//temporary :)
class Session {
  static String? token;
}

class User {

  late String _firstName;
  late String _lastName;
  late String _phone;
  late String _email;
  late String _balance = "0";
  int _totalTransactions = 0;
  int _totalCheques = 0;

  final List<Transaction> transactions = [];

  User(this._firstName, this._lastName, this._phone, this._email);

  String get firstName => _firstName;
  String get email => _email;
  String get balance => _balance;
  String get phone => _phone;
  String get lastName => _lastName;
  String get fullName { return "$firstName $lastName"; }

  int get totalTransactions => _totalTransactions;
  int get totalCheques => _totalCheques;

  set totalCheques(int v) {
    _totalCheques = v;
  }

  set totalTransactions(int v) {
    _totalTransactions = v;
  }

  set balance(String value) {
    _balance = value;
  }
  set email(String value) {
    _email = value;
  }
  set firstName(String value) {
    _firstName = value;
  }
  set phone(String value) {
    _phone = value;
  }
  set lastName(String value) {
    _lastName = value;
  }

  static User? parse(Map<String, dynamic>? map) {
    if(map == null) return null;
    try {
      final user = User(
        map['firstName'] as String,
        map['lastName'] as String,
        map['phone'] as String,
        map['email'] as String,
      );
      final b = map['balance'];
      user.balance = b;
      user._totalCheques = map['totalCheques'];
      user._totalTransactions = map['totalTransactions'];
      return user;
    } catch (e) {
      debugPrint("User.parse: $e");
      return null;
    }
  }

}