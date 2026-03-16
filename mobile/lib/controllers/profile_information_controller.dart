import 'package:edu_management/register.dart';

class ProfileInformationController extends CoreViewModel {
  final loginService = getIt<LoginService>(); 
  final UserModel? me = GlobalUserSingleton.instance.user;

  void onLoad(BuildContext context) async {
    setBusy(true, useOverlayLoader: true);
    await loginService.me(context, navigate: false);
    setBusy(false, useOverlayLoader: true);
  }
}