import 'package:edu_management/register.dart';

class LoginController extends CoreViewModel {
  final loginService = LoginService();
  bool isLogin = false;
  bool isPasswordVisible = false;

  late final usernameController = create(TextEditingController());
  late final passwordController = create(TextEditingController());

  void onLoad(BuildContext context) {}

  void login(BuildContext context) async {
    showLoader(); 
    await loginService.login(context, username: usernameController.text, password: passwordController.text);
    hideLoader();
  }

  void loginWithGoogle(BuildContext context) async {
    isLogin = true;
    notifyListeners();
    await loginService.loginWithGoogle(context);
    isLogin = false;
    notifyListeners();
  }

  void togglePasswordVisibility() {
    isPasswordVisible = !isPasswordVisible;
    notifyListeners();
  }
}