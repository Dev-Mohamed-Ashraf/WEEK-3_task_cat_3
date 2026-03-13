import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:week_tow/bloc/cubit/theme_cubit/theme_cubit.dart';
import 'package:week_tow/screens/auth_screens/widget/edite_profile.dart';
import 'package:week_tow/screens/widget/app_text.dart';
import 'package:week_tow/theme/app_colors.dart';
import 'package:week_tow/services/auth_service.dart';
import 'package:week_tow/screens/auth_screens/login.dart';

class ProfileScreens extends StatefulWidget {
  const ProfileScreens({super.key});

  @override
  State<ProfileScreens> createState() => _ProfileScreensState();
}

class _ProfileScreensState extends State<ProfileScreens> {
  Map<String, dynamic>? userData;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    final data = await AuthService().fetchUserData();
    setState(() {
      userData = data;
      isLoading = false;
    });
  }

  void _logOut() async {
    await AuthService().logOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background(context),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final String name = userData?['name'] ?? "Unknown User";
    final String email = userData?['email'] ?? "Unknown Email";
    final String phone = userData?['phone'] ?? "Unknown Phone";

    return Scaffold(
      backgroundColor: AppColors.background(context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 80),
              CircleAvatar(
                radius: 60,
                backgroundColor: AppColors.surface(context),
                child: ClipOval(
                  child: Image.asset("assets/logo1.png", color: AppColors.red),
                ),
              ),
              const SizedBox(height: 20),
              AppText(
                text: name,
                color: AppColors.text(context),
                fontWeight: FontWeight.bold,
                size: 24,
              ),
              const SizedBox(height: 30),
              
              // Dark Mode Toggle
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surface(context),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  leading: Icon(Icons.dark_mode, color: AppColors.red),
                  title: AppText(
                    text: "Dark Mode",
                    color: AppColors.text(context),
                    fontWeight: null,
                    size: 16,
                  ),
                  trailing: BlocBuilder<ThemeCubit, ThemeMode>(
                    builder: (context, themeMode) {
                      return Switch(
                        value: themeMode == ThemeMode.dark,
                        activeColor: AppColors.red,
                        onChanged: (value) => context.read<ThemeCubit>().toggleTheme(),
                      );
                    },
                  ),
                ),
              ),
              
              const SizedBox(height: 10),
              EditeProfile(gmail: name, icons: Icon(Icons.edit, color: AppColors.red)),
              EditeProfile(gmail: email, icons: Icon(Icons.mail, color: AppColors.red)),
              EditeProfile(gmail: phone, icons: Icon(Icons.phone, color: AppColors.red)),
              
              const SizedBox(height: 40),
              GestureDetector(
                onTap: _logOut,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.red,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  width: double.infinity,
                  height: 60,
                  child: Center(
                    child: AppText(
                      text: "Log out",
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      size: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
