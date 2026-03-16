import 'package:edu_management/register.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CoreView<SplashController>(
      builder: (context, model, child) {
        return Scaffold(
          body: _BuildBody(model: model),
        );
      },
      model: SplashController(),
      onModelReady: (model) => model.onLoad(context),
    );
  }
}

class _BuildBody extends StatelessWidget {
  const _BuildBody({required this.model});
  final SplashController model;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false, 
      child: Center(
        child: model.busy ? const SpinKitRing(color: AppColor.primaryColor, lineWidth: 4) : const SizedBox(),
      ),
    );
  }
}