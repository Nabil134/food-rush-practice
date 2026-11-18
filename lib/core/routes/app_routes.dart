import 'package:flutter/material.dart';
import 'package:food_rush_tasj/core/routes/route_names.dart';
import 'package:food_rush_tasj/features/main/presentations/main_screen.dart';
import 'package:food_rush_tasj/features/splash/presentations/splash_screen.dart';

class AppRoutes{
  AppRoutes._();
/*generateRoute start here*/
static Route<dynamic> generateRoute(RouteSettings settings){
  switch(settings.name){
    case RouteNames.splash:
      return MaterialPageRoute(builder: (context) => SplashScreen(),);
    case RouteNames.main:
      return MaterialPageRoute(builder: (context) => MainScreen(),);
    default:
      return MaterialPageRoute(builder: (context) => Scaffold(body: Center(child: const Text("No Route Found"),),),);
  }
}
/*generateRoute end here*/
}