import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:week_tow/screens/auth_screens/profile_screens.dart';
import 'package:week_tow/screens/home_screens/home_screen.dart';
import 'package:week_tow/theme/app_colors.dart';

class Root extends StatefulWidget {
  const Root({super.key});

  @override
  State<Root> createState() => _RootState();
}

class _RootState extends State<Root> {
  late PageController controller;
  late List<Widget> screen;
  int currentScreen = 0;
  @override
  void initState() {
    super.initState();
    screen = [const HomeScreen(), const ProfileScreens()];
    controller = PageController(initialPage: currentScreen);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: PageView(
        controller: controller,
        physics: const NeverScrollableScrollPhysics(),
        children: screen,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 70,
            child: BottomNavigationBar(
              currentIndex: currentScreen,
              onTap: (index) {
                setState(() {
                  currentScreen = index;
                });
                controller.animateToPage(
                  currentScreen,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.slowMiddle,
                );
              },
              selectedItemColor: Colors.white,
              unselectedItemColor: Colors.white.withAlpha(150),
              selectedFontSize: 14,
              unselectedFontSize: 12,
              elevation: 0,
              backgroundColor: Colors.transparent,
              type: BottomNavigationBarType.fixed,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.list_bullet),
                  label: "Tasks",
                ),
                BottomNavigationBarItem(
                  icon: Icon(CupertinoIcons.person_circle),
                  label: "Profile",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
