import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:week_tow/bloc/cubit/auth_cubit/auth_cubit.dart';
import 'package:week_tow/bloc/cubit/auth_cubit/auth_state.dart';
import 'package:week_tow/screens/auth_screens/login.dart';
import 'package:week_tow/screens/widget/app_text.dart';
import 'package:week_tow/theme/app_colors.dart';

class EmailVerificationScreen extends StatelessWidget {
  final String email;
  final String password;

  const EmailVerificationScreen({
    super.key,
    required this.email,
    required this.password,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is AuthEmailNotVerified) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("تم إعادة إرسال رسالة التحقق، تحقق من بريدك"),
                backgroundColor: Colors.green,
              ),
            );
          }
        },
        builder: (context, state) {
          final bool isLoading = state is AuthLoading;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // أيقونة الإيميل
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.red.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mark_email_unread_outlined,
                      size: 60,
                      color: AppColors.red,
                    ),
                  ),

                  const SizedBox(height: 32),

                  AppText(
                    text: "تحقق من بريدك الإلكتروني",
                    color: AppColors.black,
                    fontWeight: FontWeight.bold,
                    size: 24,
                  ),

                  const SizedBox(height: 16),

                  AppText(
                    text: "تم إرسال رسالة التحقق إلى",
                    color: Colors.grey,
                    fontWeight: null,
                    size: 16,
                  ),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.red.withAlpha(15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: AppText(
                      text: email,
                      color: AppColors.red,
                      fontWeight: FontWeight.bold,
                      size: 16,
                    ),
                  ),

                  const SizedBox(height: 12),

                  AppText(
                    text: "افتح الرسالة واضغط على رابط التفعيل، ثم عد وسجّل دخولك",
                    color: Colors.grey,
                    fontWeight: null,
                    size: 14,
                  ),

                  const SizedBox(height: 40),

                  // زر تسجيل الدخول
                  GestureDetector(
                    onTap: isLoading
                        ? null
                        : () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const Login(),
                              ),
                              (route) => false,
                            );
                          },
                    child: Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        color: AppColors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: AppText(
                          text: "تسجيل الدخول",
                          color: AppColors.white,
                          fontWeight: FontWeight.bold,
                          size: 18,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // زر إعادة الإرسال
                  GestureDetector(
                    onTap: isLoading
                        ? null
                        : () {
                            context.read<AuthCubit>().resendVerification(
                              email: email,
                              password: password,
                            );
                          },
                    child: Container(
                      width: double.infinity,
                      height: 56,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.red, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: isLoading
                            ? CircularProgressIndicator(color: AppColors.red)
                            : AppText(
                                text: "إعادة إرسال رسالة التحقق",
                                color: AppColors.red,
                                fontWeight: FontWeight.bold,
                                size: 16,
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
