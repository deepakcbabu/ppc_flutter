// ignore_for_file: avoid_function_literals_in_foreach_calls

import 'package:fluro/fluro.dart';
import 'package:flutter/material.dart';

@immutable
class AppRouter {
  static FluroRouter router = FluroRouter();

  final List<AppRoute> _routes;
  final Handler _notFoundHandler;

  List<AppRoute> get routes => _routes;

  const AppRouter({
    required List<AppRoute> routes,
    required Handler notFoundHandler,
  })  : _routes = routes,
        _notFoundHandler = notFoundHandler;

  void setupRoutes() {
    router.notFoundHandler = _notFoundHandler;
    routes.forEach(
      (AppRoute route) => router.define(route.route, handler: route.handler),
    );
  }
}
