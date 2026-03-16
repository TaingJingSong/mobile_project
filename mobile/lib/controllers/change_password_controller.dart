import 'package:edu_management/register.dart';

class ChangePasswordController extends CoreViewModel {
  final _networkApi = NetworkApi();
  final formKey               = GlobalKey<FormState>();
  late final oldPasswordController     = create(TextEditingController());
  late final newPasswordController     = create(TextEditingController());
  late final confirmPasswordController = create(TextEditingController());

  bool hideOldPassword     = true;
  bool hideNewPassword     = true;
  bool hideConfirmPassword = true;

  // From /check_is_google_signin
  bool isGoogleSignIn  = false;
  bool isSetPassword   = false;
  bool isLoading       = true;

  // If true → user has a password → must verify old password first
  bool get requiresOldPassword => isSetPassword;

  void toggleOldPassword()     { hideOldPassword     = !hideOldPassword;     notifyListeners(); }
  void toggleNewPassword()     { hideNewPassword     = !hideNewPassword;     notifyListeners(); }
  void toggleConfirmPassword() { hideConfirmPassword = !hideConfirmPassword; notifyListeners(); }

  Future<void> onLoad(BuildContext context) async {
    try {
      isLoading = true;
      notifyListeners();

      final res = await _networkApi.get('users/check_is_google_signin');
      isGoogleSignIn = res.data['data']['is_google_signin'] ?? false;
      isSetPassword  = res.data['data']['is_set_password']  ?? false;
    } catch (e) {
      showSnackBar(message: e.toString(), type: SnackBarType.error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updatePassword(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;
    await _networkApi.post(
      '/users/update-password',
      data: {
        if (requiresOldPassword) 'old_password': oldPasswordController.text,
        'new_password': newPasswordController.text,
        'confirm_password': confirmPasswordController.text,
      },
      query: {'user_id': GlobalUserSingleton.instance.user?.id},
    );
    showSnackBar(message: 'Password updated successfully', type: SnackBarType.success);
    if (context.mounted) context.pop();
  }

  @override
  void dispose() {
    oldPasswordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}