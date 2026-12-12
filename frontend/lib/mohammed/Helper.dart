import "package:intl/intl.dart";

import "HttpHandle.dart";
import "dart:collection";

String formatNum(BigInt n) {
  return NumberFormat("#,###").format(n.toDouble());
}

String? containsAny(String target, String chars) {
  for(int i = 0; i < chars.length; i++) {
    final char = chars[i];
    if(target.contains(char)) {
      return char; //found!
    }
  }
  return null; //doesn't have
}