import 'package:flutter/material.dart';

class Helpers {
  Helpers._();

  /// Chuyá»ƒn Ä‘á»•i exception thÃ nh user-friendly message
  static String mapExceptionToMessage(dynamic exception) {
    if (exception is Exception) {
      final msg = exception.toString().toLowerCase();
      if (msg.contains('socket') || msg.contains('connection')) {
        return 'No internet connection. Please check your network.';
      }
      if (msg.contains('timeout')) {
        return 'Request timed out. Please try again.';
      }
      if (msg.contains('401') || msg.contains('unauthorized')) {
        return 'Session expired. Please log in again.';
      }
      if (msg.contains('403')) {
        return 'Access denied.';
      }
      if (msg.contains('404')) {
        return 'Resource not found.';
      }
      if (msg.contains('500')) {
        return 'Server error. Please try again later.';
      }
    }
    return 'Something went wrong. Please try again.';
  }

  /// Format sá»‘ Ä‘iá»‡n thoáº¡i Viá»‡t Nam
  static String formatPhoneNumber(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'\D'), '');
    if (cleaned.length == 10) {
      return '\${cleaned.substring(0, 3)}.\${cleaned.substring(3, 6)}.\${cleaned.substring(6)}';
    }
    return phone;
  }

  /// Debounce helper
  static VoidCallback debounce(VoidCallback fn, Duration delay) {
    Timer? timer;
    return () {
      timer?.cancel();
      timer = Timer(delay, fn);
    };
  }
}

class Timer {
  final Duration duration;
  final VoidCallback callback;
  bool _cancelled = false;

  Timer(this.duration, this.callback) {
    Future.delayed(duration, () {
      if (!_cancelled) callback();
    });
  }

  void cancel() {
    _cancelled = true;
  }
}