import 'package:edu_management/register.dart';

class ProfileController extends CoreViewModel {
  final loginService = getIt<LoginService>(); 

  final menus = [
    ProfileMenu('Profile Information', AppImage.profileInformation),
    // ProfileMenu('My Grade', AppImage.myGrade),
    // ProfileMenu('Payment', AppImage.payment),
    ProfileMenu('Change Password', AppImage.password),
    // ProfileMenu('Notification', AppImage.setNotification),
    // ProfileMenu('Contact Support', AppImage.support),
    ProfileMenu('Logout', AppImage.logout, color: AppColor.absentText),
  ];

  void onLoad(BuildContext context) {}

  void logout(BuildContext context) {
    loginService.logout(context);
  }

  void onMenuTap(BuildContext context, String label) {
    switch (label) {
      case 'Profile Information': 
        context.push(Routes.profileInformationView);
        break;
      case 'Change Password': 
        context.push(Routes.changePasswordView);
        break;
      case 'Logout': 
        logout(context);
        break;
    }
  }
}

class ProfileMenu {
  final String label; 
  final String icon; 
  final Color? color;

  ProfileMenu(this.label, this.icon, {this.color}); 
}