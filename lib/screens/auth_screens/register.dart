import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:week_tow/screens/auth_screens/email_verification_screen.dart';
import 'package:week_tow/screens/auth_screens/widget/auth_field.dart';
import 'package:week_tow/screens/widget/app_text.dart';
import 'package:week_tow/theme/app_colors.dart';
import 'package:week_tow/bloc/cubit/auth_cubit/auth_cubit.dart';
import 'package:week_tow/bloc/cubit/auth_cubit/auth_state.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  void signUpUser() {
    if (_formKey.currentState!.validate()) {
      if (passwordController.text != confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("كلمة المرور غير متطابقة")),
        );
        return;
      }

      context.read<AuthCubit>().signUpUser(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        password: passwordController.text.trim(),
      );
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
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
                      text: "Create Account, ",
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
                SizedBox(height: 70),
                CustomAuthField(
                  controller: nameController,
                  hintText: "Name",
                  prefixIcon: Icons.person_outline,
                  isName: true,
                ),
                SizedBox(height: 30),
                CustomAuthField(controller: emailController),
                SizedBox(height: 30),
                CustomAuthField(
                  controller: phoneController,
                  hintText: "Phone Number",
                  prefixIcon: Icons.phone_outlined,
                  isPhone: true,
                ),
                SizedBox(height: 30),
                CustomAuthField(
                  controller: passwordController,
                  isPassword: true,
                ),
                SizedBox(height: 30),
                CustomAuthField(
                  controller: confirmPasswordController,
                  isPassword: true,
                  hintText: "Confirm Password",
                ),
                SizedBox(height: 40),
                BlocConsumer<AuthCubit, AuthState>(
                  listener: (context, state) {
                    if (state is AuthEmailNotVerified) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EmailVerificationScreen(
                            email: state.email,
                            password: passwordController.text.trim(),
                          ),
                        ),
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
                      onTap: isLoading ? null : signUpUser,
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
                                  text: "Sign Up",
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
                      text: "Already have an account? ",
                      color: AppColors.black,
                      fontWeight: null,
                      size: 16,
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: AppText(
                        text: "Log In",
                        color: AppColors.red,
                        fontWeight: FontWeight.bold,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
