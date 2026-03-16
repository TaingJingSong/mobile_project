import 'package:edu_management/register.dart';

class SplashController extends CoreViewModel {
  final loginService = LoginService(); 

  void onLoad(BuildContext context) async {
    setBusy(true); 
    await loginService.me(context);
    setBusy(false); 
  }
}