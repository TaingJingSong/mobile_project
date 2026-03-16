import 'package:edu_management/register.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key, this.title = '', this.center = true, this.actions});
  final String title;
  final bool center;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: CustomText(text: title, fontSize: 18, fontWeight: FontWeight.w600, color: AppColor.whiteColor),
      centerTitle: center,
      actions: [
       ...?actions, 
      ],
      // leading: context.canPop() ? 
      // GestureDetector(
      //   onTap: () => context.pop(),
      //   child: Container(
      //     margin: const EdgeInsets.all(8.0), 
      //     decoration: BoxDecoration(
      //       color: Colors.white.withValues(alpha: 0.2),
      //       borderRadius: BorderRadius.circular(9),
      //     ),
      //     child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 16),
      //   ),
      // ) : null, 
      backgroundColor: Colors.transparent,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF0B6CE0),
              Color(0xFF509BF7), 
            ]
          )
        )
      ),
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: context.secondaryContainer,
        statusBarIconBrightness: Brightness.light, 
        statusBarBrightness: Brightness.dark, 
      ),
      iconTheme: IconThemeData(color: context.secondaryContainer),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}