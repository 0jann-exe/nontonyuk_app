import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../services/auth_service.dart';
import '../../routes/app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    if (AuthService.to.isLoggedIn) return null;

    return RouteSettings(name: Routes.LOGIN, arguments: route ?? Routes.SAVED);
  }
}
