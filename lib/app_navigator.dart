import 'package:flutter/material.dart';

import 'core/router/routes.dart';

class AppNavigator {
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void navigateToLogin({bool clearStack = false}) {
    if (clearStack) {
      navigatorKey.currentState?.pushNamedAndRemoveUntil(
        Routes.login,
        (route) => false,
      );
    } else {
      navigatorKey.currentState?.pushNamed(Routes.login);
    }
  }

  void navigateToHome() {
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      Routes.home,
      (route) => false,
    );
  }

  void pop<T>([T? result]) {
    navigatorKey.currentState?.pop(result);
  }
}
