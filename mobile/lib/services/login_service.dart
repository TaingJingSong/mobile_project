

import 'package:edu_management/register.dart';

class LoginService {
  final _networkApi = NetworkApi();
  final _googleAuth = getIt<AuthService>(); 

  Future<void> login(BuildContext context,{required String username, required String password}) async {
    final response = await _networkApi.post(AppEndpoint.login, data: {
      'username': username,
      'password': password,
    });

    if (response.statusCode == 200) {
      final data = response.data;
      final token = data['data']['access_token'];
      await StorageLocal.storeData('access_token', token);
      if (context.mounted) {
        context.go(Routes.homeView);
        await me(context);
      }
    }
  }

  Future<void> loginWithGoogle(BuildContext context) async {
    try {
      final data = await _googleAuth.signInWithGoogle();

      final token = data['access_token'] as String;
      await StorageLocal.storeData('access_token', token);
      if (context.mounted) {
        context.go(Routes.homeView);
        await me(context);
      }
    } 
    catch (e) {
      Logger.log(name: 'AuthService', 'Google Sign-In failed : $e');
      showSnackBar(message: 'Google Sign-In failed', type: SnackBarType.error);
    }
  }

  Future<void> logout(BuildContext context) async {
    final confirm = await showDialog<bool?>(
      context: context,
      builder: (context) {
        return CustomDialog(
          title: 'Log out',
          message: 'Do you want to logout?',
          leftButton: CustomDialogButton(
            label: 'Cancel',
            onPressed: () => context.pop(false),
          ),
          rightButton: CustomDialogButton(
            label: 'Confirm',
            onPressed: () => context.pop(true),
          ),
        );
      },
    );
    if ((confirm ?? false) == false) return;

    await StorageLocal.removeAll();
    await _networkApi.post(AppEndpoint.logout);
    if (context.mounted) {
      context.go(Routes.loginView); 
    }
  }

  Future<void> me(BuildContext context, {bool navigate = true}) async {
    final response = await _networkApi.get(AppEndpoint.me);

    if (response.statusCode == 200) {
      StorageLocal.storeData('user', jsonEncode(UserModel.fromJson(response.data['data']).toJson()));
      GlobalUserSingleton.instance.user = UserModel.fromJson(response.data['data']);
      if (context.mounted && navigate) context.go(Routes.homeView);
    }
    else {
      if (context.mounted && navigate) context.go(Routes.boardingView);
    }
  }
}