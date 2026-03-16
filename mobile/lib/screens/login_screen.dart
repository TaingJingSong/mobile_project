import 'package:edu_management/register.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<LoginController>(
      builder: (context, model, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0B6CE0),
          body: _BuildBody(model: model),
        );
      },
      model: LoginController(),
      onModelReady: (context) => {},
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final LoginController model;

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(24, statusBarHeight + 32, 24, 40),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0B6CE0), Color(0xFF0B9FD8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),),
        Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(24, statusBarHeight + 32, 24, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // App logo + name
                  Row(
                    spacing: 10,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: SvgPicture.asset(
                          AppImage.loginIcon,
                          width: 28,
                          height: 28,
                          color: Colors.white,
                        ),
                      ),
                      const CustomText(
                        text: 'EduManager',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
              
                  // Headline
                  const CustomText(
                    text: 'Welcome Back',
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 6),
                  CustomText(
                    text: 'Sign in to continue to your account',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ],
              ),
            ),
        
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(24, 32, 24, bottomPadding + 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Section label
                      const CustomText(text: 'Sign In', fontSize: 20, fontWeight: FontWeight.w700),
                      const SizedBox(height: 4),
                      CustomText(
                        text: 'Enter your credentials to access your account',
                        fontSize: 13,
                        color: context.tertiaryContainer,
                      ),
                      const SizedBox(height: 28),
        
                      // Username
                      CustomTextfield(
                        controller: model.usernameController,
                        labelText: 'Username',
                        prefixIcon: SvgPicture.asset(AppImage.person, width: 24, height: 24),
                      ),
                      const SizedBox(height: 14),
        
                      // Password
                      CustomTextfield(
                        controller: model.passwordController,
                        labelText: 'Password',
                        prefixIcon: SvgPicture.asset(AppImage.password, width: 24, height: 24),
                        suffixIcon: GestureDetector(
                          onTap: model.togglePasswordVisibility,
                          child: SvgPicture.asset(
                            model.isPasswordVisible ? AppImage.hide : AppImage.show,
                            width: 24,
                            height: 24,
                          ),
                        ),
                        obscureText: model.isPasswordVisible,
                      ),
                      const SizedBox(height: 10),
        
                      // Forgot password
                      // Align(
                      //   alignment: Alignment.centerRight,
                      //   child: GestureDetector(
                      //     onTap: () {/* navigate */},
                      //     child: const CustomText(
                      //       text: 'Forgot password?',
                      //       fontSize: 13,
                      //       fontWeight: FontWeight.w500,
                      //       color: Color(0xFF0B6CE0),
                      //     ),
                      //   ),
                      // ),
                      const SizedBox(height: 28),
        
                      // Login button
                      BaseButtonV2(
                        onPressed: () => model.login(context),
                        text: 'Sign In',
                        fontSize: 15,
                        enabled: true,
                      ),
                      const SizedBox(height: 16),
        
                      // Divider
                      Row(
                        spacing: 12,
                        children: [
                          Expanded(child: Divider(color: context.tertiaryContainer.withValues(alpha: 0.2), thickness: 0.5)),
                          CustomText(text: 'or continue with', fontSize: 12, color: context.tertiaryContainer),
                          Expanded(child: Divider(color: context.tertiaryContainer.withValues(alpha: 0.2), thickness: 0.5)),
                        ],
                      ),
                      const SizedBox(height: 16),
        
                      // Google sign in
                      GoogleSignInButton(
                        loading: model.isLogin,
                        onPressed: () => model.loginWithGoogle(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}