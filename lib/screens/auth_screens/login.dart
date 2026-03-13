import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:week_tow/screens/auth_screens/widget/auth_field.dart';
import 'package:week_tow/screens/auth_screens/forgot_password_screen.dart';
import 'package:week_tow/screens/widget/app_text.dart';
import 'package:week_tow/theme/app_colors.dart';
import 'package:week_tow/screens/auth_screens/register.dart';
import 'package:week_tow/root.dart';
import 'package:week_tow/bloc/cubit/auth_cubit/auth_cubit.dart';
import 'package:week_tow/bloc/cubit/auth_cubit/auth_state.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void loginUser() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().loginUser(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                SizedBox(height: 100),
                Row(
                  children: [
                    AppText(
                      text: "Wolcome Back, ",
                      color: AppColors.black,
                      fontWeight: null,
                      size: 25,
                    ),
                    AppText(
                      text: "CAT Reloaded",
                      color: AppColors.red,
                      fontWeight: FontWeight.bold,
                      size: 25,
                    ),
                  ],
                ),
                SizedBox(height: 100),
                CustomAuthField(controller: emailController),
                SizedBox(height: 40),
                CustomAuthField(
                  controller: passwordController,
                  isPassword: true,
                ),
                SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ForgotPasswordScreen(),
                        ),
                      );
                    },
                    child: AppText(
                      text: "نسيت كلمة المرور؟",
                      color: AppColors.red,
                      fontWeight: FontWeight.bold,
                      size: 14,
                    ),
                  ),
                ),
                SizedBox(height: 24),
                BlocConsumer<AuthCubit, AuthState>(
                  listener: (context, state) {
                    if (state is AuthSuccess) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(state.message)));
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const Root()),
                      );
                    } else if (state is AuthError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.errorMessage)),
                      );
                    }
                  },
                  builder: (context, state) {
                    bool isLoading = state is AuthLoading;
                    return GestureDetector(
                      onTap: isLoading ? null : loginUser,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.red,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        width: double.infinity,
                        height: 60,
                        child: Center(
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : AppText(
                                  text: "Log In",
                                  color: AppColors.white,
                                  fontWeight: FontWeight.bold,
                                  size: 30,
                                ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppText(
                      text: "Don't have an account? ",
                      color: AppColors.black,
                      fontWeight: null,
                      size: 16,
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const Register(),
                          ),
                        );
                      },
                      child: AppText(
                        text: "Sign Up",
                        color: AppColors.red,
                        fontWeight: FontWeight.bold,
                        size: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text("OR"),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 30),
                GestureDetector(
                  onTap: () {
                    context.read<AuthCubit>().signInWithGoogle();
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(20),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    width: double.infinity,
                    height: 56,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.network(
                          "https://www.gstatic.com/images/branding/product/2x/googleg_48dp.png",
                          height: 24,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.login, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: AppText(
                            text: "Continue with Google",
                            color: AppColors.black,
                            fontWeight: FontWeight.w600,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
