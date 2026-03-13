import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:week_tow/services/auth_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthService _authService = AuthService();

  AuthCubit() : super(AuthInitial());

  void signUpUser({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      String? result = await _authService.signUpUser(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );

      if (result == "email_not_verified") {
        emit(AuthEmailNotVerified(email));
      } else {
        emit(AuthError(result ?? "حدث خطأ غير معروف"));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void loginUser({required String email, required String password}) async {
    emit(AuthLoading());
    try {
      String? result = await _authService.loginUser(
        email: email,
        password: password,
      );

      if (result == "success") {
        emit(AuthSuccess("تم تسجيل الدخول بنجاح"));
      } else if (result == "email_not_verified") {
        emit(AuthError("يرجى تأكيد بريدك الإلكتروني أولاً قبل تسجيل الدخول"));
      } else {
        emit(AuthError(result ?? "حدث خطأ غير معروف"));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void resendVerification({
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());
    try {
      String? result = await _authService.resendVerificationEmail(
        email: email,
        password: password,
      );
      if (result == "success") {
        emit(AuthEmailNotVerified(email));
      } else {
        emit(AuthError(result ?? "حدث خطأ"));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void resetPassword({required String email}) async {
    emit(AuthLoading());
    try {
      String? result = await _authService.resetPassword(email: email);
      if (result == "success") {
        emit(AuthSuccess("تم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك"));
      } else {
        emit(AuthError(result ?? "حدث خطأ غير معروف"));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  void signInWithGoogle() async {
    emit(AuthLoading());
    try {
      String? result = await _authService.signInWithGoogle();
      if (result == "success") {
        emit(AuthSuccess("تم تسجيل الدخول بنجاح"));
      } else if (result != "canceled") {
        emit(AuthError(result ?? "حدث خطأ غير معروف"));
      } else {
        emit(AuthInitial());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
