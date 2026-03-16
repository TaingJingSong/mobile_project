import 'package:edu_management/register.dart';

class EditProfileInformationController extends CoreViewModel {
  final userService = getIt<UserService>(); 
  final loginService = getIt<LoginService>();

  late final firstNameController    = create(TextEditingController()); 
  late final lastNameController     = create(TextEditingController()); 
  late final genderController       = create(TextEditingController());
  late final emailController        = create(TextEditingController());
  late final phoneController        = create(TextEditingController());
  late final dateOfBirthController  = create(TextEditingController());
  late final globalKey              = GlobalKey<FormState>();

  UserModel? me = GlobalUserSingleton.instance.user;

  void onLoad(BuildContext context) {
    firstNameController.text = me?.firstName ?? '';
    lastNameController.text = me?.lastName ?? '';
    genderController.text = me?.gender ?? '';
    emailController.text = me?.email ?? '';
    phoneController.text = me?.phone ?? '';
    dateOfBirthController.text = me?.birthDate?.toIso8601String() ?? '';
  }

  void updateProfile(BuildContext context) async {
    if (globalKey.currentState?.validate() ?? false) { 
      final user = UserModel(
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        gender: genderController.text,
        phone: phoneController.text,
        birthDate: DateTime.parse(dateOfBirthController.text),
      );
      
      final success = await userService.updateUser(user, me!.id!);
      
      if (success) {
        showSnackBar(message: 'Profile updated successfully', type: SnackBarType.success);
        if (context.mounted) {
          context.pop(); 
          loginService.me(context, navigate: false); 
        }
      } else {
        showSnackBar(message: 'Failed to update profile', type: SnackBarType.error);
      }
    }
  }
}