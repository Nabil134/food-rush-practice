import 'package:flutter/material.dart';
import 'package:food_rush_tasj/features/favorite/presentations/favorite_screen.dart';
import 'package:food_rush_tasj/features/home/presentations/home_screen.dart';
class MainProvider extends ChangeNotifier{
  int _currentIndex=0;
  int get currentIndex=>_currentIndex;
/*changeIndex start here*/
void changeIndex(int index){
  _currentIndex=index;
  notifyListeners();
}
/*changeIndex end here*/
/*pages start here*/
final List<Widget> pages=[
  HomeScreen(),
  Center(child: Text("Profile"),),
  Center(child: Text("Cart"),),
  FavoriteScreen(),
];
/*pages end here*/
}